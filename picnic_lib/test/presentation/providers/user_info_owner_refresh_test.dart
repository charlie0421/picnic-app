import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:picnic_lib/l10n/app_localizations.dart';
import 'package:picnic_lib/presentation/common/navigator_key.dart';
import 'package:picnic_lib/presentation/pages/signup/login_page_helper.dart';
import 'package:picnic_lib/presentation/providers/user_info_provider.dart';
import 'package:picnic_lib/presentation/utils/withdrawn_user_guard.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:yet_another_json_isolate/yet_another_json_isolate.dart';

import '../../helpers/mock_data.dart';
import '../../helpers/test_environment.dart';

class _InlineJson extends YAJsonIsolate {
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
Map<String, dynamic> _session(String id) => {
  'access_token':
      '${_encode({'alg': 'HS256'})}.${_encode({'sub': id, 'exp': DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000})}.synthetic',
  'token_type': 'bearer',
  'expires_in': 3600,
  'refresh_token': 'synthetic',
  'user': {
    'id': id,
    'aud': 'authenticated',
    'role': 'authenticated',
    'app_metadata': <String, dynamic>{},
    'user_metadata': <String, dynamic>{},
    'created_at': '2026-11-01T00:00:00Z',
  },
};

Map<String, dynamic> _profile(String id, {bool withdrawn = false}) => {
  ...MockData.userProfile(id: id, avatarUrl: null).toJson(),
  'deleted_at': withdrawn ? '2026-11-01T00:00:00Z' : null,
  'user_agreement': {
    'terms': '2026-01-01T00:00:00Z',
    'privacy': '2026-01-01T00:00:00Z',
  },
};

void main() {
  late SupabaseClient client;
  late ProviderContainer container;
  Completer<http.Response>? held;
  Completer<void>? entered;
  var tokenOwner = 'owner-a';
  http.Response json(Object? value) => http.Response(
    jsonEncode(value),
    200,
    headers: {'content-type': 'application/json'},
  );

  setUp(() async {
    initTestColors();
    held = null;
    entered = null;
    tokenOwner = 'owner-a';
    client = SupabaseClient(
      'https://example.invalid',
      'synthetic',
      isolate: _InlineJson(),
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((request) async {
        if (request.url.path.endsWith('/token')) {
          return json(_session(tokenOwner));
        }
        final gate = held;
        held = null;
        entered?.complete();
        entered = null;
        final id =
            request.url.queryParameters['id']?.replaceFirst('eq.', '') ??
            tokenOwner;
        final response = gate == null ? json(_profile(id)) : await gate.future;
        return http.Response(
          response.body,
          response.statusCode,
          headers: response.headers,
          request: request,
        );
      }),
    );
    testSupabaseClient = client;
    await client.auth.recoverSession(jsonEncode(_session('owner-a')));
    container = ProviderContainer(retry: (_, _) => null);
  });
  tearDown(() async {
    container.dispose();
    testSupabaseClient = null;
    await client.dispose();
  });

  for (final loseSession in [false, true]) {
    test(
      'F2 actual UserInfo auth error with ${loseSession ? 'lost' : 'valid'} session preserves ownership contract',
      () async {
        await container.read(userInfoProvider.future);
        final gate = held = Completer<http.Response>();
        final started = entered = Completer<void>();
        final reading = container
            .read(userInfoProvider.notifier)
            .getUserProfiles();
        await started.future;
        if (loseSession) await client.auth.signOut();
        // ignore: invalid_use_of_internal_member
        client.auth.notifyException(
          const AuthException('synthetic-private-refresh-error'),
        );
        gate.complete(json(_profile('owner-a', withdrawn: true)));
        final result = await reading;
        await Future<void>.delayed(Duration.zero);
        if (loseSession) {
          expect(result, isNull);
          // AsyncLoading may retain the previous owned value until the new
          // signed-out build settles; the old direct call must not publish it.
          expect(await container.read(userInfoProvider.future), isNull);
          expect(container.read(userInfoProvider).value, isNull);
        } else {
          expect(result?.id, 'owner-a');
          expect(result?.deletedAt, isNotNull);
          expect(container.read(userInfoProvider).value?.deletedAt, isNotNull);
        }
      },
    );
  }

  test(
    'H1 same-owner refresh returns the existing member to actual login decision',
    () async {
      await container.read(userInfoProvider.future);
      final gate = held = Completer<http.Response>();
      final started = entered = Completer<void>();
      final result = container
          .read(userInfoProvider.notifier)
          .getUserProfiles();
      await started.future;
      await client.auth.refreshSession();
      gate.complete(json(_profile('owner-a')));
      final profile = await result;
      expect(profile?.id, 'owner-a');
      expect(
        LoginPageHelper.determinePostLoginAction(
          profileExists: profile != null,
          isDeleted: profile?.deletedAt != null,
          hasAgreement: profile?.userAgreement != null,
        ),
        PostLoginAction.navigateToMyPage,
      );
    },
  );

  testWidgets(
    'H1 real withdrawn guard blocks refreshed withdrawn profile after token refresh',
    (tester) async {
      await container.read(userInfoProvider.future);
      bool? blocked;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: ScreenUtilInit(
            designSize: const Size(375, 812),
            child: MaterialApp(
              navigatorKey: navigatorKey,
              locale: const Locale('en'),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: Consumer(
                  builder: (context, ref, _) => TextButton(
                    onPressed: () async {
                      blocked = await showWithdrawalBlockedDialog(
                        context: context,
                        ref: ref,
                        logoutUser: false,
                      );
                    },
                    child: const Text('guard'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final gate = held = Completer<http.Response>();
      await tester.tap(find.text('guard'));
      await tester.pump();
      await client.auth.refreshSession();
      gate.complete(json(_profile('owner-a', withdrawn: true)));
      await tester.pumpAndSettle();
      expect(blocked, true);
      expect(container.read(userInfoProvider).value?.deletedAt, isNotNull);
    },
  );

  test(
    'H1 superseded initial build cannot publish null over next owner',
    () async {
      final gate = held = Completer<http.Response>();
      final started = entered = Completer<void>();
      final states = <String?>[];
      container.listen(userInfoProvider, (_, next) {
        if (next.hasValue) states.add(next.value?.id);
      });
      await started.future;
      tokenOwner = 'owner-b';
      await client.auth.recoverSession(jsonEncode(_session('owner-b')));
      final next = await container
          .read(userInfoProvider.notifier)
          .getUserProfiles();
      expect(next?.id, 'owner-b');
      gate.complete(json(_profile('owner-a')));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(container.read(userInfoProvider).value?.id, 'owner-b');
      final publishedB = states.indexOf('owner-b');
      expect(publishedB, greaterThanOrEqualTo(0));
      expect(states.skip(publishedB), everyElement('owner-b'));
    },
  );

  test('H1 direct old-owner read is rejected after A B A', () async {
    await container.read(userInfoProvider.future);
    final gate = held = Completer<http.Response>();
    final started = entered = Completer<void>();
    final result = container.read(userInfoProvider.notifier).getUserProfiles();
    await started.future;
    await client.auth.recoverSession(jsonEncode(_session('owner-b')));
    await client.auth.recoverSession(jsonEncode(_session('owner-a')));
    gate.complete(json(_profile('owner-a', withdrawn: true)));
    expect(await result, isNull);
    expect(container.read(userInfoProvider).value?.deletedAt, isNull);
  });

  test(
    'H1 same-owner provider rebuild preserves direct caller result without overwriting new state',
    () async {
      await container.read(userInfoProvider.future);
      final gate = held = Completer<http.Response>();
      final started = entered = Completer<void>();
      final direct = container
          .read(userInfoProvider.notifier)
          .getUserProfiles();
      await started.future;
      container.invalidate(userInfoProvider);
      await container.read(userInfoProvider.future);
      final current = container.read(userInfoProvider).value;
      gate.complete(
        json({..._profile('owner-a'), 'nickname': 'earlier-owned-read'}),
      );
      expect((await direct)?.nickname, 'earlier-owned-read');
      expect(container.read(userInfoProvider).value, current);
    },
  );
}
