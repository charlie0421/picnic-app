import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:picnic_lib/core/config/environment.dart';
import 'package:picnic_lib/presentation/pages/my_page/my_profile.dart';
import 'package:picnic_lib/presentation/providers/blue_check_provider.dart';
import 'package:picnic_lib/presentation/screens/mypage_screen.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:yet_another_json_isolate/yet_another_json_isolate.dart';

import '../../../helpers/mock_data.dart';
import '../../../helpers/test_app.dart';
import '../../../helpers/test_environment.dart';

// Keep the real SDK and wire contract. Only JSON's worker-isolate round trip
// is replaced, as in jma_voting_dialog_dismiss_guard_test, for fake_async.
class _SyncJsonIsolate extends YAJsonIsolate {
  @override
  Future<void> initialize() async {}
  @override
  Future<void> dispose() async {}
  @override
  Future<String> encode(Object? value) async => jsonEncode(value);
  @override
  Future<dynamic> decode(String value) async => jsonDecode(value);
}

String _encode(Object value) =>
    base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');

int _sessionSerial = 0;
Map<String, dynamic> _session(String id) => {
  'access_token':
      '${_encode({'alg': 'HS256'})}.${_encode({'sub': id, 'jti': 'synthetic-${++_sessionSerial}', 'exp': DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000})}.synthetic',
  'token_type': 'bearer',
  'expires_in': 3600,
  'refresh_token': 'synthetic-refresh',
  'user': {
    'id': id,
    'aud': 'authenticated',
    'role': 'authenticated',
    'app_metadata': <String, dynamic>{},
    'user_metadata': <String, dynamic>{},
    'created_at': '2026-11-01T00:00:00Z',
  },
};

class _Backend {
  Object status = <String, dynamic>{
    'enabled': true,
    'phone_verified': false,
    'has_birth_date': false,
    'has_reward_gender': false,
    'purchase_eligible': false,
    'supported_regions': ['KR', 'US'],
  };
  final requests = <http.Request>[];
  Completer<http.Response>? startGate;
  Completer<http.Response>? statusGate;
  Completer<http.Response>? confirmGate;
  Completer<void>? confirmEntered;
  bool commitBeforeConfirmError = false;
  bool confirmChangesStatus = true;
  int statusHttpCode = 200;
  final statusHttpCodes = <int>[];
  int startStatus = 200;
  String? startError;
  String? confirmError;
  bool expired = false;
  DateTime? resendAt;

  http.Response json(Object? body, [int code = 200]) => http.Response(
    jsonEncode(body),
    code,
    headers: {'content-type': 'application/json'},
  );

  Future<http.Response> handle(http.Request request) async {
    requests.add(request);
    final path = request.url.path;
    http.Response result;
    if (path.endsWith('/token')) {
      result = json(_session('member-a'));
    } else if (path.endsWith('/get_blue_check_status')) {
      result = statusGate != null
          ? await statusGate!.future
          : json(
              status,
              statusHttpCodes.isEmpty
                  ? statusHttpCode
                  : statusHttpCodes.removeAt(0),
            );
    } else if (path.endsWith('/blue-phone-verification/start')) {
      result = startGate != null
          ? await startGate!.future
          : startError != null
          ? json({
              'code': startError,
              'message': 'raw-private-provider-error',
            }, 503)
          : json({
              'challenge_id': 'synthetic-challenge',
              'expires_at': DateTime.now()
                  .add(Duration(minutes: expired ? -1 : 5))
                  .toUtc()
                  .toIso8601String(),
              'resend_at':
                  (resendAt ??
                          DateTime.now().subtract(const Duration(seconds: 1)))
                      .toUtc()
                      .toIso8601String(),
            }, startStatus);
    } else if (path.endsWith('/blue-phone-verification/confirm')) {
      confirmEntered?.complete();
      confirmEntered = null;
      if (confirmGate != null) {
        result = await confirmGate!.future;
      } else if (confirmError != null) {
        if (commitBeforeConfirmError) {
          status = {...status as Map<String, dynamic>, 'phone_verified': true};
        }
        result = json({'code': confirmError}, 400);
      } else {
        if (confirmChangesStatus) {
          status = {...status as Map<String, dynamic>, 'phone_verified': true};
        }
        result = json({
          'verified': true,
          'verified_at': DateTime.now().toUtc().toIso8601String(),
        });
      }
    } else if (path.endsWith('/update_blue_reward_profile')) {
      status = {
        ...status as Map<String, dynamic>,
        'has_birth_date': true,
        'has_reward_gender': true,
      };
      result = json(status);
    } else if (path.endsWith('/user_profiles')) {
      result = json([
        MockData.userProfile(id: 'member-a', avatarUrl: null).toJson(),
      ]);
    } else if (path.endsWith('/artist_user_bookmark')) {
      result = json([]);
    } else if (path.endsWith('/logout')) {
      result = http.Response('', 204);
    } else {
      result = json({'code': 'unhandled'}, 500);
    }
    return http.Response(
      result.body,
      result.statusCode,
      headers: result.headers,
      request: request,
    );
  }

  List<http.Request> calls(String suffix) =>
      requests.where((r) => r.url.path.endsWith(suffix)).toList();
}

void main() {
  late _Backend backend;
  late SupabaseClient client;

  setUp(() async {
    initTestColors();
    Environment.initTestConfig({
      'app': {'inapp_appname_prefix': ''},
      'logging': {'level': 'off'},
      'storage': {'cdn_url': 'https://example.invalid'},
    });
    backend = _Backend();
    client = SupabaseClient(
      'https://example.invalid',
      'synthetic-anon',
      httpClient: MockClient(backend.handle),
      isolate: _SyncJsonIsolate(),
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    testSupabaseClient = client;
    await client.auth.recoverSession(jsonEncode(_session('member-a')));
  });

  tearDown(() async {
    testSupabaseClient = null;
    await client.dispose();
  });

  Future<void> pump(
    WidgetTester tester, {
    bool picnic = true,
    double textScale = 1,
  }) async {
    await tester.pumpWidget(
      buildTestApp(
        const MyProfilePage(),
        extraOverrides: [
          if (picnic) picnicBlueCheckEnabledProvider.overrideWithValue(true),
        ],
        locale: const Locale('en'),
        textScaler: TextScaler.linear(textScale),
        userProfile: MockData.userProfile(
          id: 'member-a',
          avatarUrl: null,
        ).copyWith(gender: 'other'),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String key) async {
    final target = find.byKey(Key(key));
    await Scrollable.ensureVisible(tester.element(target), alignment: .45);
    await tester.pump();
    await tester.tap(target);
  }

  Future<void> open(WidgetTester tester) async {
    await pump(tester);
    await tap(tester, 'blue-check-entry');
    await tester.pumpAndSettle();
  }

  Future<void> send(WidgetTester tester) async {
    await tester.enterText(
      find.byKey(const Key('blue-phone')),
      '+821012345678',
    );
    await tap(tester, 'blue-send');
    await tester.pumpAndSettle();
  }

  testWidgets('confirmed duplicate offers immediate number change only', (
    tester,
  ) async {
    backend.startGate = Completer<http.Response>()
      ..complete(backend.json({'code': 'BLUE_SMS_PHONE_IN_USE'}, 409));
    await open(tester);
    await send(tester);
    expect(
      find.text(
        'This number is already verified. Please use a different phone number.',
      ),
      findsOneWidget,
    );
    expect(find.text('Verify with another number'), findsOneWidget);
    expect(find.byKey(const Key('blue-retry')), findsNothing);
    expect(find.byKey(const Key('blue-confirm')), findsNothing);
    expect(backend.calls('/start'), hasLength(1));
    await tap(tester, 'blue-restart');
    await tester.pumpAndSettle();
    final field = find.byKey(const Key('blue-phone'));
    expect(tester.widget<TextFormField>(field).controller!.text, isEmpty);
    backend.startGate = null;
    await tester.enterText(field, '+821087654321');
    await tap(tester, 'blue-send');
    await tester.pumpAndSettle();
    final attempts = backend
        .calls('/start')
        .map((r) => jsonDecode(r.body))
        .toList();
    expect(attempts, hasLength(2));
    expect(attempts.last['request_id'], isNot(attempts.first['request_id']));
    expect(find.byKey(const Key('blue-confirm')), findsOneWidget);
  });

  testWidgets('generic SMS limit keeps its cooldown and original message', (
    tester,
  ) async {
    backend.startGate = Completer<http.Response>()
      ..complete(backend.json({'code': 'BLUE_SMS_LIMITED'}, 429));
    await open(tester);
    await send(tester);
    expect(
      find.text('Too many attempts. Wait before trying again.'),
      findsOneWidget,
    );
    expect(find.text('Verify with another number'), findsNothing);
    final restart = tester.widget<OutlinedButton>(
      find.byKey(const Key('blue-restart')),
    );
    expect(restart.onPressed, isNull);
  });

  test(
    'F1 initial status recovery does not manufacture an action failure',
    () async {
      final c = BlueCheckController(client, refreshProfile: () async {});
      addTearDown(c.dispose);
      backend.statusHttpCode = 503;
      await c.refresh();
      expect(c.status, isNull);
      backend.statusHttpCode = 200;
      await c.refresh();
      expect(c.status?.enabled, true);
      expect(c.failure, isNull);
    },
  );

  for (final terminal in [
    BlueCheckFailure.expired,
    BlueCheckFailure.requestConflict,
  ]) {
    test(
      'F1 terminal $terminal survives unknown and recovered status without reviving a request',
      () async {
        final c = BlueCheckController(client, refreshProfile: () async {});
        addTearDown(c.dispose);
        await c.refresh();
        if (terminal == BlueCheckFailure.requestConflict) {
          backend.startError = 'BLUE_SMS_REQUEST_CONFLICT';
        }
        await c.send(phone: '+821012345678', region: 'KR');
        if (terminal == BlueCheckFailure.expired) {
          backend.confirmError = 'BLUE_SMS_EXPIRED';
          await c.confirm('123456');
        }
        expect(c.failure, terminal);
        backend.statusHttpCode = 503;
        await c.refresh();
        expect(c.failure, terminal);
        backend.statusHttpCode = 200;
        await c.refresh();
        expect(c.failure, terminal);
        final starts = backend.calls('/start').length;
        final confirms = backend.calls('/confirm').length;
        await c.retry();
        await c.confirm('123456');
        expect(backend.calls('/start'), hasLength(starts));
        expect(backend.calls('/confirm'), hasLength(confirms));
        c.setActive(false);
        c.setActive(true);
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);
        expect(c.failure, terminal);
      },
    );
  }

  test('F1 authoritative enabled clears a prior disabled action', () async {
    final c = BlueCheckController(client, refreshProfile: () async {});
    addTearDown(c.dispose);
    await c.refresh();
    backend.startError = 'BLUE_SMS_DISABLED';
    await c.send(phone: '+821012345678', region: 'KR');
    expect(c.failure, BlueCheckFailure.disabled);
    await c.refresh();
    expect(c.status?.enabled, true);
    expect(c.failure, isNull);
  });

  testWidgets('F5 known-audience status loading shows only progress', (
    tester,
  ) async {
    await open(tester);
    backend.statusGate = Completer<http.Response>();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.byKey(const Key('blue-status-retry')), findsNothing);
    expect(find.textContaining('We could not confirm'), findsNothing);
    backend.statusGate!.complete(backend.json(backend.status));
    await tester.pumpAndSettle();
  });

  test(
    'F2 held confirm keeps initiating token across actual refresh and later requests use new token',
    () async {
      var profileRefreshes = 0;
      final c = BlueCheckController(
        client,
        refreshProfile: () async {
          profileRefreshes++;
        },
      );
      addTearDown(c.dispose);
      await c.refresh();
      await c.send(phone: '+821012345678', region: 'KR');
      final initiatingToken = client.auth.currentSession!.accessToken;
      final gate = backend.confirmGate = Completer<http.Response>();
      final entered = backend.confirmEntered = Completer<void>();
      final confirming = c.confirm('123456');
      await entered.future;
      await client.auth.refreshSession();
      final refreshedToken = client.auth.currentSession!.accessToken;
      expect(refreshedToken, isNot(initiatingToken));
      backend.status = {
        ...backend.status as Map<String, dynamic>,
        'phone_verified': true,
      };
      gate.complete(
        backend.json({
          'verified': true,
          'verified_at': DateTime.now().toUtc().toIso8601String(),
        }),
      );
      await confirming;
      expect(
        backend.calls('/confirm').single.headers['authorization'],
        'Bearer $initiatingToken',
      );
      expect(
        backend.calls('/get_blue_check_status').last.headers['authorization'],
        'Bearer $refreshedToken',
      );
      expect(c.status?.phoneVerified, true);
      expect(profileRefreshes, 1);
      await c.saveBenefits(birthDate: DateTime(2000, 1, 1), gender: 'female');
      expect(
        backend
            .calls('/update_blue_reward_profile')
            .single
            .headers['authorization'],
        'Bearer $refreshedToken',
      );
    },
  );

  test(
    'F2 held confirm A B A completion cannot grant or refresh the new session',
    () async {
      var profileRefreshes = 0;
      final c = BlueCheckController(
        client,
        refreshProfile: () async {
          profileRefreshes++;
        },
      );
      addTearDown(c.dispose);
      await c.refresh();
      await c.send(phone: '+821012345678', region: 'KR');
      final oldToken = client.auth.currentSession!.accessToken;
      final gate = backend.confirmGate = Completer<http.Response>();
      final entered = backend.confirmEntered = Completer<void>();
      final confirming = c.confirm('123456');
      await entered.future;
      await client.auth.recoverSession(jsonEncode(_session('member-b')));
      await client.auth.recoverSession(jsonEncode(_session('member-a')));
      expect(client.auth.currentSession!.accessToken, isNot(oldToken));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      final reads = backend.calls('/get_blue_check_status').length;
      gate.complete(
        backend.json({
          'verified': true,
          'verified_at': DateTime.now().toUtc().toIso8601String(),
        }),
      );
      await confirming;
      expect(c.status?.phoneVerified, isNot(true));
      expect(c.hasRequest, false);
      expect(profileRefreshes, 0);
      expect(backend.calls('/get_blue_check_status'), hasLength(reads));
      expect(
        backend.calls('/confirm').single.headers['authorization'],
        'Bearer $oldToken',
      );
    },
  );

  testWidgets(
    'F2 held confirm hidden response is ignored and resume uses authoritative status',
    (tester) async {
      await open(tester);
      await send(tester);
      final gate = backend.confirmGate = Completer<http.Response>();
      await tester.enterText(find.byKey(const Key('blue-code')), '123456');
      await tap(tester, 'blue-confirm');
      await tester.pump();
      expect(backend.calls('/confirm'), hasLength(1));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      gate.complete(
        backend.json({
          'verified': true,
          'verified_at': DateTime.now().toUtc().toIso8601String(),
        }),
      );
      await tester.pump();
      expect(find.byKey(const Key('blue-check-badge')), findsNothing);
      backend.status = {
        ...backend.status as Map<String, dynamic>,
        'phone_verified': true,
      };
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, 800));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('blue-check-badge')), findsOneWidget);
      expect(find.textContaining('We could not confirm'), findsNothing);
      expect(backend.calls('/confirm'), hasLength(1));
      expect(backend.calls('/get_blue_check_status'), hasLength(2));
    },
  );

  test(
    'F2 auth error after session loss clears Blue private request state',
    () async {
      final c = BlueCheckController(client, refreshProfile: () async {});
      addTearDown(c.dispose);
      await c.refresh();
      await c.send(phone: '+821012345678', region: 'KR');
      await client.auth.signOut();
      // ignore: invalid_use_of_internal_member
      client.auth.notifyException(
        const AuthException('synthetic-private-refresh-error'),
      );
      await Future<void>.delayed(Duration.zero);
      expect(c.ownerId, isNull);
      expect(c.hasRequest, false);
      expect(c.status, isNull);
    },
  );

  testWidgets(
    'My Page shows eligible bonus without a phone badge before opening details',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 700);
      addTearDown(tester.view.reset);
      backend.status = {
        ...backend.status as Map<String, dynamic>,
        'has_birth_date': true,
        'has_reward_gender': true,
        'purchase_eligible': true,
      };
      await tester.pumpWidget(
        buildTestApp(
          const MyPageScreen(),
          overrideNavigation: false,
          extraOverrides: [
            picnicBlueCheckEnabledProvider.overrideWithValue(true),
          ],
          locale: const Locale('en'),
          textScaler: const TextScaler.linear(2),
          userProfile: MockData.userProfile(id: 'member-a', avatarUrl: null),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Phone verification').hitTestable(), findsOneWidget);
      expect(find.text('Not verified').hitTestable(), findsOneWidget);
      expect(find.text('Purchase bonus').hitTestable(), findsOneWidget);
      expect(find.text('Eligible').hitTestable(), findsOneWidget);
      expect(find.byKey(const Key('blue-check-badge')), findsNothing);
      expect(find.byKey(const Key('blue-phone')), findsNothing);

      await tester.tap(find.text('Verify phone'));
      await tester.pumpAndSettle();
      expect(find.byType(MyProfilePage), findsOneWidget);
      expect(find.byKey(const Key('blue-phone')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('normal own-profile entry is driven by server status', (
    tester,
  ) async {
    await pump(tester);
    expect(find.byKey(const Key('blue-check-entry')), findsOneWidget);
    expect(find.byKey(const Key('blue-check-badge')), findsNothing);
    expect(find.text('Not verified'), findsOneWidget);
    expect(find.text('Not eligible'), findsOneWidget);
    expect(backend.calls('/get_blue_check_status'), hasLength(1));
  });

  testWidgets(
    'H3 transient initial status retries once with no unknown-audience CTA',
    (tester) async {
      backend.statusHttpCodes.addAll([503, 200]);
      await pump(tester);
      expect(find.byKey(const Key('blue-check-entry')), findsNothing);
      expect(find.byKey(const Key('blue-status-retry')), findsNothing);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(backend.calls('/get_blue_check_status'), hasLength(2));
      expect(find.byKey(const Key('blue-check-entry')), findsOneWidget);
    },
  );

  testWidgets('H3 persistent initial transient failure stops after one retry', (
    tester,
  ) async {
    backend.statusHttpCode = 503;
    await pump(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(minutes: 1));
    expect(backend.calls('/get_blue_check_status'), hasLength(2));
    expect(find.byKey(const Key('blue-check-entry')), findsNothing);
    expect(find.byKey(const Key('blue-status-retry')), findsNothing);
  });

  testWidgets('H3 missing initial backend stays hidden without retrying', (
    tester,
  ) async {
    backend.statusHttpCode = 404;
    await pump(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(backend.calls('/get_blue_check_status'), hasLength(1));
    expect(find.byKey(const Key('blue-check-entry')), findsNothing);
  });

  testWidgets('TTJA never requests Blue status', (tester) async {
    Environment.initTestConfig({
      'app': {'inapp_appname_prefix': 'TTJA_'},
      'logging': {'level': 'off'},
    });
    await pump(tester, picnic: false);
    expect(find.byKey(const Key('blue-check-entry')), findsNothing);
    expect(backend.calls('/get_blue_check_status'), isEmpty);
  });

  for (final status in <Object>[
    {
      'enabled': false,
      'phone_verified': true,
      'has_birth_date': true,
      'has_reward_gender': true,
      'purchase_eligible': true,
      'supported_regions': ['KR'],
    },
    {'enabled': 'true', 'phone_verified': true},
    [],
  ]) {
    testWidgets('disabled or malformed status hides badge and entry: $status', (
      tester,
    ) async {
      backend.status = status;
      await pump(tester);
      expect(find.byKey(const Key('blue-check-entry')), findsNothing);
      expect(find.byKey(const Key('blue-check-badge')), findsNothing);
    });
  }

  testWidgets('empty supported regions are explained on the card', (
    tester,
  ) async {
    backend.status = {
      ...backend.status as Map<String, dynamic>,
      'supported_regions': <String>[],
    };
    await pump(tester);
    expect(
      find.text(
        'Phone verification is currently unavailable. Try again later.',
      ),
      findsOneWidget,
    );
    expect(find.text('Verify phone'), findsNothing);
    expect(find.byKey(const Key('blue-phone')), findsNothing);
  });

  testWidgets(
    'an issued code remains usable after supported regions are removed',
    (tester) async {
      await open(tester);
      await send(tester);
      backend.status = {
        ...backend.status as Map<String, dynamic>,
        'supported_regions': <String>[],
      };
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('blue-code')), findsOneWidget);
      expect(
        tester
            .widget<OutlinedButton>(find.byKey(const Key('blue-resend')))
            .onPressed,
        isNull,
      );
      await tester.enterText(find.byKey(const Key('blue-code')), '123456');
      await tap(tester, 'blue-confirm');
      await tester.pumpAndSettle();
      expect(backend.calls('/confirm'), hasLength(1));
      await tester.drag(find.byType(ListView).first, const Offset(0, 800));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('blue-check-badge')), findsOneWidget);
    },
  );

  testWidgets('verified incomplete member keeps badge and sees benefit setup', (
    tester,
  ) async {
    backend.status = {
      ...backend.status as Map<String, dynamic>,
      'phone_verified': true,
    };
    await open(tester);
    expect(find.byKey(const Key('blue-check-badge')), findsOneWidget);
    expect(find.byKey(const Key('blue-benefit-setup')), findsOneWidget);
    expect(find.text('Profile setup needed'), findsOneWidget);
    expect(find.byKey(const Key('blue-phone')), findsNothing);
  });

  testWidgets(
    'benefit form sends unchanged birth date as null and never defaults gender',
    (tester) async {
      backend.status = {
        ...backend.status as Map<String, dynamic>,
        'phone_verified': true,
        'has_birth_date': true,
      };
      await open(tester);
      expect(find.byKey(const Key('blue-birth-date')), findsNothing);
      await tap(tester, 'blue-benefit-save');
      await tester.pumpAndSettle();
      expect(backend.calls('/update_blue_reward_profile'), isEmpty);
      await tap(tester, 'blue-gender');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Female').last);
      await tester.pumpAndSettle();
      await tap(tester, 'blue-benefit-save');
      await tester.pumpAndSettle();
      expect(
        jsonDecode(backend.calls('/update_blue_reward_profile').single.body),
        {'p_birth_date': null, 'p_gender': 'female'},
      );
      expect(backend.calls('/get_blue_check_status'), hasLength(2));
      expect(backend.calls('/user_profiles'), hasLength(1));
      expect(find.byKey(const Key('blue-benefit-setup')), findsNothing);
    },
  );

  testWidgets(
    'benefit date picker sends date-only and unchanged gender as null',
    (tester) async {
      backend.status = {
        ...backend.status as Map<String, dynamic>,
        'phone_verified': true,
        'has_reward_gender': true,
      };
      await open(tester);
      expect(find.byKey(const Key('blue-gender')), findsNothing);
      await tap(tester, 'blue-birth-date');
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tap(tester, 'blue-benefit-save');
      await tester.pumpAndSettle();
      expect(
        jsonDecode(backend.calls('/update_blue_reward_profile').single.body),
        {'p_birth_date': '2000-01-01', 'p_gender': null},
      );
      expect(backend.calls('/get_blue_check_status'), hasLength(2));
      expect(backend.calls('/user_profiles'), hasLength(1));
    },
  );

  testWidgets('default-deny also blocks TTJA with an empty legacy prefix', (
    tester,
  ) async {
    await pump(tester, picnic: false);
    expect(backend.calls('/get_blue_check_status'), isEmpty);
    expect(find.byKey(const Key('blue-check-entry')), findsNothing);
  });

  testWidgets('resend cooldown disables resend and changing number', (
    tester,
  ) async {
    backend.resendAt = DateTime.now().add(const Duration(minutes: 2));
    await open(tester);
    await send(tester);
    expect(
      tester
          .widget<OutlinedButton>(find.byKey(const Key('blue-resend')))
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<TextButton>(find.byKey(const Key('blue-restart')))
          .onPressed,
      isNull,
    );
    expect(backend.calls('/start'), hasLength(1));
  });

  testWidgets(
    'background discards late response and resume retries the original UUID',
    (tester) async {
      backend.startGate = Completer<http.Response>();
      await open(tester);
      await tester.enterText(
        find.byKey(const Key('blue-phone')),
        '+821012345678',
      );
      await tap(tester, 'blue-send');
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      backend.startGate!.complete(
        backend.json({
          'challenge_id': 'background-challenge',
          'expires_at': DateTime.now()
              .add(const Duration(minutes: 5))
              .toUtc()
              .toIso8601String(),
          'resend_at': DateTime.now().toUtc().toIso8601String(),
        }),
      );
      await tester.pump();
      expect(find.byKey(const Key('blue-confirm')), findsNothing);
      backend.startGate = null;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      await tap(tester, 'blue-retry');
      await tester.pumpAndSettle();
      expect(
        jsonDecode(backend.calls('/start')[0].body)['request_id'],
        jsonDecode(backend.calls('/start')[1].body)['request_id'],
      );
      expect(find.byKey(const Key('blue-code')), findsOneWidget);
    },
  );

  testWidgets('logout removes an existing badge immediately', (tester) async {
    backend.status = {
      ...backend.status as Map<String, dynamic>,
      'phone_verified': true,
    };
    await pump(tester);
    expect(find.byKey(const Key('blue-check-badge')), findsOneWidget);
    await client.auth.signOut();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('blue-check-badge')), findsNothing);
    expect(find.byKey(const Key('blue-check-entry')), findsNothing);
  });

  testWidgets(
    'large text form accepts pasted phone and code without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await pump(tester, textScale: 2);
      await tap(tester, 'blue-check-entry');
      await tester.pumpAndSettle();
      await send(tester);
      await tester.ensureVisible(find.byKey(const Key('blue-code')));
      await tester.enterText(find.byKey(const Key('blue-code')), '1234567890');
      await tap(tester, 'blue-confirm');
      await tester.pumpAndSettle();
      expect(
        jsonDecode(backend.calls('/confirm').single.body)['code'],
        '1234567890',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('changing number starts a new request UUID', (tester) async {
    await open(tester);
    await send(tester);
    await tap(tester, 'blue-restart');
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('blue-phone')),
      '+821087654321',
    );
    await tap(tester, 'blue-send');
    await tester.pumpAndSettle();
    final first = jsonDecode(backend.calls('/start')[0].body) as Map;
    final second = jsonDecode(backend.calls('/start')[1].body) as Map;
    expect(second['phone'], '+821087654321');
    expect(second['request_id'], isNot(first['request_id']));
  });

  testWidgets(
    'returning to account A cannot consume its previous-session challenge',
    (tester) async {
      final accountAToken = client.auth.currentSession!.accessToken;
      backend.startGate = Completer<http.Response>();
      await open(tester);
      await tester.enterText(
        find.byKey(const Key('blue-phone')),
        '+821012345678',
      );
      await tap(tester, 'blue-send');
      await tester.pump();
      expect(backend.calls('/start'), hasLength(1));
      expect(
        backend.calls('/start').single.headers['authorization'],
        'Bearer $accountAToken',
      );
      await client.auth.recoverSession(jsonEncode(_session('member-b')));
      await client.auth.recoverSession(jsonEncode(_session('member-a')));
      backend.startGate!.complete(
        backend.json({
          'challenge_id': 'previous-session-challenge',
          'expires_at': DateTime.now()
              .add(const Duration(minutes: 5))
              .toUtc()
              .toIso8601String(),
          'resend_at': DateTime.now().toUtc().toIso8601String(),
        }),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('blue-confirm')), findsNothing);
      expect(find.text('+821012345678'), findsNothing);
      expect(backend.calls('/confirm'), isEmpty);
    },
  );

  for (final entry in <String, BlueCheckFailure>{
    'BLUE_SMS_INVALID_INPUT': BlueCheckFailure.invalidInput,
    'BLUE_SMS_UNSUPPORTED_REGION': BlueCheckFailure.unsupportedRegion,
    'BLUE_SMS_CLIENT_IP_UNAVAILABLE': BlueCheckFailure.clientIpUnavailable,
    'BLUE_SMS_DISABLED': BlueCheckFailure.disabled,
    'BLUE_SMS_REQUEST_CONFLICT': BlueCheckFailure.requestConflict,
    'BLUE_SMS_PENDING': BlueCheckFailure.pending,
    'BLUE_SMS_EXPIRED': BlueCheckFailure.expired,
    'BLUE_SMS_INCORRECT_CODE': BlueCheckFailure.incorrectCode,
    'BLUE_SMS_LIMITED': BlueCheckFailure.limited,
    'BLUE_SMS_UNAVAILABLE': BlueCheckFailure.unavailable,
    'RAW_UNKNOWN_PROVIDER_ERROR': BlueCheckFailure.unavailable,
  }.entries) {
    test('backend ${entry.key} maps to a safe typed state', () async {
      backend.startError = entry.key;
      final controller = BlueCheckController(
        client,
        refreshProfile: () async {},
      );
      addTearDown(controller.dispose);
      await controller.refresh();
      await controller.send(phone: '+821012345678', region: 'KR');
      expect(controller.failure, entry.value);
      expect(controller.busy, false);
      expect(controller.status?.phoneVerified, isNot(true));
    });
  }

  testWidgets('disposed page ignores a pending send response', (tester) async {
    backend.startGate = Completer<http.Response>();
    await open(tester);
    await tester.enterText(
      find.byKey(const Key('blue-phone')),
      '+821012345678',
    );
    await tap(tester, 'blue-send');
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    backend.startGate!.complete(
      backend.json({
        'challenge_id': 'disposed-challenge',
        'expires_at': DateTime.now()
            .add(const Duration(minutes: 5))
            .toUtc()
            .toIso8601String(),
        'resend_at': DateTime.now().toUtc().toIso8601String(),
      }),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(backend.calls('/confirm'), isEmpty);
  });

  testWidgets(
    'send and confirmation use exact contract then refresh authoritative status',
    (tester) async {
      await open(tester);
      await send(tester);
      final start = jsonDecode(backend.calls('/start').single.body) as Map;
      expect(start.keys, unorderedEquals(['phone', 'region', 'request_id']));
      expect(start['phone'], '+821012345678');
      expect(start['region'], 'KR');
      expect(start['request_id'], matches(RegExp(r'^[0-9a-f-]{36}$')));
      await tester.enterText(find.byKey(const Key('blue-code')), '123456');
      await tap(tester, 'blue-confirm');
      await tester.pumpAndSettle();
      expect(jsonDecode(backend.calls('/confirm').single.body), {
        'challenge_id': 'synthetic-challenge',
        'code': '123456',
      });
      expect(find.byKey(const Key('blue-benefit-setup')), findsOneWidget);
      expect(backend.calls('/get_blue_check_status').length, greaterThan(1));
      await tester.drag(find.byType(ListView).first, const Offset(0, 800));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('blue-check-badge')), findsOneWidget);
    },
  );

  testWidgets(
    '202 retries the same request and intentional resend uses a new UUID',
    (tester) async {
      backend.startStatus = 202;
      await open(tester);
      await send(tester);
      expect(find.byKey(const Key('blue-confirm')), findsNothing);
      await tap(tester, 'blue-retry');
      await tester.pumpAndSettle();
      expect(
        jsonDecode(backend.calls('/start')[0].body)['request_id'],
        jsonDecode(backend.calls('/start')[1].body)['request_id'],
      );
      backend.startStatus = 200;
      await tap(tester, 'blue-retry');
      await tester.pumpAndSettle();
      await tap(tester, 'blue-resend');
      await tester.pumpAndSettle();
      expect(
        jsonDecode(backend.calls('/start')[2].body)['request_id'],
        isNot(jsonDecode(backend.calls('/start')[3].body)['request_id']),
      );
    },
  );

  testWidgets('expired challenge cannot confirm and offers restart', (
    tester,
  ) async {
    backend.confirmError = 'BLUE_SMS_EXPIRED';
    await open(tester);
    await send(tester);
    await tester.enterText(find.byKey(const Key('blue-code')), '123456');
    await tap(tester, 'blue-confirm');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('blue-restart')), findsOneWidget);
    expect(find.byKey(const Key('blue-confirm')), findsNothing);
    expect(backend.calls('/confirm'), hasLength(1));
  });

  testWidgets('transport loss retains UUID without exposing raw errors', (
    tester,
  ) async {
    backend.startError = 'BLUE_SMS_UNAVAILABLE';
    await open(tester);
    await send(tester);
    expect(find.textContaining('raw-private-provider-error'), findsNothing);
    backend.startError = null;
    await tap(tester, 'blue-retry');
    await tester.pumpAndSettle();
    expect(
      jsonDecode(backend.calls('/start')[0].body)['request_id'],
      jsonDecode(backend.calls('/start')[1].body)['request_id'],
    );
  });

  testWidgets('H2 same-owner token refresh keeps code draft and challenge', (
    tester,
  ) async {
    await open(tester);
    await send(tester);
    await tester.enterText(find.byKey(const Key('blue-code')), '123456');
    await client.auth.refreshSession();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('blue-code')), findsOneWidget);
    expect(find.text('123456'), findsOneWidget);
    await tap(tester, 'blue-confirm');
    await tester.pumpAndSettle();
    expect(backend.calls('/start'), hasLength(1));
    expect(
      jsonDecode(backend.calls('/confirm').single.body)['challenge_id'],
      'synthetic-challenge',
    );
    expect(
      backend.calls('/confirm').single.headers['authorization'],
      'Bearer ${client.auth.currentSession!.accessToken}',
    );
  });

  testWidgets(
    'H2 refresh during pending send preserves UUID without an automatic send',
    (tester) async {
      backend.startGate = Completer<http.Response>();
      await open(tester);
      await tester.enterText(
        find.byKey(const Key('blue-phone')),
        '+821012345678',
      );
      await tap(tester, 'blue-send');
      await tester.pump();
      await client.auth.refreshSession();
      backend.startGate!.complete(
        backend.json({
          'challenge_id': 'refreshed-challenge',
          'expires_at': DateTime.now()
              .add(const Duration(minutes: 5))
              .toUtc()
              .toIso8601String(),
          'resend_at': DateTime.now().toUtc().toIso8601String(),
        }, 202),
      );
      await tester.pumpAndSettle();
      expect(backend.calls('/start'), hasLength(1));
      backend.startGate = null;
      await tap(tester, 'blue-retry');
      await tester.pumpAndSettle();
      expect(
        jsonDecode(backend.calls('/start')[0].body)['request_id'],
        jsonDecode(backend.calls('/start')[1].body)['request_id'],
      );
    },
  );

  test('H3 stale gated status cannot approve A after A B A', () async {
    final controller = BlueCheckController(client, refreshProfile: () async {});
    addTearDown(controller.dispose);
    await controller.refresh();
    final oldStatus = {
      ...backend.status as Map<String, dynamic>,
      'phone_verified': true,
    };
    backend.statusGate = Completer<http.Response>();
    final gate = backend.statusGate!;
    final stale = controller.refresh();
    await Future<void>.delayed(Duration.zero);
    await client.auth.recoverSession(jsonEncode(_session('member-b')));
    await client.auth.recoverSession(jsonEncode(_session('member-a')));
    backend.statusGate = null;
    gate.complete(backend.json(oldStatus));
    await stale;
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(controller.status?.phoneVerified, isNot(true));
  });

  test(
    'H3 HTTP status failure retains the same request and cooldown',
    () async {
      final controller = BlueCheckController(
        client,
        refreshProfile: () async {},
      );
      addTearDown(controller.dispose);
      backend.startStatus = 202;
      backend.resendAt = DateTime.now().add(const Duration(minutes: 2));
      await controller.refresh();
      await controller.send(phone: '+821012345678', region: 'KR');
      backend.statusHttpCode = 503;
      await controller.refresh();
      expect(controller.status, isNull);
      expect(controller.hasRequest, true);
      expect(controller.resendSeconds, greaterThan(0));
      backend.statusHttpCode = 200;
      await controller.refresh();
      await controller.retry();
      expect(
        jsonDecode(backend.calls('/start')[0].body)['request_id'],
        jsonDecode(backend.calls('/start')[1].body)['request_id'],
      );
    },
  );

  test(
    'H4 replayed auth error with valid session does not erase controller state',
    () async {
      // ignore: invalid_use_of_internal_member
      client.auth.notifyException(
        const AuthException('synthetic-refresh-failure'),
      );
      final controller = BlueCheckController(
        client,
        refreshProfile: () async {},
      );
      addTearDown(controller.dispose);
      await controller.refresh();
      await controller.send(phone: '+821012345678', region: 'KR');
      expect(controller.hasChallenge, true);
      expect(controller.ownerId, 'member-a');
    },
  );

  test(
    'M2 and M3 ambiguous confirm reconciles committed server status and clears prior error',
    () async {
      var refreshes = 0;
      final controller = BlueCheckController(
        client,
        refreshProfile: () async {
          refreshes++;
        },
      );
      addTearDown(controller.dispose);
      await controller.refresh();
      await controller.send(phone: '+821012345678', region: 'KR');
      backend.confirmError = 'BLUE_SMS_UNAVAILABLE';
      backend.commitBeforeConfirmError = true;
      await controller.confirm('123456');
      expect(controller.status?.phoneVerified, true);
      expect(controller.failure, isNull);
      expect(controller.hasRequest, false);
      expect(refreshes, 1);
    },
  );

  test(
    'M3 ambiguous uncommitted confirm keeps challenge for explicit retry',
    () async {
      final controller = BlueCheckController(
        client,
        refreshProfile: () async {},
      );
      addTearDown(controller.dispose);
      await controller.refresh();
      await controller.send(phone: '+821012345678', region: 'KR');
      backend.confirmError = 'BLUE_SMS_UNAVAILABLE';
      await controller.confirm('123456');
      expect(controller.status?.phoneVerified, false);
      expect(controller.hasChallenge, true);
      expect(controller.failure, BlueCheckFailure.unavailable);
      expect(backend.calls('/get_blue_check_status'), hasLength(2));
      backend.confirmError = null;
      await controller.confirm('123456');
      expect(controller.status?.phoneVerified, true);
      expect(backend.calls('/start'), hasLength(1));
    },
  );

  test(
    'M2 positive Edge response conflicting with status cannot approve badge',
    () async {
      final controller = BlueCheckController(
        client,
        refreshProfile: () async {},
      );
      addTearDown(controller.dispose);
      backend.confirmChangesStatus = false;
      await controller.refresh();
      await controller.send(phone: '+821012345678', region: 'KR');
      await controller.confirm('123456');
      expect(controller.status?.phoneVerified, false);
      expect(controller.failure, BlueCheckFailure.unavailable);
      expect(controller.hasChallenge, true);
    },
  );

  test(
    'M4 skewed local expiry is advisory and resend waiting is bounded',
    () async {
      final controller = BlueCheckController(
        client,
        refreshProfile: () async {},
      );
      addTearDown(controller.dispose);
      backend.expired = true;
      backend.resendAt = DateTime.now().add(const Duration(days: 100));
      await controller.refresh();
      await controller.send(phone: '+821012345678', region: 'KR');
      expect(controller.expired, false);
      expect(controller.resendSeconds, inInclusiveRange(1, 300));
      await controller.confirm('123456');
      expect(backend.calls('/confirm'), hasLength(1));
      expect(controller.status?.phoneVerified, true);
    },
  );

  testWidgets(
    'H3 failed resume status hides confirmation but retains request for bounded recovery',
    (tester) async {
      backend.startStatus = 202;
      await open(tester);
      await send(tester);
      final good = backend.status;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      backend.status = <String, dynamic>{};
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      // The form collapses on resume. Its retry button can be above the viewport.
      await tester.ensureVisible(
        find.byKey(const Key('blue-status-retry'), skipOffstage: false),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('blue-check-badge')), findsNothing);
      expect(find.byKey(const Key('blue-confirm')), findsNothing);
      expect(find.byKey(const Key('blue-status-retry')), findsOneWidget);
      backend.status = good;
      await tap(tester, 'blue-status-retry');
      await tester.pumpAndSettle();
      backend.startStatus = 200;
      await tap(tester, 'blue-retry');
      await tester.pumpAndSettle();
      expect(
        jsonDecode(backend.calls('/start')[0].body)['request_id'],
        jsonDecode(backend.calls('/start')[1].body)['request_id'],
      );
      expect(find.byKey(const Key('blue-code')), findsOneWidget);
    },
  );

  testWidgets('H4 auth stream error retains active same-owner challenge', (
    tester,
  ) async {
    await open(tester);
    await send(tester);
    await tester.enterText(find.byKey(const Key('blue-code')), '123456');
    // Same primitive the SDK uses for a transient refresh failure.
    // ignore: invalid_use_of_internal_member
    client.auth.notifyException(
      const AuthException('synthetic-private-refresh-error'),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('blue-code')), findsOneWidget);
    expect(find.text('123456'), findsOneWidget);
    expect(
      find.textContaining('synthetic-private-refresh-error'),
      findsNothing,
    );
    await tap(tester, 'blue-confirm');
    await tester.pumpAndSettle();
    expect(backend.calls('/start'), hasLength(1));
    expect(backend.calls('/confirm'), hasLength(1));
  });

  testWidgets('M1 inactive notification shade preserves input and progress', (
    tester,
  ) async {
    await open(tester);
    await send(tester);
    await tester.enterText(find.byKey(const Key('blue-code')), '123456');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.text('123456'), findsOneWidget);
    expect(find.byKey(const Key('blue-confirm')), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('123456'), findsOneWidget);
    expect(backend.calls('/start'), hasLength(1));
  });

  testWidgets(
    'in-flight send blocks edits and stale account response cannot enable confirmation',
    (tester) async {
      backend.startGate = Completer<http.Response>();
      await open(tester);
      await tester.enterText(
        find.byKey(const Key('blue-phone')),
        '+821012345678',
      );
      await tap(tester, 'blue-send');
      await tester.pump();
      expect(
        tester
            .widget<TextFormField>(find.byKey(const Key('blue-phone')))
            .enabled,
        false,
      );
      await client.auth.recoverSession(jsonEncode(_session('member-b')));
      await tester.pump();
      backend.startGate!.complete(
        backend.json({
          'challenge_id': 'old-account-challenge',
          'expires_at': DateTime.now()
              .add(const Duration(minutes: 5))
              .toUtc()
              .toIso8601String(),
          'resend_at': DateTime.now().toUtc().toIso8601String(),
        }),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('blue-confirm')), findsNothing);
      expect(find.text('+821012345678'), findsNothing);
      expect(backend.calls('/confirm'), isEmpty);
    },
  );
}
