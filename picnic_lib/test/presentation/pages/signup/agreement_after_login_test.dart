// PICNIC-3353: 약관 기록이 없는 사용자가 로그인하면 동의 화면이 보이고 저장되는가.
//
// 화면 전환 코드(LoginPage, AuthService, GoogleLogin, NavigationInfo, SignUpScreen)는
// 모두 실제 코드다. 대역은 세 가지뿐이다: 구글 로그인 플러그인, Supabase 의 HTTP
// 응답, 플랫폼 채널(보안 저장소·연결 상태). 운영에는 접속하지 않는다.
// ignore_for_file: depend_on_referenced_packages
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:picnic_lib/core/config/environment.dart';
import 'package:picnic_lib/core/errors/anti_abuse_exception.dart';
import 'package:picnic_lib/core/services/auth/auth_owner.dart';
import 'package:picnic_lib/core/services/auth/auth_service.dart';
import 'package:picnic_lib/core/utils/date.dart';
import 'package:picnic_lib/core/utils/route_manager.dart';
import 'package:picnic_lib/data/models/common/social_login_result.dart';
import 'package:picnic_lib/navigation_stack.dart';
import 'package:picnic_lib/l10n/app_localizations.dart';
import 'package:picnic_lib/presentation/common/navigator_key.dart';
import 'package:picnic_lib/presentation/dialogs/require_login_dialog.dart';
import 'package:picnic_lib/presentation/dialogs/simple_dialog.dart';
import 'package:picnic_lib/presentation/pages/signup/agreement_privacy_page.dart';
import 'package:picnic_lib/presentation/pages/signup/agreement_terms_page.dart';
import 'package:picnic_lib/presentation/pages/signup/login_page.dart';
import 'package:picnic_lib/presentation/pages/signup/sign_up_host.dart';
import 'package:picnic_lib/presentation/providers/navigation_provider.dart';
import 'package:picnic_lib/presentation/providers/required_agreement_gate_provider.dart';
import 'package:picnic_lib/presentation/providers/user_info_provider.dart';
import 'package:picnic_lib/presentation/screens/signup/signup_screen.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show OAuthProvider, SignOutScope;

import '../../../helpers/host_app_asset_bundle.dart';
import '../../../helpers/ignore_image_errors.dart';
import '../../../helpers/load_test_fonts.dart';
import '../../../helpers/mock_providers.dart';
import '../../../helpers/mock_supabase.dart';
import '../../../helpers/test_app.dart';
import '../../../helpers/test_environment.dart';

const _userId = '00000000-0000-4000-8000-000000000001';
const _other = '00000000-0000-4000-8000-00000000000b';

class _FakeGoogle extends GoogleSignInPlatform {
  int calls = 0;

  /// 값이 있으면 로그인이 이 시점까지 끝나지 않는다.
  Completer<void>? gate;

  /// 값이 있으면 로그인이 이 오류로 끝난다.
  Object? error;

  @override
  Future<void> init(InitParameters params) async {}

  @override
  Future<AuthenticationResults?>? attemptLightweightAuthentication(
    AttemptLightweightAuthenticationParameters params,
  ) => null;

  @override
  bool supportsAuthenticate() => true;

  @override
  Future<AuthenticationResults> authenticate(
    AuthenticateParameters params,
  ) async {
    calls++;
    await gate?.future;
    if (error case final e?) throw e;
    return const AuthenticationResults(
      user: GoogleSignInUserData(email: 'qa@example.com', id: 'fake'),
      authenticationTokens: AuthenticationTokenData(idToken: 'fake-id-token'),
    );
  }

  @override
  bool authorizationRequiresUserInteraction() => false;

  @override
  Future<ClientAuthorizationTokenData?> clientAuthorizationTokensForScopes(
    ClientAuthorizationTokensForScopesParameters params,
  ) async => null;

  @override
  Future<ServerAuthorizationTokenData?> serverAuthorizationTokensForScopes(
    ServerAuthorizationTokensForScopesParameters params,
  ) async => null;

  @override
  Future<void> signOut(SignOutParams params) async {}

  @override
  Future<void> disconnect(DisconnectParams params) async {}
}

/// 화면 위에 쌓인 경로를 실제 Navigator 의 알림으로 따라간다.
class _Routes extends NavigatorObserver {
  final List<String> stack = [];

  String _name(Route<dynamic>? r) =>
      r?.settings.name ?? r.runtimeType.toString().split('<').first;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      stack.add(_name(route));

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      stack.removeLast();

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      stack.remove(_name(route));

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      stack[stack.lastIndexOf(_name(oldRoute))] = _name(newRoute);
}

Map<String, dynamic> _profile({required bool agreed}) => {
  'id': _userId,
  'avatar_url': null,
  'star_candy': 0,
  'nickname': 'qa',
  'email': 'qa@example.com',
  'star_candy_bonus': 0,
  'is_admin': false,
  'is_super_admin': false,
  'birth_date': null,
  'gender': null,
  'birth_time': null,
  'deleted_at': null,
  'user_agreement': agreed
      ? {
          'id': _userId,
          'terms': '2025-01-01T00:00:00Z',
          'privacy': '2025-01-01T00:00:00Z',
        }
      : null,
};

Map<String, dynamic> _policy(String type, String language) => {
  'id': '$type-$language',
  'type': type,
  'language': language,
  'content': '$type $language body',
  'version': '',
  'created_at': '2024-05-19T00:00:00Z',
};

final _policies = [
  for (final t in ['terms', 'privacy'])
    for (final l in ['ko', 'en']) _policy(t, l),
];

enum _Entry { myPage, requireLoginDialog, communityHome }

/// 앱의 진입 호출을 그대로 하는 시험용 첫 화면과, 실제 로그인 화면을 다루는 도구.
class _App {
  _App(this.tester);

  final WidgetTester tester;
  final routes = _Routes();
  late WidgetRef ref;
  int communityReturned = 0;

  NavigationStack get signUpStack =>
      ref.read(navigationInfoProvider).signUpNavigationStack!;

  bool get agreementVisible =>
      find.byType(AgreementTermsPage).hitTestable().evaluate().isNotEmpty;

  Future<void> turn([int ms = 50]) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(Duration(milliseconds: ms));
  }

  Future<void> until(bool Function() done, String what, {int max = 160}) async {
    for (var i = 0; i < max && !done(); i++) {
      await turn();
    }
    expect(done(), isTrue, reason: what);
  }

  Future<void> settle() async {
    for (var i = 0; i < 40; i++) {
      await turn(100);
    }
  }

  Future<void> start({bool realUserInfo = false}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...defaultProviderOverrides(
            loggedIn: false,
            overrideNavigation: false,
            overrideUserInfo: !realUserInfo,
          ),
        ],
        child: ScreenUtilInit(
          designSize: kLegacyTestDesignSize,
          minTextAdapt: true,
          child: MaterialApp(
            navigatorKey: navigatorKey,
            navigatorObservers: [routes],
            locale: const Locale('ko'),
            builder: (context, child) =>
                DefaultAssetBundle(bundle: hostAppAssetBundle, child: child!),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            routes: RouteManager.getCommonRoutes(),
            home: Scaffold(
              body: Consumer(
                builder: (context, r, _) {
                  ref = r;
                  // 앱처럼 프로필을 지켜보는 화면이 있다.
                  if (realUserInfo) r.watch(userInfoProvider);
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final e in _Entry.values)
                        TextButton(
                          onPressed: () => _enter(context, e),
                          child: Text('enter ${e.name}'),
                        ),
                      TextButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            settings: const RouteSettings(name: 'detail'),
                            builder: (_) => Scaffold(
                              body: Center(
                                child: TextButton(
                                  onPressed: showRequireLoginDialog,
                                  child: const Text('detail needs login'),
                                ),
                              ),
                            ),
                          ),
                        ),
                        child: const Text('open detail'),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
    await settle();
  }

  // my_page.dart, require_login_dialog.dart, community_home_page.dart 의 호출.
  void _enter(BuildContext context, _Entry entry) {
    switch (entry) {
      case _Entry.myPage:
        Navigator.of(context).pushNamed(SignUpScreen.routeName);
      case _Entry.requireLoginDialog:
        showRequireLoginDialog();
      case _Entry.communityHome:
        Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const LoginPage()),
        ).then((_) => communityReturned++);
    }
  }

  AppLocalizations get l => AppLocalizations.of(navigatorKey.currentContext!);

  Future<void> acceptLoginDialog() async {
    await until(
      () => find.text(l.dialog_content_login_required).evaluate().isNotEmpty,
      'login required dialog',
    );
    await settle();
    await tester.tap(find.text(l.dialog_button_ok).last);
  }

  Future<void> openLogin(_Entry entry) async {
    await tester.tap(find.text('enter ${entry.name}'));
    if (entry == _Entry.requireLoginDialog) await acceptLoginDialog();
    await until(
      () => find.byType(LoginPage).evaluate().isNotEmpty,
      'login page',
    );
    await settle();
  }

  bool profileRequested() => capturedMockRequests.any(
    (u) => u.path.endsWith('/rest/v1/user_profiles'),
  );

  bool retryShown() => find.text(l.label_retry).evaluate().isNotEmpty;

  Future<void> tapRetry() async {
    await tester.tap(find.text(l.label_retry));
    for (var i = 0; i < 10; i++) {
      await turn(40);
    }
  }

  /// 다음 로그인이 [userId] 의 것이고 서버의 프로필·동의가 그 계정의 것이 된다.
  void becomes(String userId, Map<String, dynamic> profile) {
    nextSignInUserId = userId;
    rawTableBodies['user_profiles'] = jsonEncode([
      {...profile, 'id': userId},
    ]);
    rawTableBodies['user_agreement'] = jsonEncode([
      {
        'id': userId,
        'terms': '2026-12-01T00:00:00Z',
        'privacy': '2026-12-01T00:00:00Z',
      },
    ]);
  }

  Future<void> tapGoogle() => tapLogin('Login with Google');

  Future<void> tapLogin(String label) async {
    await tester.tap(find.byType(ElevatedButton).first);
    await until(() => find.text(label).evaluate().isNotEmpty, 'login sheet');
    await settle();
    await tester.tap(find.text(label));
  }

  Future<void> openAgreement(_Entry entry) async {
    await openLogin(entry);
    await tapGoogle();
    await until(() => agreementVisible, 'agreement page');
    await settle();
  }

  Future<void> openPrivacy() async {
    await tester.tap(find.text(l.label_button_agreement).hitTestable());
    await until(
      () =>
          find.byType(AgreementPrivacyPage).hitTestable().evaluate().isNotEmpty,
      'privacy page',
    );
    await settle();
  }

  Future<void> agreeToTheEnd() async {
    await openPrivacy();
    await tester.tap(find.text(l.label_button_agreement).hitTestable());
    await until(
      () => find.text(l.message_agreement_success).evaluate().isNotEmpty,
      'success dialog',
    );
    await settle();
    await tester.tap(find.text(l.dialog_button_ok).last);
    await settle();
  }

  Future<void> push(String name) => navigatorKey.currentState!.push(
    MaterialPageRoute<void>(
      settings: RouteSettings(name: name),
      builder: (_) => Scaffold(body: Text(name)),
    ),
  );

  Future<void> close() async {
    await tester.pumpWidget(const SizedBox());
    await settle();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadTestFonts);

  late _FakeGoogle google;
  final errors = <String>[];
  final statusCodes = <String, int>{};
  final secureStore = <String, String>{};

  /// 값이 있으면 저장된 세션의 읽기·쓰기가 이 시점까지 끝나지 않는다.
  Completer<void>? storageReadGate;
  Completer<void>? storageWriteGate;

  void channel(String name, FutureOr<Object?> Function(MethodCall) reply) {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      MethodChannel(name),
      (c) async => reply(c),
    );
    addTearDown(
      () => messenger.setMockMethodCallHandler(MethodChannel(name), null),
    );
  }

  setUp(() {
    initTestColors();
    Environment.initTestConfig({
      'supabase': {
        'url': 'https://test.supabase.co',
        'anon_key': 'test-anon-key',
        'storage': {'url': 'https://t.supabase.co', 'anon_key': 'k'},
      },
      'storage': {'cdn_url': 'https://test-cdn.example.com'},
      'logging': {
        'level': 'off',
        'image_load_warning_threshold_seconds': 10,
        'image_load_error_threshold_seconds': 20,
      },
      'app': {
        'web_domain': 'test.example.com',
        'download_link': 'https://test.example.com',
        'app_link_prefix': 'https://test.example.com',
        'inapp_appname_prefix': 'test',
      },
      'auth': {
        'google': {'server_client_id': 'test-server-client-id'},
      },
    });
    SharedPreferences.setMockInitialValues({});
    google = _FakeGoogle();
    GoogleSignInPlatform.instance = google;
    secureStore.clear();
    storageReadGate = null;
    storageWriteGate = null;
    AuthService.testLoginProviders = null;
    channel('plugins.it_nomads.com/flutter_secure_storage', (c) async {
      final a = (c.arguments as Map?)?.cast<String, dynamic>() ?? {};
      final key = a['key'];
      if (c.method == 'write') {
        if (key == 'session') await storageWriteGate?.future;
        secureStore[key as String] = a['value'] as String;
      }
      if (c.method == 'delete') secureStore.remove(key);
      if (c.method == 'read') {
        if (key == 'session') await storageReadGate?.future;
        return secureStore[key];
      }
      if (c.method == 'containsKey') return secureStore.containsKey(key);
      return null;
    });
    channel('dev.fluttercommunity.plus/connectivity', (c) => ['wifi']);
    channel(
      'dev.fluttercommunity.plus/package_info',
      (c) => {
        'appName': 'picnic',
        'packageName': 'test',
        'version': '1.0.0',
        'buildNumber': '1',
      },
    );
  });

  tearDown(tearDownMockSupabase);

  void appTest(
    String name,
    Future<void> Function(_App app) body, {
    bool agreed = false,
    bool realUserInfo = false,
  }) {
    testWidgets(name, (tester) async {
      tester.view.physicalSize = const Size(393 * 3, 892 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      errors.clear();
      statusCodes.clear();
      final previous = FlutterError.onError;
      FlutterError.onError = (d) {
        if (d.library == 'image resource service' ||
            isExpectedImageOrAssetError(d.exception)) {
          return;
        }
        errors.add(d.exceptionAsString());
      };
      setupMockSupabase(
        {
          'user_profiles': [_profile(agreed: agreed)],
          'user_agreement': [
            {
              'id': _userId,
              'terms': '2026-12-01T00:00:00Z',
              'privacy': '2026-12-01T00:00:00Z',
            },
          ],
          'policy': _policies,
          'device_bans': <dynamic>[],
        },
        userId: _userId,
        tableStatusCodes: statusCodes,
      );
      final app = _App(tester);
      try {
        await app.start(realUserInfo: realUserInfo);
        await body(app);
        await app.close();
      } finally {
        FlutterError.onError = previous;
      }
      expect(errors, isEmpty);
    });
  }

  for (final entry in _Entry.values) {
    appTest('${entry.name}: the agreement page is visible after the login', (
      app,
    ) async {
      await app.openLogin(entry);
      await app.tapGoogle();
      await app.until(() => supabase.auth.currentUser != null, 'logged in');
      await app.settle();

      expect(app.agreementVisible, isTrue);
      expect(app.routes.stack, ['/', SignUpScreen.routeName]);
    });

    appTest('${entry.name}: agreeing stores the row and returns to the start', (
      app,
    ) async {
      await app.openLogin(entry);
      await app.tapGoogle();
      await app.until(() => app.agreementVisible, 'agreement page');
      await app.settle();

      await app.tester.tap(
        find.text(app.l.label_button_agreement).hitTestable(),
      );
      await app.until(
        () => find
            .byType(AgreementPrivacyPage)
            .hitTestable()
            .evaluate()
            .isNotEmpty,
        'privacy page',
      );
      await app.settle();
      expect(
        _agreementWrites(),
        isEmpty,
        reason: 'nothing is stored before the consent',
      );

      await app.tester.tap(
        find.text(app.l.label_button_agreement).hitTestable(),
      );
      await app.until(
        () => find.text(app.l.message_agreement_success).evaluate().isNotEmpty,
        'success dialog',
      );
      expect(_agreementWrites(), [
        {'id': _userId, 'p_terms_accepted': true, 'p_privacy_accepted': true},
      ]);

      await app.settle();
      await app.tester.tap(find.text(app.l.dialog_button_ok).last);
      await app.settle();
      expect(app.routes.stack, ['/']);
      expect(app.signUpStack.length, 1);
      expect(app.signUpStack.peek(), isA<LoginPage>());
    });
  }

  appTest('communityHome: the caller is told that the login page is gone', (
    app,
  ) async {
    await app.openLogin(_Entry.communityHome);
    await app.tapGoogle();
    await app.until(() => app.agreementVisible, 'agreement page');
    await app.settle();

    expect(app.communityReturned, 1);
  });

  appTest(
    'leaving the sign-up screen while the login is pending still shows the agreement page',
    (app) async {
      google.gate = Completer<void>();
      await app.openLogin(_Entry.myPage);
      await app.tapGoogle();
      await app.until(() => google.calls == 1, 'google login is pending');
      navigatorKey.currentState!.pop();
      await app.settle();
      expect(app.routes.stack, ['/']);

      google.gate!.complete();
      await app.until(() => supabase.auth.currentUser != null, 'logged in');
      await app.settle();

      expect(app.agreementVisible, isTrue);
      expect(app.routes.stack, ['/', SignUpScreen.routeName]);
    },
  );

  appTest(
    'a login that ends while the sign-up screen is closing still shows the agreement page',
    (app) async {
      google.gate = Completer<void>();
      await app.openLogin(_Entry.myPage);
      await app.tapGoogle();
      await app.until(() => google.calls == 1, 'google login is pending');
      tableResponseDelays['user_profiles'] = const Duration(milliseconds: 20);
      google.gate!.complete();
      navigatorKey.currentState!.pop();
      // 시계를 거의 흘리지 않고 로그인과 프로필 조회를 마친다(닫힘은 300ms).
      for (var i = 0; i < 280 && app.routes.stack.length < 2; i++) {
        await app.turn(1);
      }
      expect(
        find.byType(SignUpScreen, skipOffstage: false),
        findsNWidgets(2),
        reason:
            'the agreement page opened while the old screen was still closing',
      );
      await app.settle();

      expect(app.agreementVisible, isTrue);
      expect(app.routes.stack, ['/', SignUpScreen.routeName]);
    },
  );

  appTest('a second login does not pile up agreement pages', (app) async {
    await app.openLogin(_Entry.myPage);
    await app.tapGoogle();
    await app.until(() => app.agreementVisible, 'agreement page');
    await app.settle();
    // 시스템 뒤로 가기로 동의하지 않고 나갔다가 다시 로그인한다.
    navigatorKey.currentState!.pop();
    await app.settle();
    await app.openLogin(_Entry.communityHome);
    await app.tapGoogle();
    await app.until(() => app.agreementVisible, 'agreement page again');
    await app.settle();

    expect(app.signUpStack.length, 2);
    expect(app.signUpStack.peek(), isA<AgreementTermsPage>());
  });

  appTest('detail page: the page under the sign-up screen is kept', (
    app,
  ) async {
    await app.tester.tap(find.text('open detail'));
    await app.until(
      () => find.text('detail needs login').evaluate().isNotEmpty,
      'detail',
    );
    await app.settle();
    await app.tester.tap(find.text('detail needs login'));
    await app.acceptLoginDialog();
    await app.until(
      () => find.byType(LoginPage).evaluate().isNotEmpty,
      'login page',
    );
    await app.settle();
    await app.tapGoogle();
    await app.until(() => supabase.auth.currentUser != null, 'logged in');
    await app.settle();

    expect(app.agreementVisible, isTrue);
    expect(app.routes.stack, ['/', 'detail', SignUpScreen.routeName]);
  });

  appTest(
    'an agreed user who left while the login was pending keeps the page they are on',
    agreed: true,
    (app) async {
      google.gate = Completer<void>();
      await app.openLogin(_Entry.myPage);
      await app.tapGoogle();
      await app.until(() => google.calls == 1, 'google login is pending');
      navigatorKey.currentState!.pop();
      await app.settle();
      await app.tester.tap(find.text('open detail'));
      await app.settle();
      google.gate!.complete();
      await app.until(() => supabase.auth.currentUser != null, 'logged in');
      await app.settle();

      expect(app.agreementVisible, isFalse);
      expect(app.routes.stack, ['/', 'detail']);
    },
  );

  for (final entry in _Entry.values) {
    appTest(
      '${entry.name}: an agreed user never sees the agreement page',
      agreed: true,
      (app) async {
        await app.openLogin(entry);
        await app.tapGoogle();
        await app.until(() => supabase.auth.currentUser != null, 'logged in');
        await app.settle();

        expect(app.agreementVisible, isFalse);
        expect(app.routes.stack, ['/']);
        expect(_agreementWrites(), isEmpty);
      },
    );
  }

  // ---- 리뷰 AF-01..AF-09 ----

  appTest(
    'AF-02: a failed profile read does not show the agreement page to an agreed user',
    agreed: true,
    (app) async {
      setupMockSupabase(
        {},
        userId: _userId,
        tableStatusCodes: {'user_profiles': 500},
      );
      await app.openLogin(_Entry.myPage);
      await app.tapGoogle();
      await app.until(() => supabase.auth.currentUser != null, 'logged in');
      await app.settle();

      expect(app.agreementVisible, isFalse);
    },
  );

  appTest(
    'AF-03: the agreement page is visible above a page opened while the login was pending',
    (app) async {
      tableResponseDelays['user_profiles'] = const Duration(seconds: 2);
      await app.openLogin(_Entry.myPage);
      await app.tapGoogle();
      await app.until(() => supabase.auth.currentUser != null, 'logged in');
      unawaited(
        navigatorKey.currentState!.push(
          MaterialPageRoute<void>(
            settings: const RouteSettings(name: 'deep link'),
            builder: (_) => const Scaffold(body: Text('deep link page')),
          ),
        ),
      );
      await app.settle();

      expect(app.agreementVisible, isTrue);
    },
  );

  appTest(
    'AF-08: a failed last_provider write does not hide the agreement page',
    (app) async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
        (c) async {
          final key = (c.arguments as Map?)?['key'];
          if (c.method == 'write' && key == 'last_provider') {
            throw PlatformException(code: 'keystore', message: 'BAD_DECRYPT');
          }
          return c.method == 'containsKey' ? false : null;
        },
      );
      await app.openLogin(_Entry.myPage);
      await app.tapGoogle();
      await app.until(() => supabase.auth.currentUser != null, 'logged in');
      await app.settle();

      expect(app.agreementVisible, isTrue);
    },
  );

  appTest(
    'AF-09: a withdrawn user who goes back during the profile read is still told',
    (app) async {
      setupMockSupabase({
        'user_profiles': [
          {..._profile(agreed: true), 'deleted_at': '2026-01-01T00:00:00Z'},
        ],
      }, userId: _userId);
      tableResponseDelays['user_profiles'] = const Duration(seconds: 2);
      await app.openLogin(_Entry.myPage);
      await app.tapGoogle();
      await app.until(() => supabase.auth.currentUser != null, 'logged in');
      navigatorKey.currentState!.pop();
      await app.settle();

      expect(find.text(app.l.error_message_withdrawal), findsOneWidget);
    },
  );

  appTest(
    'AF-01: the agreement of one account is not written for another account',
    (app) async {
      await app.openLogin(_Entry.myPage);
      await app.tapGoogle();
      await app.until(() => app.agreementVisible, 'agreement page');
      await app.settle();
      // 동의 화면이 열려 있는 동안 다른 계정으로 바뀐다.
      final other = fakeSessionFor(_other);
      await app.tester.runAsync(() => supabase.auth.recoverSession(other));
      expect(supabase.auth.currentUser!.id, isNot(_userId));

      for (var i = 0; i < 2; i++) {
        final agree = find.text(app.l.label_button_agreement).hitTestable();
        if (agree.evaluate().isEmpty) break;
        await app.tester.tap(agree);
        await app.settle();
      }
      expect(_agreementWrites(), isEmpty);
    },
  );

  appTest('AF-01: a login that another account overtook opens nothing', (
    app,
  ) async {
    tableResponseDelays['user_profiles'] = const Duration(seconds: 2);
    await app.openLogin(_Entry.myPage);
    await app.tapGoogle();
    await app.until(app.profileRequested, 'profile request');
    await app.tester.runAsync(
      () => supabase.auth.recoverSession(fakeSessionFor(_other)),
    );
    await app.settle();

    expect(app.agreementVisible, isFalse);
    expect(app.signUpStack.peek(), isA<LoginPage>());
  });

  appTest(
    'AF-01: A to B to A is not the account that opened the agreement page',
    (app) async {
      await app.openAgreement(_Entry.myPage);
      await app.tester.runAsync(
        () => supabase.auth.recoverSession(fakeSessionFor(_other)),
      );
      await app.settle();
      await app.tester.runAsync(
        () => supabase.auth.recoverSession(fakeSessionFor(_userId)),
      );
      await app.settle();

      expect(_agreementWrites(), isEmpty);
      expect(app.routes.stack, ['/']);
    },
  );

  appTest(
    'AF-01: a logout before the last step writes nothing and closes the page',
    (app) async {
      await app.openAgreement(_Entry.myPage);
      await app.openPrivacy();
      await app.tester.runAsync(
        () => supabase.auth.signOut(scope: SignOutScope.local),
      );
      await app.settle();

      expect(_agreementWrites(), isEmpty);
      expect(app.routes.stack, ['/']);
      expect(app.signUpStack.peek(), isA<LoginPage>());
    },
  );

  appTest('a user without a profile row is sent to the agreement page', (
    app,
  ) async {
    setupMockSupabase({
      'user_profiles': <dynamic>[],
      'policy': _policies,
    }, userId: _userId);
    await app.openAgreement(_Entry.myPage);

    expect(app.routes.stack, ['/', SignUpScreen.routeName]);
  });

  appTest(
    'a withdrawn user is told and logged out, and never sees the agreement page',
    (app) async {
      setupMockSupabase({
        'user_profiles': [
          {..._profile(agreed: false), 'deleted_at': '2026-01-01T00:00:00Z'},
        ],
      }, userId: _userId);
      await app.openLogin(_Entry.myPage);
      await app.tapGoogle();
      await app.until(
        () => find.text(app.l.error_message_withdrawal).evaluate().isNotEmpty,
        'withdrawal dialog',
      );
      await app.settle();
      expect(app.agreementVisible, isFalse);

      await app.tester.tap(find.text(app.l.dialog_button_ok).last);
      await app.settle();
      expect(supabase.auth.currentUser, isNull);
    },
  );

  appTest('a cancelled login changes nothing', (app) async {
    google.error = PlatformException(code: 'canceled');
    await app.openLogin(_Entry.myPage);
    await app.tapGoogle();
    await app.until(() => google.calls == 1, 'google login was tried');
    await app.settle();

    expect(supabase.auth.currentUser, isNull);
    expect(app.agreementVisible, isFalse);
    expect(app.signUpStack.peek(), isA<LoginPage>());
  });

  for (final entry in [_Entry.myPage, _Entry.communityHome]) {
    appTest(
      'AF-03: ${entry.name}: only the page that covered the login is left under the agreement page',
      (app) async {
        tableResponseDelays['user_profiles'] = const Duration(seconds: 2);
        await app.openLogin(entry);
        await app.tapGoogle();
        await app.until(() => supabase.auth.currentUser != null, 'logged in');
        unawaited(app.push('deep link'));
        await app.until(() => app.agreementVisible, 'agreement page');
        await app.settle();
        expect(app.routes.stack, ['/', 'deep link', SignUpScreen.routeName]);
        expect(app.communityReturned, entry == _Entry.communityHome ? 1 : 0);

        await app.agreeToTheEnd();
        expect(app.routes.stack, ['/', 'deep link']);
        expect(_agreementWrites(), hasLength(1));
      },
    );
  }

  appTest('AF-03: the agreement page is visible above a dialog', (app) async {
    tableResponseDelays['user_profiles'] = const Duration(seconds: 2);
    await app.openLogin(_Entry.myPage);
    await app.tapGoogle();
    await app.until(() => supabase.auth.currentUser != null, 'logged in');
    showSimpleDialog(content: 'something else');
    await app.settle();

    expect(app.agreementVisible, isTrue);
  });

  appTest(
    'an agreed user keeps the page that covered the login',
    agreed: true,
    (app) async {
      tableResponseDelays['user_profiles'] = const Duration(seconds: 2);
      await app.openLogin(_Entry.myPage);
      await app.tapGoogle();
      await app.until(() => supabase.auth.currentUser != null, 'logged in');
      unawaited(app.push('deep link'));
      await app.settle();

      expect(app.routes.stack, ['/', 'deep link']);
    },
  );

  appTest(
    'AF-06: leaving during the write stores the row once and shows nothing',
    (app) async {
      await app.openAgreement(_Entry.myPage);
      await app.openPrivacy();
      tableResponseDelays[submitAgreementRpcKey] = const Duration(seconds: 1);
      await app.tester.tap(
        find.text(app.l.label_button_agreement).hitTestable(),
      );
      await app.turn();
      navigatorKey.currentState!.pop();
      await app.settle();

      expect(_agreementWrites(), hasLength(1));
      expect(find.text(app.l.message_agreement_success), findsNothing);
      expect(app.routes.stack, ['/']);
    },
  );

  appTest(
    'AF-06: the result dialog above a deep link closes only itself and the agreement page',
    (app) async {
      await app.openAgreement(_Entry.myPage);
      await app.openPrivacy();
      tableResponseDelays[submitAgreementRpcKey] = const Duration(seconds: 1);
      await app.tester.tap(
        find.text(app.l.label_button_agreement).hitTestable(),
      );
      await app.turn();
      unawaited(app.push('deep link'));
      await app.until(
        () => find.text(app.l.message_agreement_success).evaluate().isNotEmpty,
        'success dialog',
      );
      await app.settle();
      await app.tester.tap(find.text(app.l.dialog_button_ok).last);
      await app.settle();

      expect(app.routes.stack, ['/', 'deep link']);
    },
  );

  appTest('AF-07: agreeing twice quickly writes once and shows one result', (
    app,
  ) async {
    await app.openAgreement(_Entry.myPage);
    await app.openPrivacy();
    tableResponseDelays[submitAgreementRpcKey] = const Duration(seconds: 1);
    final agree = find.text(app.l.label_button_agreement);
    final where = app.tester.getCenter(agree.hitTestable());
    await app.tester.tapAt(where);
    await app.tester.tapAt(where);
    await app.turn();
    // 로딩 표시의 바깥을 눌러도 닫히지 않는다.
    await app.tester.tapAt(const Offset(5, 5));
    await app.turn();
    await app.tester.tapAt(where);
    await app.settle();

    expect(_agreementWrites(), hasLength(1));
    expect(find.text(app.l.message_agreement_success), findsOneWidget);
    expect(app.routes.stack, ['/', SignUpScreen.routeName, 'RawDialogRoute']);
  });

  appTest('a failed write says so, keeps the page, and can be tried again', (
    app,
  ) async {
    await app.openAgreement(_Entry.myPage);
    await app.openPrivacy();
    statusCodes[submitAgreementRpcKey] = 500;
    await app.tester.tap(find.text(app.l.label_button_agreement).hitTestable());
    await app.until(
      () => find.text(app.l.message_agreement_fail).evaluate().isNotEmpty,
      'failure dialog',
    );
    await app.settle();
    expect(find.text(app.l.message_agreement_success), findsNothing);
    await app.tester.tap(find.text(app.l.dialog_button_ok).last);
    await app.settle();
    expect(app.routes.stack, ['/', SignUpScreen.routeName]);

    statusCodes.clear();
    await app.tester.tap(find.text(app.l.label_button_agreement).hitTestable());
    await app.until(
      () => find.text(app.l.message_agreement_success).evaluate().isNotEmpty,
      'success dialog',
    );
  });

  appTest(
    'leaving the agreement page starts the next sign-up at the login page',
    (app) async {
      await app.openAgreement(_Entry.myPage);
      navigatorKey.currentState!.pop();
      await app.settle();

      expect(app.signUpStack.length, 1);
      expect(app.signUpStack.peek(), isA<LoginPage>());
    },
  );

  // ---- 재확인 AF/AG ----

  appTest(
    'AF-01: a login is not continued by a new session of the same account',
    (app) async {
      storageWriteGate = Completer<void>();
      await app.openLogin(_Entry.myPage);
      await app.tapGoogle();
      await app.until(() => supabase.auth.currentUser != null, 'logged in');
      await app.settle();
      await app.tester.runAsync(
        () => supabase.auth.signOut(scope: SignOutScope.local),
      );
      await app.settle();
      await app.tester.runAsync(
        () => supabase.auth.signInWithPassword(
          email: 'a@test.com',
          password: 'x',
        ),
      );
      await app.settle();
      storageWriteGate!.complete();
      storageWriteGate = null;
      await app.settle();

      expect(app.agreementVisible, isFalse);
    },
  );

  for (final (name, raw) in [
    ('malformed', '{not json'),
    ('empty', ''),
    ('not a list', '{}'),
    ('null', 'null'),
    ('another account', '[{"id":"$_other","user_agreement":null}]'),
    ('two rows', '[{"id":"$_userId"},{"id":"$_userId"}]'),
  ]) {
    appTest(
      'AF-02: a profile body that is $name is a failure, not an absent profile',
      (app) async {
        rawTableBodies['user_profiles'] = raw;
        await app.openLogin(_Entry.myPage);
        await app.tapGoogle();
        await app.until(app.retryShown, 'retry dialog');
        await app.settle();

        expect(app.agreementVisible, isFalse);
      },
    );
  }

  appTest('AF-05: an existing consent is shown with its first server time', (
    app,
  ) async {
    await app.openAgreement(_Entry.myPage);
    await app.openPrivacy();
    // 다른 기기에서 먼저 동의했다. 서버는 그 시각을 바꾸지 않는다.
    mockRequiredAgreements[_userId] = {
      'terms': '2025-01-01T00:00:00Z',
      'privacy': '2025-01-01T00:00:00Z',
    };
    await app.tester.tap(find.text(app.l.label_button_agreement).hitTestable());
    await app.until(
      () => find.text(app.l.message_agreement_success).evaluate().isNotEmpty,
      'success dialog',
    );
    expect(
      find.text(formatDateTimeSeconds(DateTime.utc(2025))),
      findsOneWidget,
    );
    expect(mockRequiredAgreements[_userId], {
      'terms': '2025-01-01T00:00:00Z',
      'privacy': '2025-01-01T00:00:00Z',
    });
    expect(_agreementWrites(), hasLength(1));
  });

  appTest('AF-05: the shown time is the stored time', (app) async {
    await app.openAgreement(_Entry.myPage);
    await app.openPrivacy();
    await app.tester.tap(find.text(app.l.label_button_agreement).hitTestable());
    await app.until(
      () => find.text(app.l.message_agreement_success).evaluate().isNotEmpty,
      'success dialog',
    );
    final local = DateTime.utc(2026, 12).toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    expect(
      find.text(
        '${local.year}-${two(local.month)}-${two(local.day)} ${two(local.hour)}:${two(local.minute)}:${two(local.second)}',
      ),
      findsOneWidget,
    );
  });

  appTest(
    'AG-02: disposing the scope while the consent is being written throws nothing',
    (app) async {
      await app.openAgreement(_Entry.myPage);
      await app.openPrivacy();
      tableResponseDelays[submitAgreementRpcKey] = const Duration(seconds: 1);
      await app.tester.tap(
        find.text(app.l.label_button_agreement).hitTestable(),
      );
      await app.turn();
      await app.tester.pumpWidget(const SizedBox());
      await app.settle();

      expect(_agreementWrites(), hasLength(1));
    },
  );

  appTest('AG-03: the loading indicator does not outlive the page', (
    app,
  ) async {
    await app.openAgreement(_Entry.myPage);
    await app.openPrivacy();
    tableResponseDelays[submitAgreementRpcKey] = const Duration(seconds: 20);
    tableResponseDelays[agreementStatusRpcKey] = const Duration(seconds: 20);
    await app.tester.tap(find.text(app.l.label_button_agreement).hitTestable());
    await app.turn();
    navigatorKey.currentState!.pop();
    for (var i = 0; i < 10; i++) {
      await app.turn(100);
    }

    // 요청이 끝나지 않았어도 아래 화면을 누를 수 있다.
    expect(find.text('enter myPage').hitTestable(), findsOneWidget);
    // 저장과 조회가 각각 20초 걸린다.
    for (var i = 0; i < 3; i++) {
      await app.tester.pump(const Duration(seconds: 20));
      await app.settle();
    }
  });

  appTest('AG-04: a newer login retires the agreement page of an older one', (
    app,
  ) async {
    google.gate = Completer<void>();
    await app.openLogin(_Entry.myPage);
    await app.tapGoogle();
    await app.until(() => google.calls == 1, 'first login is pending');
    final first = google.gate!;
    navigatorKey.currentState!.pop();
    await app.settle();
    google.gate = Completer<void>();
    await app.openLogin(_Entry.communityHome);
    await app.tapGoogle();
    await app.until(() => google.calls == 2, 'second login is pending');
    final second = google.gate!;

    first.complete();
    await app.until(() => app.agreementVisible, 'first agreement page');
    await app.settle();
    nextSignInUserId = _other;
    rawTableBodies['user_profiles'] = jsonEncode([
      {..._profile(agreed: false), 'id': _other},
    ]);
    rawTableBodies['user_agreement'] = jsonEncode([
      {
        'id': _other,
        'terms': '2026-12-01T00:00:00Z',
        'privacy': '2026-12-01T00:00:00Z',
      },
    ]);
    second.complete();
    await app.until(
      () => supabase.auth.currentUser?.id == _other,
      'second logged in',
    );
    await app.settle();

    expect(app.agreementVisible, isTrue);
    expect(app.routes.stack, ['/', SignUpScreen.routeName]);
    await app.agreeToTheEnd();
    expect(app.routes.stack, ['/']);
    expect(_agreementWrites().map((w) => w['id']), [_other]);
  });

  appTest('a rate-limited login shows its dialog and nothing else', (
    app,
  ) async {
    AuthService.testLoginProviders = {
      OAuthProvider.google: _FakeLogin(error: AntiAbuseException('signup')),
    };
    await app.openLogin(_Entry.myPage);
    await app.tapGoogle();
    await app.settle();

    expect(supabase.auth.currentUser, isNull);
    expect(app.agreementVisible, isFalse);
    expect(find.text(app.l.error_anti_abuse_signup_title), findsOneWidget);
    expect(app.routes.stack.last, isNot(SignUpScreen.routeName));
  });

  appTest('Kakao: the agreement page is visible after the login', (app) async {
    AuthService.testLoginProviders = {OAuthProvider.kakao: _FakeLogin()};
    await app.openLogin(_Entry.myPage);
    await app.tapLogin('Login with Kakao');
    await app.until(() => supabase.auth.currentUser != null, 'logged in');
    await app.settle();

    expect(app.agreementVisible, isTrue);
  });

  // ---- 4차 ----

  appTest(
    'a failed profile read keeps the login, and retrying it shows the agreement page',
    (app) async {
      statusCodes['user_profiles'] = 500;
      await app.openLogin(_Entry.myPage);
      await app.tapGoogle();
      await app.until(app.retryShown, 'retry dialog');
      await app.settle();
      expect(supabase.auth.currentUser?.id, _userId);
      expect(app.agreementVisible, isFalse);

      // 다시 실패하면 다시 묻는다.
      await app.tapRetry();
      await app.until(app.retryShown, 'retry dialog again');
      await app.settle();
      statusCodes.clear();
      await app.tapRetry();
      await app.until(() => app.agreementVisible, 'agreement page');
      await app.settle();
      expect(app.routes.stack, ['/', SignUpScreen.routeName]);
    },
  );

  appTest(
    'a failed profile read of an agreed user ends normally after a retry',
    agreed: true,
    (app) async {
      statusCodes['user_profiles'] = 500;
      await app.openLogin(_Entry.myPage);
      await app.tapGoogle();
      await app.until(app.retryShown, 'retry dialog');
      await app.settle();
      statusCodes.clear();
      await app.tapRetry();
      await app.settle();

      expect(app.agreementVisible, isFalse);
      expect(app.routes.stack, ['/']);
    },
  );

  appTest('giving up the retry keeps the login and shows nothing', (app) async {
    statusCodes['user_profiles'] = 500;
    await app.openLogin(_Entry.myPage);
    await app.tapGoogle();
    await app.until(app.retryShown, 'retry dialog');
    await app.settle();
    await app.tester.tap(find.text(app.l.dialog_button_cancel));
    await app.settle();

    expect(supabase.auth.currentUser?.id, _userId);
    expect(app.agreementVisible, isFalse);
    expect(app.retryShown(), isFalse);
    expect(_agreementWrites(), isEmpty);
  });

  appTest('a retry after the account changed opens nothing', (app) async {
    statusCodes['user_profiles'] = 500;
    await app.openLogin(_Entry.myPage);
    await app.tapGoogle();
    await app.until(app.retryShown, 'retry dialog');
    await app.settle();
    await app.tester.runAsync(
      () => supabase.auth.recoverSession(fakeSessionFor(_other)),
    );
    await app.settle();
    statusCodes.clear();
    expect(app.retryShown(), isFalse);
    expect(app.agreementVisible, isFalse);
  });

  appTest('no retry is offered when another account has logged in', (
    app,
  ) async {
    tableResponseDelays['user_profiles'] = const Duration(seconds: 2);
    statusCodes['user_profiles'] = 500;
    await app.openLogin(_Entry.myPage);
    await app.tapGoogle();
    await app.until(app.profileRequested, 'profile request');
    nextSignInUserId = _other;
    await app.tester.runAsync(
      () =>
          supabase.auth.signInWithPassword(email: 'b@test.com', password: 'x'),
    );
    await app.settle();

    expect(app.retryShown(), isFalse);
    expect(supabase.auth.currentUser?.id, _other);
  });

  appTest(
    'AF-01: an old login does not continue after a new login of the same account',
    (app) async {
      tableResponseDelays['user_profiles'] = const Duration(seconds: 2);
      await app.openLogin(_Entry.myPage);
      await app.tapGoogle();
      await app.until(app.profileRequested, 'profile request');
      await app.tester.runAsync(
        () => supabase.auth.signInWithPassword(
          email: 'a@test.com',
          password: 'x',
        ),
      );
      await app.settle();

      expect(supabase.auth.currentUser?.id, _userId);
      expect(app.agreementVisible, isFalse);
    },
  );

  appTest(
    'AF-01: a token refresh while the agreement page is open does not stop the consent',
    (app) async {
      await app.openAgreement(_Entry.myPage);
      await app.tester.runAsync(() => supabase.auth.refreshSession());
      await app.settle();
      await app.agreeToTheEnd();

      expect(app.routes.stack, ['/']);
      expect(_agreementWrites(), hasLength(1));
    },
  );

  for (final entry in [_Entry.myPage, _Entry.requireLoginDialog]) {
    appTest(
      'AG-04: ${entry.name}: the sign-up screen of a covered login is removed',
      (app) async {
        google.gate = Completer<void>();
        await app.openLogin(_Entry.myPage);
        await app.tapGoogle();
        await app.until(() => google.calls == 1, 'first login is pending');
        final first = google.gate!;
        navigatorKey.currentState!.pop();
        await app.settle();
        google.gate = Completer<void>();
        await app.openLogin(entry);
        await app.tapGoogle();
        await app.until(() => google.calls == 2, 'second login is pending');
        final second = google.gate!;

        first.complete();
        await app.until(() => app.agreementVisible, 'first agreement page');
        await app.settle();
        app.becomes(_other, _profile(agreed: false));
        second.complete();
        await app.until(
          () => supabase.auth.currentUser?.id == _other,
          'second logged in',
        );
        await app.settle();

        expect(app.agreementVisible, isTrue);
        expect(app.routes.stack, ['/', SignUpScreen.routeName]);
        await app.agreeToTheEnd();
        expect(app.routes.stack, ['/']);
        expect(_agreementWrites().map((w) => w['id']), [_other]);
      },
    );
  }

  appTest(
    'AH-01: disposing the scope while the native login is pending throws nothing',
    (app) async {
      google.gate = Completer<void>();
      await app.openLogin(_Entry.myPage);
      await app.tapGoogle();
      await app.until(() => google.calls == 1, 'login is pending');
      await app.tester.pumpWidget(const SizedBox());
      google.gate!.complete();
      await app.settle();

      expect(supabase.auth.currentUser?.id, _userId);
      expect(
        secureStore.containsKey('session'),
        isTrue,
        reason: 'the work after the sign-in went on',
      );
    },
  );

  // ---- 4차 재확인 ----

  appTest(
    'AF-01: a late profile of an old login does not replace the profile of a new login',
    (app) async {
      tableResponseDelays['user_profiles'] = const Duration(seconds: 2);
      await app.openLogin(_Entry.myPage);
      await app.tapGoogle();
      await app.until(app.profileRequested, 'profile request');
      await app.tester.runAsync(
        () => supabase.auth.signInWithPassword(
          email: 'a@test.com',
          password: 'x',
        ),
      );
      final before = app.ref.read(userInfoProvider).value;
      await app.settle();

      expect(app.ref.read(userInfoProvider).value, same(before));
    },
  );

  for (final entry in _Entry.values) {
    appTest(
      'AG-04: ${entry.name}: an agreed login retires the agreement page of an older login',
      (app) async {
        google.gate = Completer<void>();
        await app.openLogin(_Entry.myPage);
        await app.tapGoogle();
        await app.until(() => google.calls == 1, 'first login is pending');
        final first = google.gate!;
        navigatorKey.currentState!.pop();
        await app.settle();
        google.gate = Completer<void>();
        await app.openLogin(entry);
        await app.tapGoogle();
        await app.until(() => google.calls == 2, 'second login is pending');
        final second = google.gate!;

        first.complete();
        await app.until(() => app.agreementVisible, 'first agreement page');
        await app.settle();
        app.becomes(_other, _profile(agreed: true));
        second.complete();
        await app.until(
          () => supabase.auth.currentUser?.id == _other,
          'second logged in',
        );
        await app.settle();

        expect(app.agreementVisible, isFalse);
        expect(app.routes.stack, ['/']);
      },
    );
  }

  for (final agreed in [true, false]) {
    appTest(
      'AI-01: a newer login removes the retry dialog of an older login (agreed: $agreed)',
      (app) async {
        google.gate = Completer<void>();
        await app.openLogin(_Entry.myPage);
        await app.tapGoogle();
        await app.until(() => google.calls == 1, 'first login is pending');
        final first = google.gate!;
        navigatorKey.currentState!.pop();
        await app.settle();
        google.gate = Completer<void>();
        await app.openLogin(_Entry.communityHome);
        await app.tapGoogle();
        await app.until(() => google.calls == 2, 'second login is pending');
        final second = google.gate!;

        statusCodes['user_profiles'] = 500;
        first.complete();
        await app.until(app.retryShown, 'retry dialog of the first login');
        await app.settle();
        statusCodes.clear();
        app.becomes(_other, _profile(agreed: agreed));
        second.complete();
        await app.until(
          () => supabase.auth.currentUser?.id == _other,
          'second logged in',
        );
        await app.settle();

        expect(app.retryShown(), isFalse);
        if (!agreed) {
          expect(app.agreementVisible, isTrue);
          await app.agreeToTheEnd();
          expect(_agreementWrites().map((w) => w['id']), [_other]);
        }
        expect(app.retryShown(), isFalse);
        expect(app.routes.stack, ['/']);
      },
    );
  }

  appTest('AI-01: a logout removes the retry dialog', (app) async {
    statusCodes['user_profiles'] = 500;
    await app.openLogin(_Entry.myPage);
    await app.tapGoogle();
    await app.until(app.retryShown, 'retry dialog');
    await app.settle();
    unawaited(app.push('deep link'));
    await app.settle();
    await app.tester.runAsync(() => supabase.auth.signOut());
    await app.settle();

    expect(app.retryShown(), isFalse);
    expect(app.routes.stack, ['/', SignUpScreen.routeName, 'deep link']);
  });

  // ---- 5차: 소유자가 끝나면 그 소유자가 연 것은 모두 닫힌다 ----

  final endings = <String, Future<void> Function(_App)>{
    'another account': (app) async {
      nextSignInUserId = _other;
      await app.tester.runAsync(
        () => supabase.auth.signInWithPassword(
          email: 'b@test.com',
          password: 'x',
        ),
      );
    },
    'a new login of the same account': (app) => app.tester.runAsync(
      () =>
          supabase.auth.signInWithPassword(email: 'a@test.com', password: 'x'),
    ),
    'a logout': (app) => app.tester.runAsync(() => supabase.auth.signOut()),
  };
  for (final MapEntry(key: ending, value: end) in endings.entries) {
    appTest('$ending closes the agreement page and keeps the page above it', (
      app,
    ) async {
      await app.openAgreement(_Entry.myPage);
      unawaited(app.push('deep link'));
      await app.settle();
      await end(app);
      await app.settle();

      expect(app.routes.stack, ['/', 'deep link']);
      expect(app.signUpStack.peek(), isA<LoginPage>());
    });

    appTest('$ending closes the withdrawal notice', (app) async {
      rawTableBodies['user_profiles'] = jsonEncode([
        {..._profile(agreed: false), 'deleted_at': '2026-01-01T00:00:00Z'},
      ]);
      await app.openLogin(_Entry.myPage);
      await app.tapGoogle();
      await app.until(
        () => find.text(app.l.error_message_withdrawal).evaluate().isNotEmpty,
        'withdrawal dialog',
      );
      await app.settle();
      await end(app);
      await app.settle();

      expect(find.text(app.l.error_message_withdrawal), findsNothing);
      expect(app.routes.stack, ['/', SignUpScreen.routeName]);
    });

    appTest('$ending closes the result of the consent', (app) async {
      await app.openAgreement(_Entry.myPage);
      await app.openPrivacy();
      await app.tester.tap(
        find.text(app.l.label_button_agreement).hitTestable(),
      );
      await app.until(
        () => find.text(app.l.message_agreement_success).evaluate().isNotEmpty,
        'success dialog',
      );
      await app.settle();
      await end(app);
      await app.settle();

      expect(find.text(app.l.message_agreement_success), findsNothing);
      expect(app.routes.stack, ['/']);
    });

    appTest('$ending closes the notice of a failed consent', (app) async {
      await app.openAgreement(_Entry.myPage);
      await app.openPrivacy();
      statusCodes[submitAgreementRpcKey] = 500;
      await app.tester.tap(
        find.text(app.l.label_button_agreement).hitTestable(),
      );
      await app.until(
        () => find.text(app.l.message_agreement_fail).evaluate().isNotEmpty,
        'failure dialog',
      );
      await app.settle();
      await end(app);
      await app.settle();

      expect(find.text(app.l.message_agreement_fail), findsNothing);
      expect(app.routes.stack, ['/']);
    });

    appTest('$ending closes a covered retry dialog and nothing else', (
      app,
    ) async {
      statusCodes['user_profiles'] = 500;
      await app.openLogin(_Entry.myPage);
      await app.tapGoogle();
      await app.until(app.retryShown, 'retry dialog');
      await app.settle();
      unawaited(app.push('deep link'));
      await app.settle();
      await end(app);
      await app.settle();

      expect(app.routes.stack, ['/', SignUpScreen.routeName, 'deep link']);
    });
  }

  appTest('a token refresh closes nothing', (app) async {
    await app.openAgreement(_Entry.myPage);
    await app.tester.runAsync(() => supabase.auth.refreshSession());
    await app.settle();

    expect(app.agreementVisible, isTrue);
    expect(app.routes.stack, ['/', SignUpScreen.routeName]);
  });

  // ---- 5차 재확인 ----

  final dialogs = <String, Future<String> Function(_App)>{
    'retry': (app) async {
      statusCodes['user_profiles'] = 500;
      await app.openLogin(_Entry.myPage);
      await app.tapGoogle();
      await app.until(app.retryShown, 'retry dialog');
      return app.l.label_retry;
    },
    'cancel of retry': (app) async {
      statusCodes['user_profiles'] = 500;
      await app.openLogin(_Entry.myPage);
      await app.tapGoogle();
      await app.until(app.retryShown, 'retry dialog');
      return app.l.dialog_button_cancel;
    },
    'withdrawal notice': (app) async {
      rawTableBodies['user_profiles'] = jsonEncode([
        {..._profile(agreed: false), 'deleted_at': '2026-01-01T00:00:00Z'},
      ]);
      await app.openLogin(_Entry.myPage);
      await app.tapGoogle();
      await app.until(
        () => find.text(app.l.error_message_withdrawal).evaluate().isNotEmpty,
        'withdrawal dialog',
      );
      return app.l.dialog_button_ok;
    },
    'consent result': (app) async {
      await app.openAgreement(_Entry.myPage);
      await app.openPrivacy();
      await app.tester.tap(
        find.text(app.l.label_button_agreement).hitTestable(),
      );
      await app.until(
        () => find.text(app.l.message_agreement_success).evaluate().isNotEmpty,
        'success dialog',
      );
      return app.l.dialog_button_ok;
    },
    'consent failure': (app) async {
      await app.openAgreement(_Entry.myPage);
      await app.openPrivacy();
      statusCodes[submitAgreementRpcKey] = 500;
      await app.tester.tap(
        find.text(app.l.label_button_agreement).hitTestable(),
      );
      await app.until(
        () => find.text(app.l.message_agreement_fail).evaluate().isNotEmpty,
        'failure dialog',
      );
      return app.l.dialog_button_ok;
    },
  };
  for (final MapEntry(key: name, value: open) in dialogs.entries) {
    appTest('AI-01: a late tap on the closed $name closes nothing else', (
      app,
    ) async {
      final label = await open(app);
      await app.settle();
      final press = app.tester
          .widget<TextButton>(find.widgetWithText(TextButton, label).last)
          .onPressed!;
      nextSignInUserId = _other;
      await app.tester.runAsync(
        () => supabase.auth.signInWithPassword(
          email: 'b@test.com',
          password: 'x',
        ),
      );
      await app.settle();
      final before = List.of(app.routes.stack);
      press();
      await app.settle();

      expect(app.routes.stack, before);
      expect(supabase.auth.currentUser?.id, _other);
    });
  }

  for (final MapEntry(key: name, value: open) in dialogs.entries) {
    appTest('$name: a tap in the turn of a logout does nothing', (app) async {
      final label = await open(app);
      await app.settle();
      final press = app.tester
          .widget<TextButton>(find.widgetWithText(TextButton, label).last)
          .onPressed!;
      final before = List.of(app.routes.stack);
      // 세션은 지금 지워지지만, 창을 닫는 이벤트는 아직 오지 않았다.
      unawaited(supabase.auth.signOut(scope: SignOutScope.local));
      press();
      expect(app.routes.stack, before);
      await app.settle();
    });

    appTest('$name: a tap while another page covers the dialog does nothing', (
      app,
    ) async {
      final label = await open(app);
      await app.settle();
      final press = app.tester
          .widget<TextButton>(find.widgetWithText(TextButton, label).last)
          .onPressed!;
      unawaited(app.push('cover'));
      await app.settle();
      final before = List.of(app.routes.stack);
      press();
      await app.settle();

      expect(app.routes.stack, before);
      expect(supabase.auth.currentUser?.id, _userId);
    });
  }

  appTest('a tap on the terms in the turn of a logout does not go on', (
    app,
  ) async {
    await app.openAgreement(_Entry.myPage);
    final agree = app.tester
        .widget<ElevatedButton>(
          find
              .widgetWithText(ElevatedButton, app.l.label_button_agreement)
              .last,
        )
        .onPressed!;
    unawaited(supabase.auth.signOut(scope: SignOutScope.local));
    agree();

    expect(app.signUpStack.peek(), isA<LoginPage>());
    await app.settle();
    expect(app.routes.stack, ['/']);
  });

  appTest(
    'a profile request that does not answer offers a retry after 30 seconds',
    (app) async {
      tableResponseDelays['user_profiles'] = const Duration(minutes: 5);
      await app.openLogin(_Entry.myPage);
      await app.tapGoogle();
      await app.until(app.profileRequested, 'profile request');
      await app.tester.pump(const Duration(seconds: 31));
      await app.until(app.retryShown, 'retry dialog');

      expect(app.agreementVisible, isFalse);
      await app.tester.pump(const Duration(minutes: 6));
    },
  );

  appTest(
    'AJ-01: a page opened right after an agreed login is kept',
    agreed: true,
    (app) async {
      await app.openLogin(_Entry.myPage);
      await app.tapGoogle();
      for (var i = 0; i < 400 && app.routes.stack.length > 1; i++) {
        await app.turn(5);
      }
      expect(app.routes.stack, ['/']);
      unawaited(app.push('deep link'));
      await app.settle();

      expect(app.routes.stack, ['/', 'deep link']);
    },
  );

  appTest(
    'an agreed login from a detail page returns to that page',
    agreed: true,
    (app) async {
      await app.tester.tap(find.text('open detail'));
      await app.until(
        () => find.text('detail needs login').evaluate().isNotEmpty,
        'detail',
      );
      await app.settle();
      await app.tester.tap(find.text('detail needs login'));
      await app.acceptLoginDialog();
      await app.until(
        () => find.byType(LoginPage).evaluate().isNotEmpty,
        'login page',
      );
      await app.settle();
      await app.tapGoogle();
      await app.until(() => supabase.auth.currentUser != null, 'logged in');
      await app.settle();

      expect(app.routes.stack, ['/', 'detail']);
    },
  );

  // ---- 실제 UserInfo(계정이 바뀌면 스스로 다시 읽는다)와 함께 ----

  // 로그인은 회원 프로필 전체를 읽지 않는다. 탈퇴 여부만 id·deleted_at 으로 읽는다
  // (PICNIC-3353). 프로필을 읽는 것은 다시 빌드되는 UserInfo 뿐이다.
  late List<Completer<int?>> reads;
  late List<Uri> readUris;
  late int profileRequestsBefore;
  List<Uri> profileRequests() => [
    for (final u in capturedMockRequests)
      if (u.path.endsWith('/rest/v1/user_profiles')) u,
  ];
  void holdReads() {
    reads = [];
    profileRequestsBefore = profileRequests().length;
    tableGates['user_profiles'] = (i) {
      final gate = Completer<int?>();
      reads.add(gate);
      return gate.future;
    };
  }

  /// 다시 빌드된 UserInfo 의 프로필 조회와 로그인의 탈퇴 여부 조회를 기다린다.
  /// 실패하면 어떤 조회가 있었는지와 동의 확인 상태를 알린다.
  Future<void> waitForBothReads(_App app) async {
    // 로그인은 이제 프로필 전체가 아니라 탈퇴 여부(id,deleted_at)만 읽는다.
    for (var i = 0; i < 160 && reads.isEmpty; i++) {
      await app.turn();
    }
    // 프로필을 지켜보는 첫 화면은 로그인 화면 아래에 가려져 있다. Riverpod 3 는
    // 가려진 화면의 구독을 멈추므로, 다시 빌드되는 UserInfo 는 누가 읽을 때까지
    // 기다린다. 보이는 화면이 프로필을 지켜보는 경우처럼 읽어서, 두 조회가 동시에
    // 진행되는 경우를 그대로 시험한다.
    app.ref.read(userInfoProvider);
    for (var i = 0; i < 160 && reads.length < 2; i++) {
      await app.turn();
    }
    final selects = [
      for (final u in profileRequests().skip(profileRequestsBefore))
        u.queryParameters['select'],
    ];
    expect(
      reads.length,
      2,
      reason:
          'the rebuild reads the profile and the login reads the standing; '
          'reads: $selects; gate: '
          '${app.ref.read(requiredAgreementGateProvider).runtimeType}',
    );
  }

  /// [reads] 중 로그인의 탈퇴 여부 조회의 순서.
  int standingRead() {
    readUris = profileRequests().skip(profileRequestsBefore).toList();
    final i = readUris.indexWhere(
      (u) => u.queryParameters['select'] == 'id,deleted_at',
    );
    expect(i, isNot(-1), reason: 'the login reads the account standing');
    return i;
  }

  for (final rebuildFirst in [true, false]) {
    final order = rebuildFirst
        ? 'the rebuild answers first'
        : 'the login answers first';
    appTest(
      'real UserInfo, $order: an agreed login ends with the profile',
      agreed: true,
      realUserInfo: true,
      (app) async {
        await app.openLogin(_Entry.myPage);
        holdReads();
        await app.tapGoogle();
        await waitForBothReads(app);
        final standing = standingRead();
        final rebuild = 1 - standing;
        expect(readUris[rebuild].queryParameters['select'], contains('star_candy'));
        for (final i in rebuildFirst ? [rebuild, standing] : [standing, rebuild]) {
          reads[i].complete(null);
          await app.settle();
        }

        expect(app.routes.stack, ['/']);
        expect(app.agreementVisible, isFalse);
        expect(app.ref.read(userInfoProvider).value?.id, _userId);
      },
    );

    appTest(
      'real UserInfo, $order: a login without consent ends on the agreement page',
      realUserInfo: true,
      (app) async {
        await app.openLogin(_Entry.communityHome);
        holdReads();
        await app.tapGoogle();
        await waitForBothReads(app);
        final standing = standingRead();
        final rebuild = 1 - standing;
        for (final i in rebuildFirst ? [rebuild, standing] : [standing, rebuild]) {
          reads[i].complete(null);
          await app.settle();
        }
        expect(app.agreementVisible, isTrue);
        expect(app.ref.read(userInfoProvider).value?.id, _userId);

        tableGates.clear();
        await app.agreeToTheEnd();
        expect(app.routes.stack, ['/']);
        expect(_agreementWrites(), hasLength(1));
      },
    );
  }

  appTest(
    'real UserInfo: a failed rebuild does not stop an agreed login',
    agreed: true,
    realUserInfo: true,
    (app) async {
      await app.openLogin(_Entry.myPage);
      holdReads();
      await app.tapGoogle();
      await waitForBothReads(app);
      final standing = standingRead();
      reads[1 - standing].complete(500);
      await app.settle();
      reads[standing].complete(null);
      await app.settle();

      expect(app.routes.stack, ['/']);
      expect(app.agreementVisible, isFalse);
      expect(app.retryShown(), isFalse);
    },
  );

  appTest(
    'real UserInfo: a failed standing read offers a retry and keeps the profile of the rebuild',
    agreed: true,
    realUserInfo: true,
    (app) async {
      await app.openLogin(_Entry.myPage);
      holdReads();
      await app.tapGoogle();
      await waitForBothReads(app);
      final standing = standingRead();
      reads[1 - standing].complete(null);
      await app.settle();
      reads[standing].complete(500);
      await app.until(app.retryShown, 'retry dialog');
      await app.settle();
      expect(app.ref.read(userInfoProvider).value?.id, _userId);

      tableGates.clear();
      await app.tapRetry();
      await app.settle();
      expect(app.routes.stack, ['/']);
      expect(app.ref.read(userInfoProvider).value?.id, _userId);
    },
  );

  // ---- 변형 검사가 찾은 빈틈 ----

  appTest('the back arrow does nothing while the consent is being written', (
    app,
  ) async {
    await app.openAgreement(_Entry.myPage);
    await app.openPrivacy();
    final arrow = app.tester.getCenter(
      find
          .descendant(
            of: find.byType(AgreementPrivacyPage),
            matching: find.byType(InkWell),
          )
          .first,
    );
    tableResponseDelays[submitAgreementRpcKey] = const Duration(seconds: 1);
    await app.tester.tap(find.text(app.l.label_button_agreement).hitTestable());
    await app.turn();
    await app.tester.tapAt(arrow);
    await app.turn();

    expect(app.signUpStack.peek(), isA<AgreementPrivacyPage>());
    await app.until(
      () => find.text(app.l.message_agreement_success).evaluate().isNotEmpty,
      'success dialog',
    );
    await app.settle();
  });

  appTest('the end of one login does not reset the agreement page of another', (
    app,
  ) async {
    await app.openAgreement(_Entry.myPage);
    final container = ProviderScope.containerOf(navigatorKey.currentContext!);
    final page = app.signUpStack.peek();
    final stranger = AuthOwner.capture(container);

    resetSignUpOf(container, stranger);
    expect(app.signUpStack.peek(), same(page));

    resetSignUpOf(container, (page as AgreementTermsPage).owner!);
    expect(app.signUpStack.peek(), isA<LoginPage>());
    await app.settle();
  });
}

class _FakeLogin implements SocialLogin {
  _FakeLogin({this.error});

  final Object? error;

  @override
  Future<SocialLoginResult> login() async {
    if (error case final e?) throw e;
    return const SocialLoginResult(idToken: 'fake');
  }

  @override
  Future<void> logout() async {}
}

/// 동의 저장 RPC 에 보낸 요청의 본문과, 그 요청을 보낸 계정(`id`). 상태 조회 RPC 는
/// 들어 있지 않다. 예전 표(`user_agreement`)에 직접 쓴 요청은 없어야 한다.
List<Map<String, dynamic>> _agreementWrites() {
  expect(
    capturedMockWrites.where(
      (r) => r.url.path.endsWith('/rest/v1/user_agreement'),
    ),
    isEmpty,
    reason: 'nothing is written to the legacy table',
  );
  return [
    for (final r in capturedMockWrites)
      if (r.url.path.endsWith('/rest/v1/$submitAgreementRpcKey'))
        {
          'id': _subOf(r.headers['Authorization']),
          ...(jsonDecode(r.body) as Map).cast<String, dynamic>(),
        },
  ];
}

String? _subOf(String? authorization) {
  final parts = authorization?.substring('Bearer '.length).split('.');
  if (parts == null || parts.length != 3) return null;
  final payload = jsonDecode(
    utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
  );
  return (payload as Map)['sub'] as String?;
}
