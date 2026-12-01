// PICNIC-3353 재현: 약관 기록이 없는 사용자가 로그인하면 동의 화면이 보이는가.
//
// 화면 전환 코드(LoginPage, AuthService, GoogleLogin, NavigationInfo, SignUpScreen)는
// 모두 실제 코드다. 대역은 세 가지뿐이다: 구글 로그인 플러그인, Supabase 의 HTTP
// 응답, 플랫폼 채널(보안 저장소·연결 상태). 운영에는 접속하지 않는다.
// ignore_for_file: depend_on_referenced_packages
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:picnic_lib/core/config/environment.dart';
import 'package:picnic_lib/l10n/app_localizations.dart';
import 'package:picnic_lib/presentation/common/navigator_key.dart';
import 'package:picnic_lib/presentation/dialogs/require_login_dialog.dart';
import 'package:picnic_lib/presentation/pages/signup/agreement_terms_page.dart';
import 'package:picnic_lib/presentation/pages/signup/login_page.dart';
import 'package:picnic_lib/presentation/providers/navigation_provider.dart';
import 'package:picnic_lib/presentation/screens/signup/signup_screen.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/host_app_asset_bundle.dart';
import '../../../helpers/ignore_image_errors.dart';
import '../../../helpers/load_test_fonts.dart';
import '../../../helpers/mock_providers.dart';
import '../../../helpers/mock_supabase.dart';
import '../../../helpers/test_app.dart';
import '../../../helpers/test_environment.dart';

const _userId = '00000000-0000-4000-8000-000000000001';

class _FakeGoogle extends GoogleSignInPlatform {
  int calls = 0;

  @override
  Future<void> init(InitParameters params) async {}

  @override
  Future<AuthenticationResults?>? attemptLightweightAuthentication(
    AttemptLightweightAuthenticationParameters params,
  ) => null;

  @override
  bool supportsAuthenticate() => true;

  @override
  Future<AuthenticationResults> authenticate(AuthenticateParameters params) async {
    calls++;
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

/// 실제 라우트 이름과 경로의 순서를 기록한다.
class _Routes extends NavigatorObserver {
  final List<String> log = [];

  String _name(Route<dynamic>? r) =>
      r?.settings.name ?? r.runtimeType.toString().split('<').first;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      log.add('push ${_name(route)}');

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      log.add('pop ${_name(route)}');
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

enum _Entry { myPage, requireLoginDialog, communityHome }

class _Outcome {
  _Outcome(this.routes, this.googleCalls, this.loggedIn, this.agreementVisible,
      this.signUpHostPresent, this.agreementOnStack, this.errors);

  final List<String> routes;
  final int googleCalls;
  final bool loggedIn;
  final bool agreementVisible;
  final bool signUpHostPresent;
  final bool agreementOnStack;
  final List<String> errors;

  @override
  String toString() =>
      'routes=$routes google=$googleCalls loggedIn=$loggedIn '
      'agreementVisible=$agreementVisible signUpHost=$signUpHostPresent '
      'agreementOnStack=$agreementOnStack errors=$errors';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadTestFonts);

  late _FakeGoogle google;
  late void Function() restore;

  void channel(String name, Object? Function(MethodCall) reply) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(MethodChannel(name), (c) async => reply(c));
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(name), null),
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
    final store = <String, String>{};
    channel('plugins.it_nomads.com/flutter_secure_storage', (c) {
      final a = (c.arguments as Map?)?.cast<String, dynamic>() ?? {};
      if (c.method == 'write') {
        store[a['key'] as String] = a['value'] as String;
      }
      if (c.method == 'read') return store[a['key']];
      if (c.method == 'containsKey') return store.containsKey(a['key']);
      return null;
    });
    channel('dev.fluttercommunity.plus/connectivity', (c) => ['wifi']);
    channel('dev.fluttercommunity.plus/package_info', (c) => {
      'appName': 'picnic', 'packageName': 'test', 'version': '1.0.0', 'buildNumber': '1',
    });
    restore = suppressImageErrors();
  });

  tearDown(() {
    restore();
    tearDownMockSupabase();
  });

  Future<_Outcome> login(WidgetTester tester, _Entry entry, {required bool agreed}) async {
    tester.view.physicalSize = const Size(393 * 3, 892 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    setupMockSupabase({
      'user_profiles': [_profile(agreed: agreed)],
      'policy': [
        {'id': 1, 'type': 'terms', 'language': 'ko', 'content': 'terms', 'version': ''},
      ],
      'device_bans': <dynamic>[],
    }, userId: _userId);

    final errors = <String>[];
    final previous = FlutterError.onError;
    FlutterError.onError = (d) {
      if (isExpectedImageOrAssetError(d.exception) || d.library == 'image resource service') return;
      errors.add(d.exceptionAsString().split('\n').first);
    };

    final routes = _Routes();
    late WidgetRef homeRef;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...defaultProviderOverrides(loggedIn: false, overrideNavigation: false),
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
            routes: {SignUpScreen.routeName: (_) => const SignUpScreen()},
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) {
                  homeRef = ref;
                  return Center(
                    child: TextButton(
                      onPressed: () {
                        switch (entry) {
                          case _Entry.myPage:
                            Navigator.of(context).pushNamed(SignUpScreen.routeName);
                          case _Entry.requireLoginDialog:
                            showRequireLoginDialog();
                          case _Entry.communityHome:
                            Navigator.push(
                              context,
                              MaterialPageRoute<void>(builder: (_) => const LoginPage()),
                            );
                        }
                      },
                      child: const Text('enter'),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );

    // 실제 IO(이름 조회, 대역 HTTP)와 가짜 시계를 번갈아 흘린다.
    Future<void> turn([int ms = 50]) async {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(Duration(milliseconds: ms));
    }

    Future<void> until(bool Function() done, {int max = 120}) async {
      for (var i = 0; i < max && !done(); i++) {
        await turn();
      }
    }

    await tester.tap(find.text('enter'));
    await turn(300);
    if (entry == _Entry.requireLoginDialog) {
      final l = AppLocalizations.of(navigatorKey.currentContext!);
      await until(() => find.text(l.dialog_content_login_required).evaluate().isNotEmpty);
      final ok = find.text(l.dialog_button_ok);
      expect(ok, findsWidgets, reason: 'dialog OK button');
      await tester.tap(ok.last);
    }
    await until(() => find.byType(LoginPage).evaluate().isNotEmpty);
    expect(find.byType(LoginPage), findsOneWidget, reason: 'login page is shown');
    await turn(600);

    await tester.tap(find.byType(ElevatedButton).first);
    await until(() => find.text('Login with Google').evaluate().isNotEmpty);
    await turn(600);
    await tester.tap(find.text('Login with Google'));
    await until(() => google.calls > 0);
    // 로그인 뒤의 처리(세션 확인, 프로필 조회, 닫기)와 전환 애니메이션이 끝날 때까지.
    for (var i = 0; i < 60; i++) {
      await turn(100);
    }

    final stack = homeRef.read(navigationInfoProvider).signUpNavigationStack;
    final o = _Outcome(
      List.of(routes.log),
      google.calls,
      supabase.auth.currentUser != null,
      find.byType(AgreementTermsPage).evaluate().isNotEmpty,
      find.byType(SignUpScreen).evaluate().isNotEmpty,
      stack?.peek() is AgreementTermsPage,
      errors,
    );
    FlutterError.onError = previous;
    await tester.pumpWidget(const SizedBox());
    await turn(1000);
    return o;
  }

  for (final entry in _Entry.values) {
    testWidgets('no agreement row, entry ${entry.name}: the agreement page is visible', (tester) async {
      final o = await login(tester, entry, agreed: false);
      // ignore: avoid_print
      print('REPRO ${entry.name} agreed=false $o');
      expect(o.googleCalls, 1);
      expect(o.loggedIn, isTrue);
      expect(o.agreementOnStack, isTrue, reason: 'the branch under test was reached');
      expect(o.errors, isEmpty);
      expect(o.agreementVisible, isTrue);
    });
  }

  testWidgets('control: agreed user, entry myPage: no agreement page', (tester) async {
    final o = await login(tester, _Entry.myPage, agreed: true);
    // ignore: avoid_print
    print('REPRO myPage agreed=true $o');
    expect(o.googleCalls, 1);
    expect(o.loggedIn, isTrue);
    expect(o.errors, isEmpty);
    expect(o.agreementOnStack, isFalse);
    expect(o.agreementVisible, isFalse);
  });
}

