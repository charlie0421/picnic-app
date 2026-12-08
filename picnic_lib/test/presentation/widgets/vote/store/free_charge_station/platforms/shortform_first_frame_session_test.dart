import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:picnic_lib/l10n/app_localizations.dart';
import 'package:picnic_lib/presentation/widgets/vote/store/free_charge_station/ad_platform.dart';
import 'package:picnic_lib/presentation/widgets/vote/store/free_charge_station/platforms/ad_first_frame_attempt.dart';
import 'package:picnic_lib/presentation/widgets/vote/store/free_charge_station/platforms/shortform_internal_platform.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:yet_another_json_isolate/yet_another_json_isolate.dart';

import '../../../../../../helpers/ignore_image_errors.dart';
import '../../../../../../helpers/test_app.dart';
import '../../../../../../helpers/test_environment.dart';

/// 실제 [AdPlatform.safelyExecute] → [AdPlatform.checkAdsLimit] →
/// `check-ads-count` 요청을 그대로 탄다. 로그인 확인 결과와 전역 로딩
/// 오버레이만 바꾼다(사전 확인 판정 로직이 아니다).
class _RealPreflightPlatform extends ShortformInternalPlatform {
  _RealPreflightPlatform(
    super.ref,
    super.context,
    super.id,
    super.animationController,
  );

  bool loggedIn = true;

  @override
  Future<bool> checkLogin() async => loggedIn;

  @override
  void startLoading() {}

  @override
  void stopLoading() {}
}

class _SyncJsonIsolate extends YAJsonIsolate {
  @override
  Future<void> initialize() async {}

  @override
  Future<void> dispose() async {}

  @override
  Future<String> encode(Object? json) async => jsonEncode(json);

  @override
  Future<dynamic> decode(String json) async => jsonDecode(json);
}

/// `check-ads-count` 응답을 정하는 http 계층 가짜. 실제 SupabaseClient·
/// FunctionsClient 배선을 그대로 탄다.
SupabaseClient _policyClient(Future<http.Response> Function() respond) =>
    SupabaseClient(
      'http://localhost:54321',
      'test-anon-key',
      httpClient: MockClient((_) => respond()),
      isolate: _SyncJsonIsolate(),
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );

/// 플랫폼 쪽 배선: 측정은 가드를 통과한 시도마다 사전 확인보다 먼저 시작하고,
/// 앱이 켜지 않으면(ttja) 아예 만들지 않는다.
class _PreflightPlatform extends ShortformInternalPlatform {
  _PreflightPlatform(
    super.ref,
    super.context,
    super.id,
    super.animationController,
  );

  /// true 면 로그인·한도 확인에서 멈춘 것처럼 action 을 부르지 않는다.
  bool reject = true;
  int preflights = 0;
  Object? actionError;

  /// 있으면 사전 확인이 이 완료를 기다린다(네트워크 응답 대기 흉내).
  Completer<void>? preflightGate;

  @override
  Future<void> safelyExecute(
    Future<void> Function() action, {
    bool isMission = false,
    bool Function()? isRequestActive,
  }) async {
    preflights++;
    final gate = preflightGate;
    if (gate != null) await gate.future;
    if (reject) {
      // 실제 safelyExecute 가 로그인 안내 뒤 남기는 기록과 같다.
      lastPreflightStatus = AdPreflightStatus.loginRequired;
      return;
    }
    try {
      await action();
    } catch (e) {
      actionError = e;
    }
  }
}

void main() {
  Future<_PreflightPlatform> build(WidgetTester tester) async {
    late WidgetRef ref;
    late BuildContext ctx;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Consumer(
            builder: (context, r, _) {
              ref = r;
              ctx = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
    return _PreflightPlatform(
      ref,
      ctx,
      'internal',
      AnimationController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 1),
      ),
    );
  }

  testWidgets('telemetry off (default, ttja) creates no attempt', (
    tester,
  ) async {
    final platform = await build(tester);
    expect(AdFirstFrameTelemetry.enabled, isFalse);
    expect(platform.createFirstFrameAttempt(), isNull);

    AdFirstFrameTelemetry.enabled = true;
    addTearDown(() => AdFirstFrameTelemetry.enabled = false);
    expect(platform.createFirstFrameAttempt(), isNotNull);
  });

  testWidgets('attempt starts before preflight; rejection is recorded once', (
    tester,
  ) async {
    final platform = await build(tester);
    final results = <AdFirstFrameResult>[];
    var now = const Duration(seconds: 5);
    var createdBeforePreflight = false;
    platform.createFirstFrameAttempt = () {
      createdBeforePreflight = platform.preflights == 0;
      return AdFirstFrameAttempt(now: () => now, sink: results.add);
    };

    final run = platform.showAd();
    now += const Duration(milliseconds: 250);
    await run;

    expect(createdBeforePreflight, isTrue);
    expect(platform.preflights, 1);
    expect(results.map((r) => r.outcome), [
      AdFirstFrameOutcome.preflightRejected,
    ]);
    expect(results.single.elapsed, const Duration(milliseconds: 250));
  });

  testWidgets('leave and resume while the preflight waits -> one background, '
      'observer detached at once', (tester) async {
    final platform = await build(tester);
    final results = <AdFirstFrameResult>[];
    var now = const Duration(seconds: 5);
    AdFirstFrameAttempt? attempt;
    platform
      ..preflightGate = Completer<void>()
      ..createFirstFrameAttempt = () =>
          attempt = AdFirstFrameAttempt(now: () => now, sink: results.add);
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );

    final run = platform.showAd();
    expect(attempt!.isObservingLifecycle, isTrue, reason: '탭 시점부터 관찰');
    expect(platform.preflights, 1);

    now += const Duration(milliseconds: 400);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    expect(results, isEmpty);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(results.map((r) => r.outcome), [AdFirstFrameOutcome.background]);
    expect(results.single.elapsed, const Duration(milliseconds: 400));
    expect(attempt!.isObservingLifecycle, isFalse);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

    // 사전 확인이 뒤늦게 끝나 거절돼도 결과는 하나뿐이다.
    platform.preflightGate!.complete();
    await run;
    expect(results, hasLength(1));
    expect(results.single.outcome, AdFirstFrameOutcome.background);
  });

  group('real preflight path (safelyExecute -> checkAdsLimit)', () {
    // 한도·오류 안내 다이얼로그가 쓰는 테마 색상.
    setUp(initTestColors);
    tearDown(() => testSupabaseClient = null);

    Future<_RealPreflightPlatform> buildReal(WidgetTester tester) async {
      late WidgetRef ref;
      late BuildContext ctx;
      await pumpWidgetAndIgnoreErrors(
        tester,
        buildTestApp(
          Consumer(
            builder: (context, r, _) {
              ref = r;
              ctx = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      await pumpAndIgnoreErrors(tester);
      final controller = AnimationController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 1),
      );
      addTearDown(controller.dispose);
      return _RealPreflightPlatform(ref, ctx, 'internal', controller);
    }

    Future<List<AdFirstFrameOutcome>> run(
      WidgetTester tester,
      _RealPreflightPlatform platform,
    ) async {
      final results = <AdFirstFrameResult>[];
      platform.createFirstFrameAttempt = () =>
          AdFirstFrameAttempt(sink: results.add, observeLifecycle: false);
      final run = platform.showAd();
      await tester.pump();
      await run;
      await pumpAndIgnoreErrors(tester);
      return results.map((r) => r.outcome).toList();
    }

    http.Response json(Map<String, dynamic> body, {int status = 200}) =>
        http.Response(
          jsonEncode(body),
          status,
          headers: {'content-type': 'application/json'},
        );

    testWidgets('limit-check transport failure -> preflight_failed', (
      tester,
    ) async {
      testSupabaseClient = _policyClient(
        () async => throw http.ClientException('connection reset'),
      );
      final platform = await buildReal(tester);
      expect(await run(tester, platform), [
        AdFirstFrameOutcome.preflightFailed,
      ]);
      expect(platform.lastPreflightStatus, AdPreflightStatus.checkFailed);
      platform.dispose();
    });

    testWidgets('limit-check server error -> preflight_failed', (tester) async {
      testSupabaseClient = _policyClient(
        () async => json({'error': 'internal'}, status: 500),
      );
      final platform = await buildReal(tester);
      expect(await run(tester, platform), [
        AdFirstFrameOutcome.preflightFailed,
      ]);
      expect(platform.lastPreflightStatus, AdPreflightStatus.checkFailed);
      platform.dispose();
    });

    testWidgets('daily limit reached -> preflight_rejected', (tester) async {
      testSupabaseClient = _policyClient(
        () async => json({
          'allowed': false,
          'disabled': false,
          'limits': {
            'internal': {'hourly': 10, 'daily': 120},
          },
          'counts': {
            'internal': {'hourly': 3, 'daily': 120},
          },
        }),
      );
      final platform = await buildReal(tester);
      expect(await run(tester, platform), [
        AdFirstFrameOutcome.preflightRejected,
      ]);
      expect(platform.lastPreflightStatus, AdPreflightStatus.limitExceeded);
      expect(
        find.text(AppLocalizations.of(platform.context).label_ads_exceeded),
        findsOneWidget,
      );
      platform.dispose();
    });

    // HTTP 200 이지만 `allowed: false` 를 명시하지 않은 응답. 화면은 예전과 같은
    // 한도 안내(실패 시 닫힘)이고, 기록만 확인 실패다.
    final unreadable = <String, http.Response Function()>{
      'empty object': () => json({}),
      'null body': () => http.Response(
        'null',
        200,
        headers: {'content-type': 'application/json'},
      ),
      'allowed as string': () => json({'allowed': 'false', 'disabled': false}),
      'allowed as number': () => json({'allowed': 0, 'disabled': false}),
      'allowed null': () => json({'allowed': null, 'disabled': false}),
    };
    for (final MapEntry(key: name, value: response) in unreadable.entries) {
      testWidgets('200 with $name -> preflight_failed, limit UI unchanged', (
        tester,
      ) async {
        testSupabaseClient = _policyClient(() async => response());
        final platform = await buildReal(tester);
        expect(await run(tester, platform), [
          AdFirstFrameOutcome.preflightFailed,
        ]);
        expect(platform.lastPreflightStatus, AdPreflightStatus.checkFailed);
        expect(
          find.text(AppLocalizations.of(platform.context).label_ads_exceeded),
          findsOneWidget,
          reason: '안내 화면은 그대로',
        );
        platform.dispose();
      });
    }

    testWidgets('explicit disabled:true -> preflight_rejected (disabled)', (
      tester,
    ) async {
      testSupabaseClient = _policyClient(
        () async => json({'allowed': false, 'disabled': true}),
      );
      final platform = await buildReal(tester);
      expect(await run(tester, platform), [
        AdFirstFrameOutcome.preflightRejected,
      ]);
      expect(platform.lastPreflightStatus, AdPreflightStatus.disabled);
      expect(
        find.text(
          AppLocalizations.of(
            platform.context,
          ).label_ads_temporarily_unavailable,
        ),
        findsOneWidget,
      );
      platform.dispose();
    });

    testWidgets('not logged in -> preflight_rejected, no limit request', (
      tester,
    ) async {
      var requests = 0;
      testSupabaseClient = _policyClient(() async {
        requests++;
        return json({'allowed': true, 'disabled': false});
      });
      final platform = await buildReal(tester)
        ..loggedIn = false;
      expect(await run(tester, platform), [
        AdFirstFrameOutcome.preflightRejected,
      ]);
      expect(platform.lastPreflightStatus, AdPreflightStatus.loginRequired);
      expect(requests, 0);
      platform.dispose();
    });

    test('status mapping: only real denials are rejections', () {
      expect(
        {
          for (final s in [...AdPreflightStatus.values, null])
            s: ShortformInternalPlatform.preflightOutcomeFor(s),
        },
        {
          AdPreflightStatus.passed: AdFirstFrameOutcome.preflightFailed,
          AdPreflightStatus.loginRequired:
              AdFirstFrameOutcome.preflightRejected,
          AdPreflightStatus.disabled: AdFirstFrameOutcome.preflightRejected,
          AdPreflightStatus.limitExceeded:
              AdFirstFrameOutcome.preflightRejected,
          AdPreflightStatus.checkFailed: AdFirstFrameOutcome.preflightFailed,
          AdPreflightStatus.inactive: AdFirstFrameOutcome.preflightFailed,
          null: AdFirstFrameOutcome.preflightFailed,
        },
      );
    });
  });

  testWidgets('each accepted tap gets its own attempt', (tester) async {
    final platform = await build(tester);
    final results = <AdFirstFrameResult>[];
    var created = 0;
    platform.createFirstFrameAttempt = () {
      created++;
      return AdFirstFrameAttempt(sink: results.add);
    };

    await platform.showAd();
    await platform.showAd();
    expect(created, 2);
    expect(results, hasLength(2));
  });
}
