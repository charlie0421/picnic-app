// PICNIC-3353: 앱 내비게이터 바깥의 동의 확인 화면. 로그인했지만 회원으로 확인되지
// 않은 동안 보호된 화면은 한 프레임도 만들어지지 않고, 회원 프로필도 읽지 않는다.
// 비회원 화면, 정책 글, 다시 시도, 로그아웃, 본인 탈퇴는 동의 전에도 쓸 수 있다.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:picnic_lib/core/config/environment.dart';
import 'package:picnic_lib/core/services/auth/auth_service.dart';
import 'package:picnic_lib/l10n/app_localizations.dart';
import 'package:picnic_lib/presentation/common/navigator_key.dart';
import 'package:picnic_lib/presentation/providers/required_agreement_gate_provider.dart';
import 'package:picnic_lib/presentation/providers/user_info_provider.dart';
import 'package:picnic_lib/presentation/widgets/member_gate/required_agreement_gate_view.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SignOutScope;

import '../../../helpers/host_app_asset_bundle.dart';
import '../../../helpers/load_test_fonts.dart';
import '../../../helpers/mock_supabase.dart';
import '../../../helpers/test_app.dart';
import '../../../helpers/test_environment.dart';

const _a = '00000000-0000-4000-8000-00000000000a';
const _b = '00000000-0000-4000-8000-00000000000b';
const _t = '2026-12-01T00:00:00Z';

Map<String, dynamic> _profile(String id) => {
  'id': id,
  'nickname': 'n-$id',
  'star_candy': 7,
  'star_candy_bonus': 0,
  'is_admin': false,
  'is_super_admin': false,
  'deleted_at': null,
};

final _policies = [
  for (final t in ['terms', 'privacy'])
    for (final l in ['ko', 'en'])
      {
        'type': t,
        'language': l,
        'content': 'policy text $t $l',
        'version': '1',
        'created_at': _t,
      },
];

void _agree(String id) =>
    mockRequiredAgreements[id] = {'terms': _t, 'privacy': _t};

List<Uri> _fullProfileReads() => [
  for (final u in capturedMockRequests)
    if (u.path.endsWith('/rest/v1/user_profiles') &&
        u.queryParameters['select'] != 'id,deleted_at')
      u,
];

List<Uri> _submits() => [
  for (final u in capturedMockRequests)
    if (u.path.endsWith('/rest/v1/$submitAgreementRpcKey')) u,
];

/// 보호된 회원 화면. 만들어질 때마다 센다. 회원 프로필을 지켜본다.
class _Protected extends ConsumerWidget {
  const _Protected(this.builds);

  final List<String?> builds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userInfoProvider).value;
    builds.add(user?.id);
    return Scaffold(body: Text('protected ${user?.id ?? 'none'}'));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadTestFonts);

  late ProviderContainer container;
  late List<String?> builds;

  setUp(() async {
    initTestColors();
    Environment.initTestConfig({
      'logging': {'level': 'off'},
    });
    SharedPreferences.setMockInitialValues({});
    AuthService.testLoginProviders = {};
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (_) async => null,
    );
    // 모의 서버는 프로필 조회를 id 로 거르지 않는다. 한 계정의 행만 둔다. 계정을
    // 바꾸는 테스트는 rawTableBodies 로 바꾼다.
    await setupMockSupabaseWithAuth({
      'user_profiles': [_profile(_a)],
      'policy': _policies,
    }, userId: _a);
    RequiredAgreementPolicy.enforced = true;
    container = ProviderContainer();
    builds = [];
  });

  tearDown(() {
    container.dispose();
    RequiredAgreementPolicy.enforced = false;
    AuthService.testLoginProviders = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          null,
        );
    tearDownMockSupabase();
  });

  Future<void> start(WidgetTester tester, {bool enabled = true}) async {
    tester.view.physicalSize = const Size(393 * 3, 892 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: ScreenUtilInit(
          designSize: kLegacyTestDesignSize,
          minTextAdapt: true,
          child: MaterialApp(
            navigatorKey: navigatorKey,
            locale: const Locale('ko'),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            // 로딩 표시가 쓰는 앱 아이콘을 실제 바이트로 읽는다.
            builder: (context, child) => DefaultAssetBundle(
              bundle: hostAppAssetBundle,
              child: RequiredAgreementGateView(
                enabled: enabled,
                child: child ?? const SizedBox.shrink(),
              ),
            ),
            home: _Protected(builds),
          ),
        ),
      ),
    );
  }

  Future<void> settle(WidgetTester tester, [int frames = 30]) async {
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> stop(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await settle(tester, 5);
  }

  AppLocalizations l(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(Scaffold).first));

  Finder terms() => find.byKey(const ValueKey('member-gate-terms'));
  Finder privacy() => find.byKey(const ValueKey('member-gate-privacy'));

  Future<void> tapAgree(WidgetTester tester) async {
    await tester.tap(find.text(l(tester).label_button_agreement).hitTestable());
    await settle(tester, 10);
  }

  testWidgets('a guest sees the app and no status is read', (tester) async {
    await supabase.auth.signOut(scope: SignOutScope.local);
    capturedMockRequests.clear();
    await start(tester);
    await settle(tester);

    expect(find.text('protected none'), findsOneWidget);
    expect(
      capturedMockRequests.where(
        (u) => u.path.endsWith('/rest/v1/$agreementStatusRpcKey'),
      ),
      isEmpty,
    );
    await stop(tester);
  });

  testWidgets(
    'a pending member never builds the protected screen and reads no member profile',
    (tester) async {
      await start(tester);
      expect(builds, isEmpty, reason: 'not even the first frame');
      await settle(tester);

      expect(terms(), findsOneWidget);
      expect(find.text('policy text terms ko'), findsOneWidget);
      expect(builds, isEmpty);
      expect(_fullProfileReads(), isEmpty);
      expect(_submits(), isEmpty, reason: 'no automatic submit');
      await stop(tester);
    },
  );

  testWidgets('an agreed member sees the app after the check, not before', (
    tester,
  ) async {
    _agree(_a);
    await start(tester);
    expect(builds, isEmpty, reason: 'checking shows no member screen');
    await settle(tester);

    expect(find.text('protected $_a'), findsOneWidget);
    expect(builds.where((id) => id != null && id != _a), isEmpty);
    await stop(tester);
  });

  testWidgets(
    'agreeing to terms and then privacy submits once and opens the app with the server time',
    (tester) async {
      await start(tester);
      await settle(tester);
      await tapAgree(tester);
      expect(privacy(), findsOneWidget);
      expect(find.text('policy text privacy ko'), findsOneWidget);
      expect(_submits(), isEmpty, reason: 'terms alone stores nothing');

      await tapAgree(tester);
      await settle(tester);

      expect(_submits(), hasLength(1));
      expect(find.text('protected $_a'), findsOneWidget);
      expect(find.text(l(tester).message_agreement_success), findsOneWidget);
      expect(
        capturedMockWrites.where((r) => r.url.path.contains('user_agreement')),
        isEmpty,
      );
      await stop(tester);
    },
  );

  testWidgets('a failed submit stays on consent and offers to try again', (
    tester,
  ) async {
    await start(tester);
    await settle(tester);
    await tapAgree(tester);
    tableGates[submitAgreementRpcKey] = (_) => Future<int?>.value(500);
    await tapAgree(tester);
    await settle(tester);

    expect(builds, isEmpty);
    expect(find.text(l(tester).message_agreement_fail), findsOneWidget);
    await tester.tap(find.text(l(tester).dialog_button_ok));
    await settle(tester, 5);

    tableGates.clear();
    await tapAgree(tester);
    await settle(tester);
    expect(find.text('protected $_a'), findsOneWidget);
    expect(_submits(), hasLength(2));
    await stop(tester);
  });

  testWidgets('back from privacy returns to terms and never opens the app', (
    tester,
  ) async {
    await start(tester);
    await settle(tester);
    await tapAgree(tester);
    expect(privacy(), findsOneWidget);

    await tester.binding.handlePopRoute();
    await settle(tester, 5);

    expect(terms(), findsOneWidget);
    expect(builds, isEmpty);
    expect(_submits(), isEmpty);
    await stop(tester);
  });

  testWidgets('an unavailable status offers retry, and retry opens the app', (
    tester,
  ) async {
    rawTableBodies[agreementStatusRpcKey] = '{oops';
    await start(tester);
    await settle(tester);
    expect(
      find.byKey(const ValueKey('member-gate-unavailable')),
      findsOneWidget,
    );
    expect(find.text(l(tester).label_mypage_logout), findsOneWidget);
    expect(builds, isEmpty);

    rawTableBodies.remove(agreementStatusRpcKey);
    _agree(_a);
    await tester.tap(find.text(l(tester).label_retry));
    await settle(tester);

    expect(find.text('protected $_a'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('logout from consent returns to the guest app', (tester) async {
    await start(tester);
    await settle(tester);
    await tester.tap(find.text(l(tester).label_mypage_logout));
    await settle(tester);

    expect(supabase.auth.currentUser, isNull);
    expect(find.text('protected none'), findsOneWidget);
    expect(_fullProfileReads(), isEmpty);
    await stop(tester);
  });

  List<http.Request> deletes() => [
    for (final r in capturedMockWrites)
      if (r.url.path.endsWith('/functions/v1/delete-user')) r,
  ];

  /// FunctionsClient 는 본문을 실제 isolate 에서 인코딩·디코딩한다. 가짜 시계만
  /// 흘려서는 그 일이 끝나지 않는다. 실제 이벤트 루프를 잠깐씩 돌리고 프레임을 그린다.
  Future<void> untilReal(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 100 && !done(); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> openWithdrawal(WidgetTester tester) async {
    await start(tester);
    await settle(tester);
    await tester.tap(find.text(l(tester).label_mypage_withdrawal).hitTestable());
    await settle(tester, 5);
    expect(find.byType(AlertDialog), findsOneWidget, reason: 'confirm dialog');
  }

  testWidgets('self-deletion before consent deletes the owner and logs out', (
    tester,
  ) async {
    await openWithdrawal(tester);
    await tester.tap(
      find.text(l(tester).dialog_withdraw_button_ok).hitTestable(),
    );
    await untilReal(tester, () => supabase.auth.currentUser == null);
    await settle(tester);

    expect(deletes(), hasLength(1), reason: 'sent once');
    expect(jsonDecode(deletes().single.body), {'userId': _a});
    expect(supabase.auth.currentUser, isNull);
    expect(_submits(), isEmpty);
    expect(find.text('protected none'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('cancelling self-deletion sends nothing and keeps consent', (
    tester,
  ) async {
    await openWithdrawal(tester);
    await tester.tap(find.text(l(tester).dialog_button_cancel).hitTestable());
    await untilReal(tester, () => false);
    await settle(tester);

    expect(find.byType(AlertDialog), findsNothing);
    expect(deletes(), isEmpty);
    expect(supabase.auth.currentUser?.id, _a);
    expect(terms(), findsOneWidget);
    expect(builds, isEmpty);
    await stop(tester);
  });

  testWidgets(
    'a self-deletion dialog of an account that signed out closes and sends nothing',
    (tester) async {
      await openWithdrawal(tester);
      await supabase.auth.signOut(scope: SignOutScope.local);
      await untilReal(tester, () => false);
      await settle(tester);

      expect(find.byType(AlertDialog), findsNothing);
      expect(deletes(), isEmpty);
      expect(find.text('protected none'), findsOneWidget);
      await stop(tester);
    },
  );

  testWidgets(
    'switching from a member to an account without consent hides the member screen in the next frame',
    (tester) async {
      _agree(_a);
      await start(tester);
      await settle(tester);
      expect(find.text('protected $_a'), findsOneWidget);
      final before = builds.length;

      nextSignInUserId = _b;
      rawTableBodies['user_profiles'] = jsonEncode([_profile(_b)]);
      await supabase.auth.signInWithPassword(email: 'b@test.com', password: 'x');
      // gotrue 는 세션을 바꾼 턴에 signedIn 이벤트를 microtask 로 예약한다. 엔진은
      // 어떤 vsync 프레임보다 먼저 microtask 를 비운다. tester.pump() 는 microtask 를
      // 비우기 전에 프레임을 시작하고, 예약된 프레임이 없으면 그리지도 않는다. 그래서
      // 엔진처럼 먼저 비우는 pump(Duration.zero) 로, 이벤트 전달 뒤 처음 그려지는
      // 프레임 하나를 검사한다.
      await tester.pump(Duration.zero);

      expect(
        find.textContaining('protected'),
        findsNothing,
        reason:
            'gate: ${container.read(requiredAgreementGateProvider).runtimeType} '
            '${container.read(requiredAgreementGateProvider).userId == _b ? 'B' : 'not B'}; '
            'live is B: ${supabase.auth.currentUser?.id == _b}',
      );
      await settle(tester);
      expect(terms(), findsOneWidget);
      expect(
        builds.skip(before).where((id) => id != null),
        isEmpty,
        reason: 'the profile of A is never shown again',
      );
      expect(
        _fullProfileReads().where((u) => u.queryParameters['id'] == 'eq.$_b'),
        isEmpty,
      );
      await stop(tester);
    },
  );

  testWidgets(
    'switching to an account whose status is still outstanding shows no member screen in the first frame',
    (tester) async {
      _agree(_a);
      await start(tester);
      await settle(tester);
      expect(find.text('protected $_a'), findsOneWidget);
      final before = builds.length;

      // B 의 상태 응답을 첫 프레임이 지나도록 붙잡는다.
      final heldB = Completer<int?>();
      tableGates[agreementStatusRpcKey] = (_) => heldB.future;
      nextSignInUserId = _b;
      rawTableBodies['user_profiles'] = jsonEncode([_profile(_b)]);
      await supabase.auth.signInWithPassword(email: 'b@test.com', password: 'x');
      await tester.pump(Duration.zero);

      expect(container.read(requiredAgreementGateProvider), isA<MemberGateChecking>());
      expect(find.textContaining('protected'), findsNothing);
      expect(find.byKey(const ValueKey('member-gate-checking')), findsOneWidget);
      expect(builds.skip(before), isEmpty, reason: 'no protected build');

      heldB.complete(null);
      await settle(tester);
      expect(container.read(requiredAgreementGateProvider), isA<MemberGatePending>());
      expect(terms(), findsOneWidget);
      expect(builds.skip(before), isEmpty);
      await stop(tester);
    },
  );

  testWidgets(
    'a late answer to the submit of A does not unlock the pending submit of B',
    (tester) async {
      final heldA = Completer<int?>();
      final heldB = Completer<int?>();
      tableGates[submitAgreementRpcKey] = (i) =>
          i == 0 ? heldA.future : heldB.future;
      await start(tester);
      await settle(tester);
      await tapAgree(tester);
      await tapAgree(tester);
      expect(_submits(), hasLength(1), reason: 'the submit of A is pending');

      // A 의 응답을 기다리는 동안 로그인이 B 로 바뀌었다.
      nextSignInUserId = _b;
      rawTableBodies['user_profiles'] = jsonEncode([_profile(_b)]);
      await supabase.auth.signInWithPassword(email: 'b@test.com', password: 'x');
      await settle(tester);
      expect(terms(), findsOneWidget);
      await tapAgree(tester);
      await tapAgree(tester);
      expect(_submits(), hasLength(2), reason: 'the submit of B is pending');

      heldA.complete(null);
      await settle(tester);

      expect(
        tester
            .widget<ElevatedButton>(
              find.widgetWithText(
                ElevatedButton,
                l(tester).label_button_agreement,
              ),
            )
            .onPressed,
        isNull,
        reason: 'B is still waiting for its own answer',
      );
      expect(
        tester
            .widget<TextButton>(
              find.widgetWithText(TextButton, l(tester).label_mypage_logout),
            )
            .onPressed,
        isNull,
      );

      heldB.complete(null);
      await settle(tester);
      expect(_submits(), hasLength(2));
      expect(find.text('protected $_b'), findsOneWidget);
      await stop(tester);
    },
  );

  testWidgets(
    'a late answer to the withdrawal of A does not unlock the pending submit of B',
    (tester) async {
      final heldA = Completer<void>();
      final heldB = Completer<int?>();
      functionGates['delete-user'] = () => heldA.future;
      tableGates[submitAgreementRpcKey] = (_) => heldB.future;
      await openWithdrawal(tester);
      await tester.tap(
        find.text(l(tester).dialog_withdraw_button_ok).hitTestable(),
      );
      await untilReal(tester, () => deletes().length == 1);
      expect(deletes(), hasLength(1), reason: 'the withdrawal of A is pending');

      // A 의 응답을 기다리는 동안 로그인이 B 로 바뀌었다.
      nextSignInUserId = _b;
      rawTableBodies['user_profiles'] = jsonEncode([_profile(_b)]);
      await supabase.auth.signInWithPassword(email: 'b@test.com', password: 'x');
      await settle(tester);
      expect(terms(), findsOneWidget);
      await tapAgree(tester);
      await tapAgree(tester);
      expect(_submits(), hasLength(1), reason: 'the submit of B is pending');

      heldA.complete();
      await untilReal(tester, () => false);

      expect(
        tester
            .widget<ElevatedButton>(
              find.widgetWithText(
                ElevatedButton,
                l(tester).label_button_agreement,
              ),
            )
            .onPressed,
        isNull,
        reason: 'B is still waiting for its own answer',
      );
      expect(
        tester
            .widget<TextButton>(
              find.widgetWithText(TextButton, l(tester).label_mypage_logout),
            )
            .onPressed,
        isNull,
      );
      expect(supabase.auth.currentUser?.id, _b);

      heldB.complete(null);
      await settle(tester);
      expect(_submits(), hasLength(1));
      expect(find.text('protected $_b'), findsOneWidget);
      await stop(tester);
    },
  );

  void background(WidgetTester tester) {
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
  }

  void foreground(WidgetTester tester) {
    for (final s in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
  }

  int statusReads() => capturedMockRequests
      .where((u) => u.path.endsWith('/rest/v1/$agreementStatusRpcKey'))
      .length;

  testWidgets(
    'resume from background keeps the screens a confirmed member opened while the server is asked again',
    (tester) async {
      _agree(_a);
      await start(tester);
      await settle(tester);
      expect(find.text('protected $_a'), findsOneWidget);
      // 회원이 연 상세 화면. 닫고 확인하면 앱 내비게이터와 함께 사라진다.
      unawaited(
        navigatorKey.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) =>
                const Scaffold(body: Text('detail the member opened')),
          ),
        ),
      );
      await settle(tester, 5);
      expect(find.text('detail the member opened'), findsOneWidget);
      final navigator = navigatorKey.currentState;
      final reads = statusReads();
      final held = Completer<int?>();
      tableGates[agreementStatusRpcKey] = (_) => held.future;

      background(tester);
      foreground(tester);
      await settle(tester, 5);

      expect(statusReads(), reads + 1, reason: 'the server is asked again');
      expect(find.byKey(const ValueKey('member-gate-checking')), findsNothing);
      expect(find.text('detail the member opened'), findsOneWidget);
      expect(navigatorKey.currentState, same(navigator));

      held.complete(null);
      await settle(tester);
      expect(find.text('detail the member opened'), findsOneWidget);
      expect(navigatorKey.currentState, same(navigator));
      await stop(tester);
    },
  );

  testWidgets(
    'resume from background closes the app of a member the server reports as withdrawn',
    (tester) async {
      _agree(_a);
      await start(tester);
      await settle(tester);
      expect(find.text('protected $_a'), findsOneWidget);

      rawTableBodies['user_profiles'] =
          '[{"id":"$_a","deleted_at":"2026-01-01T00:00:00Z"}]';
      background(tester);
      foreground(tester);
      await settle(tester);

      expect(find.textContaining('protected'), findsNothing);
      expect(find.byKey(const ValueKey('member-gate-inactive')), findsOneWidget);
      await stop(tester);
    },
  );

  testWidgets(
    'resume from background shows consent when the server no longer confirms it',
    (tester) async {
      _agree(_a);
      await start(tester);
      await settle(tester);

      mockRequiredAgreements.clear();
      background(tester);
      foreground(tester);
      await settle(tester);

      expect(find.textContaining('protected'), findsNothing);
      expect(terms(), findsOneWidget);
      await stop(tester);
    },
  );

  testWidgets(
    'a failed read on resume keeps a confirmed member in the app',
    (tester) async {
      _agree(_a);
      await start(tester);
      await settle(tester);
      final reads = statusReads();

      // 오프라인으로 돌아왔다.
      rawTableBodies[agreementStatusRpcKey] = '{oops';
      background(tester);
      foreground(tester);
      await settle(tester);

      expect(statusReads(), reads + 1);
      expect(find.text('protected $_a'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('member-gate-unavailable')),
        findsNothing,
      );
      await stop(tester);
    },
  );

  testWidgets(
    'resume from background while the submit is outstanding starts no second check, and the answer to the submit opens the app',
    (tester) async {
      final held = Completer<int?>();
      tableGates[submitAgreementRpcKey] = (_) => held.future;
      await start(tester);
      await settle(tester);
      await tapAgree(tester);
      await tapAgree(tester);
      expect(_submits(), hasLength(1), reason: 'the submit is pending');
      final reads = statusReads();

      // 서버는 이미 저장했고 응답만 아직 오지 않았다. 이때 다시 읽으면 그 읽기가 이
      // 저장의 응답과 확인보다 먼저 앱을 연다.
      _agree(_a);
      background(tester);
      foreground(tester);
      await settle(tester);

      expect(statusReads(), reads, reason: 'no check beside the submit');
      expect(
        container.read(requiredAgreementGateProvider),
        isA<MemberGatePending>(),
      );
      expect(find.textContaining('protected'), findsNothing);
      expect(privacy(), findsOneWidget, reason: 'the consent screen stays');

      held.complete(null);
      await settle(tester);

      expect(_submits(), hasLength(1));
      expect(find.text('protected $_a'), findsOneWidget);
      expect(find.text(l(tester).message_agreement_success), findsOneWidget);
      expect(
        statusReads(),
        reads + 1,
        reason:
            'the submit reads the state back once; a stored consent starts no '
            'check for the skipped resume',
      );
      await stop(tester);
    },
  );

  testWidgets(
    'resume from background while the submit is outstanding, and the submit fails: the server is asked then',
    (tester) async {
      final held = Completer<int?>();
      tableGates[submitAgreementRpcKey] = (_) => held.future;
      await start(tester);
      await settle(tester);
      await tapAgree(tester);
      await tapAgree(tester);
      expect(_submits(), hasLength(1), reason: 'the submit is pending');
      final reads = statusReads();

      // 응답을 기다리는 동안 다른 기기에서 탈퇴했다. 앱이 돌아온다.
      rawTableBodies['user_profiles'] =
          '[{"id":"$_a","deleted_at":"2026-01-01T00:00:00Z"}]';
      background(tester);
      foreground(tester);
      await settle(tester);
      expect(statusReads(), reads, reason: 'no check beside the submit');

      // 저장이 실패로 끝났다. 저장의 결과가 상태를 정하지 못했으므로, 건너뛴 확인을
      // 이때 한다.
      held.complete(500);
      await settle(tester);

      expect(statusReads(), reads + 1);
      expect(find.byKey(const ValueKey('member-gate-inactive')), findsOneWidget);
      await stop(tester);
    },
  );

  testWidgets(
    'resume from background while the submit is outstanding, and the app cannot confirm the consent the server stored: the check then does not open the app',
    (tester) async {
      final held = Completer<int?>();
      tableGates[submitAgreementRpcKey] = (_) => held.future;
      // 저장 응답의 시각이 따로 다시 읽은 시각과 다르다. 서버에는 두 동의가 있지만 앱은
      // 저장을 확인하지 못한다.
      rawTableBodies[submitAgreementRpcKey] = jsonEncode({
        'user_id': _a,
        'agreed': true,
        'terms': '2026-12-02T00:00:00Z',
        'privacy': '2026-12-02T00:00:00Z',
      });
      await start(tester);
      await settle(tester);
      await tapAgree(tester);
      await tapAgree(tester);
      expect(_submits(), hasLength(1), reason: 'the submit is pending');
      final reads = statusReads();

      _agree(_a);
      background(tester);
      foreground(tester);
      await settle(tester);
      expect(statusReads(), reads, reason: 'no check beside the submit');

      held.complete(null);
      await settle(tester);

      expect(
        container.read(requiredAgreementGateProvider),
        isA<MemberGatePending>(),
        reason: 'a save that was not confirmed does not open the app',
      );
      expect(builds, isEmpty);
      expect(find.textContaining('protected'), findsNothing);
      expect(find.text(l(tester).message_agreement_fail), findsOneWidget);
      expect(
        statusReads(),
        reads + 2,
        reason: 'the read-back of the submit, then the skipped check',
      );

      // 다음 저장이 확인되면 열린다.
      rawTableBodies.remove(submitAgreementRpcKey);
      tableGates.clear();
      await tester.tap(find.text(l(tester).dialog_button_ok));
      await settle(tester, 5);
      expect(privacy(), findsOneWidget, reason: 'the privacy step is kept');
      await tapAgree(tester);
      await settle(tester);
      expect(_submits(), hasLength(2));
      expect(find.text('protected $_a'), findsOneWidget);
      await stop(tester);
    },
  );

  /// 저장 응답을 기다리는 동안 앱이 뒤로 갔다가 돌아온다. 저장은 서버에 남지만 앱은
  /// 확인하지 못한다. 그 뒤에 하는 확인(닫는 답만 반영)의 읽기를 [heldCheck] 로
  /// 붙잡은 채로 돌려준다. 돌려주는 값은 그때까지의 상태 읽기 수이다.
  Future<int> unconfirmedSaveWithHeldCheck(
    WidgetTester tester,
    Completer<int?> heldCheck,
  ) async {
    final heldSubmit = Completer<int?>();
    tableGates[submitAgreementRpcKey] = (_) => heldSubmit.future;
    rawTableBodies[submitAgreementRpcKey] = jsonEncode({
      'user_id': _a,
      'agreed': true,
      'terms': '2026-12-02T00:00:00Z',
      'privacy': '2026-12-02T00:00:00Z',
    });
    await start(tester);
    await settle(tester);
    await tapAgree(tester);
    await tapAgree(tester);
    expect(_submits(), hasLength(1), reason: 'the submit is pending');
    final reads = statusReads();

    _agree(_a);
    background(tester);
    foreground(tester);
    await settle(tester);
    expect(statusReads(), reads, reason: 'no check beside the submit');

    // 저장 뒤의 다시 읽기는 지나가고, 그다음 읽기(건너뛴 확인)를 붙잡는다.
    var statusRequests = 0;
    tableGates[agreementStatusRpcKey] = (_) =>
        ++statusRequests == 2 ? heldCheck.future : Future<int?>.value();
    heldSubmit.complete(null);
    await settle(tester);
    expect(
      statusReads(),
      reads + 2,
      reason: 'the read-back of the submit, then the skipped check',
    );
    expect(
      container.read(requiredAgreementGateProvider),
      isA<MemberGateChecking>(),
      reason: 'precondition: the skipped check is outstanding',
    );
    return statusReads();
  }

  // 그 확인은 서버에 두 동의가 있어도 열지 않는다. 그 확인이 도는 동안 앱이 다시 뒤로
  // 갔다가 돌아오면, 그 복귀는 보통 확인이고 회원 화면을 연다.
  testWidgets(
    'the check after an unconfirmed save is outstanding and the app returns from background again: one more check, and the app opens',
    (tester) async {
      final heldCheck = Completer<int?>();
      final reads = await unconfirmedSaveWithHeldCheck(tester, heldCheck);

      background(tester);
      foreground(tester);
      await settle(tester);

      expect(statusReads(), reads + 1);
      expect(find.text('protected $_a'), findsOneWidget);

      heldCheck.complete(null);
      await settle(tester);
      expect(find.text('protected $_a'), findsOneWidget);
      expect(statusReads(), reads + 1);
      await stop(tester);
    },
  );

  // 저장을 기다리느라 건너뛴 복귀는 한 번만 센다. 뒤로 가지 않고 가려지기만 한 앱
  // (권한 창, 제어 센터)이 다시 보여도 그 복귀를 다시 쓰지 않는다.
  testWidgets(
    'the check after an unconfirmed save is outstanding and the app is only covered and shown again: no other check, and the app stays closed',
    (tester) async {
      final heldCheck = Completer<int?>();
      final reads = await unconfirmedSaveWithHeldCheck(tester, heldCheck);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await settle(tester);
      expect(statusReads(), reads);

      heldCheck.complete(null);
      await settle(tester);
      expect(
        container.read(requiredAgreementGateProvider),
        isA<MemberGatePending>(),
      );
      expect(statusReads(), reads);
      expect(builds, isEmpty);
      expect(find.textContaining('protected'), findsNothing);
      await stop(tester);
    },
  );

  testWidgets(
    'resume from background while the withdrawal is outstanding, and the withdrawal fails: the server is asked then',
    (tester) async {
      final held = Completer<void>();
      functionGates['delete-user'] = () => held.future;
      await openWithdrawal(tester);
      await tester.tap(
        find.text(l(tester).dialog_withdraw_button_ok).hitTestable(),
      );
      await untilReal(tester, () => deletes().length == 1);
      expect(deletes(), hasLength(1), reason: 'the withdrawal is pending');
      final reads = statusReads();

      background(tester);
      foreground(tester);
      await settle(tester);
      expect(statusReads(), reads, reason: 'no check beside the withdrawal');

      held.completeError(StateError('the function does not answer'));
      await untilReal(tester, () => statusReads() > reads);
      await settle(tester);

      expect(find.text(l(tester).withdrawal_failed), findsOneWidget);
      expect(statusReads(), reads + 1);
      expect(supabase.auth.currentUser?.id, _a);
      await stop(tester);
    },
  );

  testWidgets(
    'resume from background while the withdrawal is outstanding, and the withdrawal succeeds: no check runs',
    (tester) async {
      final held = Completer<void>();
      functionGates['delete-user'] = () => held.future;
      await openWithdrawal(tester);
      await tester.tap(
        find.text(l(tester).dialog_withdraw_button_ok).hitTestable(),
      );
      await untilReal(tester, () => deletes().length == 1);
      expect(deletes(), hasLength(1), reason: 'the withdrawal is pending');
      final reads = statusReads();

      background(tester);
      foreground(tester);
      await settle(tester);
      expect(statusReads(), reads, reason: 'no check beside the withdrawal');

      // 탈퇴가 끝났다. 탈퇴의 결과가 상태를 정한다. 떠나는 계정을 다시 확인하지 않는다.
      final states = <MemberGateState>[];
      final watching = container.listen<MemberGateState>(
        requiredAgreementGateProvider,
        (_, next) => states.add(next),
      );
      addTearDown(watching.close);
      held.complete();
      await untilReal(tester, () => supabase.auth.currentUser == null);
      await settle(tester);

      expect(supabase.auth.currentUser, isNull);
      expect(find.text('protected none'), findsOneWidget);
      expect(
        states.whereType<MemberGateChecking>(),
        isEmpty,
        reason: 'no check starts for the account that leaves',
      );
      expect(states.last, isA<MemberGateGuest>());
      await stop(tester);
    },
  );

  testWidgets(
    'a submit that fails with no return from background starts no check',
    (tester) async {
      final held = Completer<int?>();
      tableGates[submitAgreementRpcKey] = (_) => held.future;
      await start(tester);
      await settle(tester);
      await tapAgree(tester);
      await tapAgree(tester);
      final reads = statusReads();

      held.complete(500);
      await settle(tester);

      expect(find.text(l(tester).message_agreement_fail), findsOneWidget);
      expect(statusReads(), reads);
      expect(privacy(), findsOneWidget, reason: 'the consent screen stays');
      await stop(tester);
    },
  );

  testWidgets(
    'a resume check skipped during a submit that stored the consent is not run when a later submit fails',
    (tester) async {
      final held = Completer<int?>();
      tableGates[submitAgreementRpcKey] = (index) =>
          index == 0 ? held.future : Future<int?>.value(500);
      await start(tester);
      await settle(tester);
      await tapAgree(tester);
      await tapAgree(tester);
      expect(_submits(), hasLength(1), reason: 'the first submit is pending');

      // 응답을 기다리는 동안 앱이 돌아왔다. 확인을 건너뛴다. 저장은 성공으로 끝난다.
      _agree(_a);
      background(tester);
      foreground(tester);
      await settle(tester);
      held.complete(null);
      await settle(tester);
      expect(find.text('protected $_a'), findsOneWidget);

      // 같은 로그인에서 서버의 동의가 없어졌다. 동의 화면이 다시 나온다.
      mockRequiredAgreements.clear();
      background(tester);
      foreground(tester);
      await settle(tester);
      expect(terms(), findsOneWidget);
      await tapAgree(tester);
      final reads = statusReads();

      // 이번 저장은 앱이 화면에 있는 동안 실패한다.
      await tapAgree(tester);
      await settle(tester);

      expect(_submits(), hasLength(2));
      expect(find.text(l(tester).message_agreement_fail), findsOneWidget);
      expect(
        statusReads(),
        reads,
        reason: 'the skipped check belonged to the first submit',
      );
      expect(privacy(), findsOneWidget, reason: 'the consent screen stays');
      await stop(tester);
    },
  );

  testWidgets(
    'the gate is turned off after a resume check was skipped, and the submit fails: no check runs',
    (tester) async {
      final held = Completer<int?>();
      tableGates[submitAgreementRpcKey] = (_) => held.future;
      await start(tester);
      await settle(tester);
      await tapAgree(tester);
      await tapAgree(tester);
      expect(_submits(), hasLength(1), reason: 'the submit is pending');
      background(tester);
      foreground(tester);
      await settle(tester);

      // 앱이 포털이 아닌 화면(네트워크 오류, 업데이트)을 보여 준다. 회원 확인은 꺼진다.
      await start(tester, enabled: false);
      await settle(tester, 5);
      expect(terms(), findsNothing);
      expect(privacy(), findsNothing);
      final reads = statusReads();

      held.complete(500);
      await settle(tester);

      expect(statusReads(), reads, reason: 'a gate that is off asks nothing');
      await stop(tester);
    },
  );

  testWidgets(
    'the same account signs in again while the submit of its earlier login is outstanding: consent starts again and is not locked',
    (tester) async {
      final heldEarlier = Completer<int?>();
      tableGates[submitAgreementRpcKey] =
          (index) => index == 0 ? heldEarlier.future : Future<int?>.value();
      await start(tester);
      await settle(tester);
      await tapAgree(tester);
      await tapAgree(tester);
      expect(_submits(), hasLength(1), reason: 'the first submit is pending');

      // 응답을 기다리는 동안 로그아웃하고 같은 계정으로 다시 로그인했다.
      await supabase.auth.signOut(scope: SignOutScope.local);
      await supabase.auth.signInWithPassword(email: 'a@test.com', password: 'x');
      await settle(tester);

      expect(terms(), findsOneWidget, reason: 'the new login starts again');
      await tapAgree(tester);
      expect(
        privacy(),
        findsOneWidget,
        reason: 'the request of the earlier login does not lock this login',
      );

      // 이전 로그인의 늦은 응답은 이 로그인의 화면을 바꾸지 않는다.
      heldEarlier.complete(null);
      await settle(tester);
      expect(privacy(), findsOneWidget);

      await tapAgree(tester);
      await settle(tester);
      expect(_submits(), hasLength(2));
      expect(find.text('protected $_a'), findsOneWidget);
      await stop(tester);
    },
  );

  testWidgets(
    'the same account signs in again while the failure notice of its earlier login is open: the notice is gone',
    (tester) async {
      tableGates[submitAgreementRpcKey] = (_) => Future<int?>.value(500);
      await start(tester);
      await settle(tester);
      await tapAgree(tester);
      await tapAgree(tester);
      await settle(tester);
      final notice = l(tester).message_agreement_fail;
      expect(find.text(notice), findsOneWidget);

      // 알림을 닫지 않았다. 프레임 사이에 로그아웃하고 같은 계정으로 다시 로그인했다.
      await supabase.auth.signOut(scope: SignOutScope.local);
      await supabase.auth.signInWithPassword(email: 'a@test.com', password: 'x');
      await settle(tester);

      expect(terms(), findsOneWidget, reason: 'the new login starts again');
      expect(
        find.text(notice),
        findsNothing,
        reason: 'the notice belonged to the earlier login',
      );
      expect(find.byType(AlertDialog), findsNothing);
      await stop(tester);
    },
  );

  testWidgets(
    'consent that the server no longer confirms in the same login is asked again from the terms step',
    (tester) async {
      await start(tester);
      await settle(tester);
      await tapAgree(tester);
      await tapAgree(tester);
      await settle(tester);
      expect(find.text('protected $_a'), findsOneWidget);
      expect(_submits(), hasLength(1));

      // 같은 로그인에서 서버의 동의가 없어졌다. 앱이 돌아와 다시 읽는다.
      mockRequiredAgreements.clear();
      background(tester);
      foreground(tester);
      await settle(tester);

      expect(
        terms(),
        findsOneWidget,
        reason: 'a new consent round starts with the terms',
      );
      expect(privacy(), findsNothing);
      expect(find.text('policy text terms ko'), findsOneWidget);
      expect(
        _submits(),
        hasLength(1),
        reason: 'nothing is sent for the new round before both presses',
      );

      // 새로 두 번 눌러야 저장한다.
      await tapAgree(tester);
      expect(privacy(), findsOneWidget);
      expect(_submits(), hasLength(1));
      await tapAgree(tester);
      await settle(tester);
      expect(_submits(), hasLength(2));
      expect(find.text('protected $_a'), findsOneWidget);
      await stop(tester);
    },
  );

  // 복귀한 직후, 다음 프레임을 그리기 전에는 화면에 이전 프레임의 동의 버튼이 남아
  // 있다. 그 버튼이 눌려도 저장하지 않는다. 저장하면, 복귀가 시작한 확인이 서버에
  // 저장된 동의를 읽고, 저장의 응답과 재확인보다 먼저 앱을 연다.
  testWidgets(
    'the agree button of the frame before a return from background is tapped before the next frame: nothing is saved',
    (tester) async {
      await start(tester);
      await settle(tester);
      await tapAgree(tester);
      expect(privacy(), findsOneWidget);
      final reads = statusReads();
      final held = Completer<int?>();
      tableGates[agreementStatusRpcKey] = (_) => held.future;

      background(tester);
      foreground(tester);
      // 프레임을 그리지 않았다. 확인은 시작됐고 화면에는 아직 개인정보 동의 버튼이 있다.
      expect(
        container.read(requiredAgreementGateProvider),
        isA<MemberGateChecking>(),
        reason: 'precondition: the return started a check',
      );
      await tester.tap(
        find.text(l(tester).label_button_agreement).hitTestable(),
      );
      await settle(tester, 5);

      expect(_submits(), isEmpty);
      expect(statusReads(), reads + 1, reason: 'the check of the return only');
      expect(find.byKey(const ValueKey('member-gate-checking')), findsOneWidget);

      // 확인이 끝나면(동의 없음) 같은 단계가 다시 나온다. 그때 누르면 저장한다.
      held.complete(null);
      await settle(tester);
      expect(privacy(), findsOneWidget);
      await tapAgree(tester);
      await settle(tester);
      expect(_submits(), hasLength(1));
      expect(find.text('protected $_a'), findsOneWidget);
      await stop(tester);
    },
  );

  // 확인이 다음 프레임보다 먼저 끝나도 같다. 이전 프레임의 동의 버튼은 게이트가 동의를
  // 기다리지 않는 어느 상태에서도 저장하지 않는다.
  final endedChecks = <(String, void Function(), Matcher)>[
    (
      'an unreadable status',
      () => rawTableBodies[agreementStatusRpcKey] = '{oops',
      isA<MemberGateUnavailable>(),
    ),
    (
      'a withdrawn account',
      () => rawTableBodies['user_profiles'] =
          '[{"id":"$_a","deleted_at":"2026-01-01T00:00:00Z"}]',
      isA<MemberGateInactive>(),
    ),
    ('a confirmed member', () => _agree(_a), isA<MemberGateMember>()),
  ];

  /// 앱이 뒤로 갔다가 돌아온다. 프레임을 그리지 않고 시간만 흘려 확인을 끝낸다.
  Future<void> returnAndEndTheCheckWithoutAFrame(
    WidgetTester tester,
    Matcher isEnded,
  ) async {
    background(tester);
    foreground(tester);
    MemberGateState gate() => container.read(requiredAgreementGateProvider);
    for (var i = 0; i < 30 && gate() is MemberGateChecking; i++) {
      await tester.binding.delayed(const Duration(milliseconds: 100));
      await tester.idle();
    }
    expect(
      gate(),
      isEnded,
      reason: 'precondition: the check ended before the next frame',
    );
  }

  for (final (ending, prepare, isEnded) in endedChecks) {
    testWidgets(
      'the agree button of the frame before a check that ended in $ending is tapped before the next frame: nothing is saved',
      (tester) async {
        await start(tester);
        await settle(tester);
        await tapAgree(tester);
        expect(privacy(), findsOneWidget);
        prepare();

        await returnAndEndTheCheckWithoutAFrame(tester, isEnded);
        await tester.tap(
          find.text(l(tester).label_button_agreement).hitTestable(),
        );
        await settle(tester, 5);

        expect(_submits(), isEmpty);
        expect(privacy(), findsNothing);
        await stop(tester);
      },
    );
  }

  // 탈퇴도 게이트가 이 계정의 동의를 기다리는 상태에서만 한다. 다른 상태의 화면(확인 중,
  // 확인 실패, 탈퇴 안내)에는 탈퇴 버튼이 없다. 그 상태에서 온 누름은 상태가 바뀌기
  // 전에 그린 프레임이나, 그때 열어 둔 확인 창의 것이다.
  testWidgets(
    'the withdraw button of the frame before a return from background is tapped before the next frame: no confirm dialog opens',
    (tester) async {
      await start(tester);
      await settle(tester);
      final held = Completer<int?>();
      tableGates[agreementStatusRpcKey] = (_) => held.future;

      background(tester);
      foreground(tester);
      expect(
        container.read(requiredAgreementGateProvider),
        isA<MemberGateChecking>(),
        reason: 'precondition: the return started a check',
      );
      await tester.tap(
        find.text(l(tester).label_mypage_withdrawal).hitTestable(),
      );
      await settle(tester, 5);

      expect(find.byType(AlertDialog), findsNothing);
      expect(deletes(), isEmpty);

      held.complete(null);
      await settle(tester);
      expect(terms(), findsOneWidget);
      await stop(tester);
    },
  );

  // 확인이 다음 프레임보다 먼저 끝나도 같다. 회원으로 끝난 확인은 여기에 없다. 그때는
  // 다음 프레임이 게이트의 화면 묶음을 없애므로, 열린 창이 있어도 함께 사라진다.
  for (final (ending, prepare, isEnded) in endedChecks.take(2)) {
    testWidgets(
      'the withdraw button of the frame before a check that ended in $ending is tapped before the next frame: no confirm dialog opens',
      (tester) async {
        await start(tester);
        await settle(tester);
        prepare();

        await returnAndEndTheCheckWithoutAFrame(tester, isEnded);
        await tester.tap(
          find.text(l(tester).label_mypage_withdrawal).hitTestable(),
        );
        await settle(tester, 5);

        expect(find.byType(AlertDialog), findsNothing);
        expect(deletes(), isEmpty);
        await stop(tester);
      },
    );
  }

  testWidgets(
    'self-deletion is confirmed while the check of a return from background is outstanding: nothing is deleted',
    (tester) async {
      await openWithdrawal(tester);
      final held = Completer<int?>();
      tableGates[agreementStatusRpcKey] = (_) => held.future;

      background(tester);
      foreground(tester);
      await settle(tester, 5);
      expect(
        container.read(requiredAgreementGateProvider),
        isA<MemberGateChecking>(),
        reason: 'precondition: the return started a check',
      );
      expect(
        find.byType(AlertDialog),
        findsOneWidget,
        reason: 'precondition: the confirm dialog is still open',
      );
      await tester.tap(
        find.text(l(tester).dialog_withdraw_button_ok).hitTestable(),
      );
      await untilReal(tester, () => deletes().isNotEmpty);
      await settle(tester, 5);

      expect(deletes(), isEmpty);
      expect(find.byType(AlertDialog), findsNothing);
      expect(supabase.auth.currentUser?.id, _a);

      held.complete(null);
      await settle(tester);
      expect(terms(), findsOneWidget);
      await stop(tester);
    },
  );

  testWidgets(
    'self-deletion is confirmed after the status became unreadable: nothing is deleted',
    (tester) async {
      await openWithdrawal(tester);
      rawTableBodies[agreementStatusRpcKey] = '{oops';

      background(tester);
      foreground(tester);
      await settle(tester);
      expect(
        container.read(requiredAgreementGateProvider),
        isA<MemberGateUnavailable>(),
        reason: 'precondition: the status could not be read',
      );
      expect(
        find.byType(AlertDialog),
        findsOneWidget,
        reason: 'precondition: the confirm dialog is still open',
      );
      await tester.tap(
        find.text(l(tester).dialog_withdraw_button_ok).hitTestable(),
      );
      await untilReal(tester, () => deletes().isNotEmpty);
      await settle(tester, 5);

      expect(deletes(), isEmpty);
      expect(find.byType(AlertDialog), findsNothing);
      expect(supabase.auth.currentUser?.id, _a);
      await stop(tester);
    },
  );

  testWidgets(
    'self-deletion is confirmed after the account was reported as withdrawn: nothing is deleted',
    (tester) async {
      await openWithdrawal(tester);
      rawTableBodies['user_profiles'] =
          '[{"id":"$_a","deleted_at":"2026-01-01T00:00:00Z"}]';

      background(tester);
      foreground(tester);
      await settle(tester);
      expect(
        container.read(requiredAgreementGateProvider),
        isA<MemberGateInactive>(),
        reason: 'precondition: the server reports the account as withdrawn',
      );
      expect(
        find.byType(AlertDialog),
        findsOneWidget,
        reason: 'precondition: the confirm dialog is still open',
      );
      await tester.tap(
        find.text(l(tester).dialog_withdraw_button_ok).hitTestable(),
      );
      await untilReal(tester, () => deletes().isNotEmpty);
      await settle(tester, 5);

      expect(deletes(), isEmpty);
      expect(find.byType(AlertDialog), findsNothing);
      await stop(tester);
    },
  );

  testWidgets('inactive alone (a system dialog) does not close the app', (
    tester,
  ) async {
    _agree(_a);
    await start(tester);
    await settle(tester);
    final reads = capturedMockRequests
        .where((u) => u.path.endsWith('/rest/v1/$agreementStatusRpcKey'))
        .length;

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(tester);

    expect(find.text('protected $_a'), findsOneWidget);
    expect(
      capturedMockRequests
          .where((u) => u.path.endsWith('/rest/v1/$agreementStatusRpcKey'))
          .length,
      reads,
    );
    await stop(tester);
  });

  testWidgets('a disabled gate blocks nothing (startup, error, update)', (
    tester,
  ) async {
    await start(tester, enabled: false);
    await settle(tester);

    expect(find.textContaining('protected'), findsOneWidget);
    expect(terms(), findsNothing);
    await stop(tester);
  });
}
