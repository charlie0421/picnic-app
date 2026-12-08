// PICNIC-3353: 실제 App 루트의 필수 동의 확인. 로그인했지만 지금 계정이 서버에서
// 두 동의를 확인받지 않았으면 포털(보호된 회원 화면)을 만들지 않고, Branch 딥링크도
// 열지 않는다. 비회원과 확인된 회원은 그대로 포털을 쓴다.
// ignore_for_file: depend_on_referenced_packages
import 'dart:async';
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_app/app.dart';
import 'package:picnic_lib/core/config/environment.dart';
import 'package:picnic_lib/core/services/auth/auth_owner.dart';
import 'package:picnic_lib/core/services/auth/auth_service.dart';
import 'package:picnic_lib/core/services/branch_link_service.dart';
import 'package:picnic_lib/core/services/required_agreement_signal.dart';
import 'package:picnic_lib/core/utils/app_initializer.dart';
import 'package:picnic_lib/l10n/app_localizations.dart';
import 'package:picnic_lib/presentation/common/navigator_key.dart';
import 'package:picnic_lib/presentation/pages/vote/vote_detail_page.dart';
import 'package:picnic_lib/presentation/providers/app_initialization_provider.dart';
import 'package:picnic_lib/presentation/providers/navigation_provider.dart';
import 'package:picnic_lib/presentation/providers/required_agreement_gate_provider.dart';
import 'package:picnic_lib/presentation/providers/user_info_provider.dart';
import 'package:picnic_lib/presentation/screens/purchase.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SignOutScope;

import '../../picnic_lib/test/helpers/mock_supabase.dart';

const _a = '00000000-0000-4000-8000-00000000000a';
const _b = '00000000-0000-4000-8000-00000000000b';
const _t = '2026-12-01T00:00:00Z';
const _secureStorage = MethodChannel(
  'plugins.it_nomads.com/flutter_secure_storage',
);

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

/// 포털 대역. 만들어질 때마다 그때의 회원을 적는다. 사람이 보던 투표 페이지가
/// 있으면 그것을 보여 준다.
class _Portal extends ConsumerWidget {
  const _Portal(this.builds);

  final List<String?> builds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userInfoProvider).value;
    final stack = ref.watch(navigationInfoProvider).voteNavigationStack;
    // 실제 투표 화면은 그리지 않는다. 테스트가 넣은 페이지(Text)만 보여 준다.
    final top = stack != null && stack.length > 0 ? stack.peek() : null;
    builds.add(user?.id);
    return Scaffold(
      body: Column(
        children: [
          Text('portal ${user?.id ?? 'none'}'),
          if (top is Text) top,
        ],
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    Environment.initTestConfig({
      'theme': {
        'colors': {
          'primary': '0xFF6200EE',
          'secondary': '0xFF03DAC6',
          'sub': '0xFFBB86FC',
          'point': '0xFFFF0266',
          'point_900': '0xFFCF6679',
        },
      },
      'logging': {'level': 'off'},
    });
  });

  late ProviderContainer container;
  late List<String?> builds;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    AuthService.testLoginProviders = {};
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_secureStorage, (_) async => null);
    // 모의 서버는 프로필 조회를 id 로 거르지 않는다. 한 계정의 행만 둔다. 계정을
    // 바꾸는 테스트는 rawTableBodies 로 바꾼다.
    await setupMockSupabaseWithAuth({
      'user_profiles': [_profile(_a)],
      'policy': _policies,
    }, userId: _a);
    container = ProviderContainer();
    builds = [];
  });

  tearDown(() {
    container.dispose();
    RequiredAgreementPolicy.enforced = false;
    AuthService.testLoginProviders = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_secureStorage, null);
    tearDownMockSupabase();
  });

  Future<void> frames(WidgetTester tester, [int n = 30]) async {
    for (var i = 0; i < n; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(393 * 3, 892 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: App(
          startupAttempt: ({required retry}) async {},
          portalBuilder: (_) => _Portal(builds),
        ),
      ),
    );
    await frames(tester);
  }

  Future<void> stop(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await frames(tester, 5);
  }

  Finder terms() => find.byKey(const ValueKey('member-gate-terms'));
  Finder portal() => find.textContaining('portal ');

  Future<void> agreeToBoth(WidgetTester tester) async {
    final l = AppLocalizations.of(tester.element(terms()));
    await tester.tap(find.text(l.label_button_agreement).hitTestable());
    await frames(tester, 10);
    await tester.tap(find.text(l.label_button_agreement).hitTestable());
    await frames(tester);
  }

  testWidgets(
    'App does not build the Portal or open Branch for a signed-in account without consent',
    (tester) async {
      await start(tester);

      expect(terms(), findsOneWidget);
      expect(portal(), findsNothing);
      expect(builds, isEmpty, reason: 'the Portal never mounted');
      expect(_fullProfileReads(), isEmpty);
      expect(_submits(), isEmpty, reason: 'no automatic submit');
      expect(BranchLinkService.instance.isHandlerReady, isFalse);
      await stop(tester);
    },
  );

  testWidgets('App opens the Portal and Branch only after both agreements', (
    tester,
  ) async {
    await start(tester);
    await agreeToBoth(tester);

    expect(find.text('portal $_a'), findsOneWidget);
    expect(_submits(), hasLength(1));
    expect(BranchLinkService.instance.isHandlerReady, isTrue);
    await stop(tester);
  });

  testWidgets('App shows the Portal to a guest and opens Branch', (
    tester,
  ) async {
    await supabase.auth.signOut(scope: SignOutScope.local);
    await start(tester);

    expect(find.text('portal none'), findsOneWidget);
    expect(terms(), findsNothing);
    expect(BranchLinkService.instance.isHandlerReady, isTrue);
    await stop(tester);
  });

  testWidgets('App shows the Portal to an agreed member after the check', (
    tester,
  ) async {
    _agree(_a);
    await start(tester);

    expect(find.text('portal $_a'), findsOneWidget);
    expect(builds.where((id) => id != null && id != _a), isEmpty);
    expect(BranchLinkService.instance.isHandlerReady, isTrue);
    await stop(tester);
  });

  testWidgets(
    'App closes the Portal and Branch in the next frame when the account switches to one without consent',
    (tester) async {
      _agree(_a);
      await start(tester);
      expect(find.text('portal $_a'), findsOneWidget);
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
        portal(),
        findsNothing,
        reason:
            'gate: ${container.read(requiredAgreementGateProvider).runtimeType} '
            '${container.read(requiredAgreementGateProvider).userId == _b ? 'B' : 'not B'}; '
            'live is B: ${supabase.auth.currentUser?.id == _b}',
      );
      await frames(tester);
      expect(terms(), findsOneWidget);
      expect(builds.skip(before).where((id) => id != null), isEmpty);
      expect(BranchLinkService.instance.isHandlerReady, isFalse);
      await stop(tester);
    },
  );

  testWidgets(
    'App keeps the Portal and Branch closed while the status of the new account is outstanding',
    (tester) async {
      _agree(_a);
      await start(tester);
      expect(find.text('portal $_a'), findsOneWidget);
      expect(BranchLinkService.instance.isHandlerReady, isTrue);
      final before = builds.length;

      // B 의 상태 응답을 첫 프레임이 지나도록 붙잡는다.
      final heldB = Completer<int?>();
      tableGates[agreementStatusRpcKey] = (_) => heldB.future;
      nextSignInUserId = _b;
      rawTableBodies['user_profiles'] = jsonEncode([_profile(_b)]);
      await supabase.auth.signInWithPassword(email: 'b@test.com', password: 'x');
      await tester.pump(Duration.zero);

      expect(
        container.read(requiredAgreementGateProvider),
        isA<MemberGateChecking>(),
      );
      expect(portal(), findsNothing);
      expect(builds.skip(before), isEmpty, reason: 'the Portal never rebuilt');
      expect(BranchLinkService.instance.isHandlerReady, isFalse);

      heldB.complete(null);
      await frames(tester);
      expect(terms(), findsOneWidget);
      expect(portal(), findsNothing);
      expect(BranchLinkService.instance.isHandlerReady, isFalse);
      await stop(tester);
    },
  );

  /// 딥링크가 투표 화면 줄에 올린 상세 페이지. 포털 대역은 이것을 그리지 않는다.
  List<VoteDetailPage> votePages() => [
    ...?container
        .read(navigationInfoProvider)
        .voteNavigationStack
        ?.items
        .whereType<VoteDetailPage>(),
  ];

  testWidgets(
    'App drops a link that waited for an account without consent when that account logs out',
    (tester) async {
      await start(tester);
      expect(terms(), findsOneWidget);
      // 알림 탭이나 Branch 링크가 동의 화면 뒤에서 기다린다.
      BranchLinkService.instance.hold(
        'https://applink.picnic.fan/vote/detail/33531',
      );
      await frames(tester, 3);
      expect(votePages(), isEmpty);

      await supabase.auth.signOut(scope: SignOutScope.local);
      await frames(tester);

      expect(find.text('portal none'), findsOneWidget);
      expect(BranchLinkService.instance.isHandlerReady, isTrue);
      expect(
        votePages(),
        isEmpty,
        reason: 'the link of the account that left does not open for the guest',
      );
      await stop(tester);
    },
  );

  testWidgets(
    'App drops a link that waited for an account without consent when another account signs in',
    (tester) async {
      await start(tester);
      expect(terms(), findsOneWidget);
      BranchLinkService.instance.hold(
        'https://applink.picnic.fan/vote/detail/33532',
      );
      await frames(tester, 3);

      _agree(_b);
      nextSignInUserId = _b;
      rawTableBodies['user_profiles'] = jsonEncode([_profile(_b)]);
      await supabase.auth.signInWithPassword(email: 'b@test.com', password: 'x');
      await frames(tester);

      expect(find.text('portal $_b'), findsOneWidget);
      expect(BranchLinkService.instance.isHandlerReady, isTrue);
      expect(
        votePages(),
        isEmpty,
        reason: 'the link of A does not open for B',
      );
      await stop(tester);
    },
  );

  testWidgets(
    'App drops a link that waited when the same account logs out and signs in again before the next frame',
    (tester) async {
      await start(tester);
      expect(terms(), findsOneWidget);
      BranchLinkService.instance.hold(
        'https://applink.picnic.fan/vote/detail/33535',
      );
      await frames(tester, 3);
      expect(votePages(), isEmpty);

      // 로그아웃과 같은 계정의 새 로그인 사이에 프레임이 없다. 링크 줄은 그 사이에
      // 계정을 한 번도 보지 못한다. 계정은 같고 로그인만 다르다.
      _agree(_a);
      await supabase.auth.signOut(scope: SignOutScope.local);
      await supabase.auth.signInWithPassword(email: 'a@test.com', password: 'x');
      await frames(tester);

      expect(find.text('portal $_a'), findsOneWidget);
      expect(BranchLinkService.instance.isHandlerReady, isTrue);
      expect(
        votePages(),
        isEmpty,
        reason: 'the link of the earlier login does not open for the new login',
      );
      await stop(tester);
    },
  );

  testWidgets(
    'App opens a link that waited once after the same account agrees',
    (tester) async {
      await start(tester);
      expect(terms(), findsOneWidget);
      BranchLinkService.instance.hold(
        'https://applink.picnic.fan/vote/detail/33533',
      );
      await frames(tester, 3);
      expect(votePages(), isEmpty);

      await agreeToBoth(tester);

      expect(find.text('portal $_a'), findsOneWidget);
      expect(votePages(), hasLength(1));
      await stop(tester);
    },
  );

  testWidgets(
    'App does not open a link that waited when the app cannot confirm the consent the server stored, and opens it once after a confirmed save',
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
      // 다른 테스트가 쓰지 않는 링크. 2초 안에 다시 온 같은 링크는 버려진다.
      BranchLinkService.instance.hold(
        'https://applink.picnic.fan/vote/detail/33566',
      );
      await frames(tester, 3);
      await agreeToBoth(tester);
      expect(_submits(), hasLength(1), reason: 'the submit is pending');

      // 응답을 기다리는 동안 앱이 뒤로 갔다 온다. 이 복귀의 확인은 건너뛴다.
      _agree(_a);
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await frames(tester, 5);

      held.complete(null);
      await frames(tester);

      expect(portal(), findsNothing);
      expect(
        votePages(),
        isEmpty,
        reason: 'a save that was not confirmed runs no waiting navigation',
      );
      expect(
        container.read(requiredAgreementGateProvider),
        isA<MemberGatePending>(),
      );

      rawTableBodies.remove(submitAgreementRpcKey);
      tableGates.clear();
      final l = AppLocalizations.of(
        tester.element(find.byType(AlertDialog)),
      );
      await tester.tap(find.text(l.dialog_button_ok));
      await frames(tester, 5);
      await tester.tap(find.text(l.label_button_agreement).hitTestable());
      await frames(tester);

      expect(_submits(), hasLength(2));
      expect(find.text('portal $_a'), findsOneWidget);
      expect(votePages(), hasLength(1));
      await stop(tester);
    },
  );

  testWidgets(
    'App holds a link that arrives in the frame where the member gate closes, and opens it once after the same account agrees',
    (tester) async {
      _agree(_a);
      await start(tester);
      expect(find.text('portal $_a'), findsOneWidget);
      expect(BranchLinkService.instance.isHandlerReady, isTrue);

      // 보호된 요청이 거절돼 회원 확인이 닫힌다. 앱은 다음 프레임 끝에야 링크 줄에
      // "준비 안 됨"을 알린다. 그 프레임 전에 알림 탭이 링크를 세운다.
      mockRequiredAgreements.clear();
      RequiredAgreementSignals.report(
        RequiredAgreementRejection(
          userId: _a,
          sessionId: authSessionIdOf(supabase.auth.currentSession),
          epoch: RequiredAgreementSignals.epoch,
        ),
      );
      await tester.idle();
      expect(
        container.read(requiredAgreementGateProvider),
        isNot(isA<MemberGateMember>()),
        reason: 'the gate closed before any frame',
      );
      expect(
        BranchLinkService.instance.isHandlerReady,
        isTrue,
        reason: 'the readiness report is one frame late',
      );
      BranchLinkService.instance.hold(
        'https://applink.picnic.fan/vote/detail/33534',
      );
      await frames(tester);

      expect(terms(), findsOneWidget);
      expect(
        votePages(),
        isEmpty,
        reason: 'the link is not opened behind the consent screen',
      );

      await agreeToBoth(tester);

      expect(find.text('portal $_a'), findsOneWidget);
      expect(votePages(), hasLength(1));
      await stop(tester);
    },
  );

  /// 앱을 시작하고, 실제 백그라운드 작업이 알림 플러그인에 넘긴 탭 핸들러를 돌려준다.
  ///
  /// 실제 앱의 초기화(AppInitializer.initializeApp)는 Navigator 가 만들어진 뒤
  /// 백그라운드 작업을 시작하고, 그 작업이 알림 탭 핸들러를 만들어 알림 플러그인에
  /// 넘긴다. 테스트는 그 작업이 부르는 기기 기능만 바꾼다. 회원 확인 화면은 확인하는
  /// 동안 시작 화면의 Navigator 를 없애고, 확인 뒤에 새로 만든다.
  ///
  /// [atStart] 는 초기화가 끝나기 전, 포털의 첫 프레임 전에 부른다(알림을 눌러 앱을
  /// 시작한 경우).
  Future<
    ({void Function(RemoteMessage) remote, void Function(String) local})
  >
  startWithTapHandlers(
    WidgetTester tester, {
    void Function(void Function(String) local)? atStart,
  }) async {
    tester.view.physicalSize = const Size(393 * 3, 892 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    late void Function(RemoteMessage) remote;
    late void Function(String) local;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => App(
            startupAttempt: ({required retry}) async {
              // 실제 앱과 같다. Navigator 가 만들어진 뒤에 백그라운드 작업을 시작한다.
              await Future<void>.delayed(Duration.zero);
              final given = Completer<void>();
              AppInitializer.startBackgroundTasks(
                ref,
                operations: BackgroundTaskOperations(
                  preloadProducts: (_) {},
                  syncBadge: () {},
                  initializePush:
                      ({required onNotificationTap, required onActionUrlTap}) {
                        remote = onNotificationTap;
                        local = onActionUrlTap;
                        given.complete();
                      },
                ),
              );
              await given.future;
              atStart?.call(local);
            },
            portalBuilder: (_) => _Portal(builds),
          ),
        ),
      ),
    );
    await frames(tester);
    return (remote: remote, local: local);
  }

  testWidgets(
    'App opens a notification tap of a confirmed member after the member check built the navigator again',
    (tester) async {
      _agree(_a);
      final taps = await startWithTapHandlers(tester);
      expect(find.text('portal $_a'), findsOneWidget);

      taps.remote(
        const RemoteMessage(
          data: {'action_url': 'https://applink.picnic.fan/vote/detail/33536'},
        ),
      );
      await frames(tester);

      expect(votePages(), hasLength(1));
      await stop(tester);
    },
  );

  testWidgets(
    'App holds a notification tap that started the app and opens it once after the member check',
    (tester) async {
      _agree(_a);
      // 회원 확인의 답을 붙잡는다. 탭은 확인이 끝나기 전에 처리된다.
      final held = Completer<int?>();
      tableGates[agreementStatusRpcKey] = (_) => held.future;
      await startWithTapHandlers(
        tester,
        atStart: (local) =>
            local('https://applink.picnic.fan/vote/detail/33537'),
      );
      expect(portal(), findsNothing, reason: 'the member check is outstanding');
      expect(votePages(), isEmpty);

      held.complete(null);
      await frames(tester);

      expect(find.text('portal $_a'), findsOneWidget);
      expect(votePages(), hasLength(1));
      await stop(tester);
    },
  );

  testWidgets(
    'App keeps a platform route off the navigator while the Portal is not shown',
    (tester) async {
      await start(tester);
      expect(terms(), findsOneWidget);
      // 네트워크 오류 화면이다. 동의 확인은 꺼지고 앱 내비게이터가 그 화면을 보여 준다.
      container
          .read(appInitializationProvider.notifier)
          .updateState(hasNetwork: false);
      await frames(tester, 3);
      expect(terms(), findsNothing);
      expect(navigatorKey.currentState!.canPop(), isFalse);

      // Android 는 실행 중인 앱에 링크 인텐트가 오면 그 경로를 이렇게 넘긴다.
      await tester.binding.handlePushRoute('/purchase');

      expect(
        navigatorKey.currentState!.canPop(),
        isFalse,
        reason: 'no member route on top of the error screen',
      );
      await stop(tester);
    },
  );

  /// 플랫폼이 준 최초 경로. Android 는 앱을 연 인텐트의 문자열 extra `route` 를
  /// 그대로 준다. 링크로 열면 전체 URL 을 주며, 그것은 등록된 화면의 이름이 아니다
  /// (picnic_lib 의 app_builder_initial_route_test.dart).
  void launchedWith(WidgetTester tester, String route) {
    tester.binding.platformDispatcher.defaultRouteNameTestValue = route;
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
  }

  testWidgets(
    'App does not build the route the platform gives at launch, for an account without consent',
    (tester) async {
      launchedWith(tester, '/purchase');
      tester.view.physicalSize = const Size(393 * 3, 892 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: App(
            // 시작이 끝나지 않았다. 시작 화면만 보인다.
            startupAttempt: ({required retry}) => Completer<void>().future,
            portalBuilder: (_) => _Portal(builds),
          ),
        ),
      );
      await tester.pump();

      expect(
        navigatorKey.currentState!.canPop(),
        isFalse,
        reason: 'no member route on top of the start screen',
      );
      await stop(tester);
    },
  );

  testWidgets(
    'App does not build the route the platform gave at launch when the navigator is built again after consent',
    (tester) async {
      launchedWith(tester, '/purchase');
      await start(tester);
      expect(terms(), findsOneWidget);
      await agreeToBoth(tester);
      expect(find.text('portal $_a'), findsOneWidget);

      // 동의가 저장됐다는 안내 창은 떠 있을 수 있다. 구매 화면은 없어야 한다.
      expect(
        find.byType(PurchaseScreen, skipOffstage: false),
        findsNothing,
        reason: 'the launch route is not replayed when the gate opens',
      );
      await stop(tester);
    },
  );

  testWidgets(
    'App keeps a platform route off the navigator while a confirmed member sees the network error screen',
    (tester) async {
      _agree(_a);
      await start(tester);
      expect(find.text('portal $_a'), findsOneWidget);
      // 확인된 회원이다. 회원 확인만으로는 이 경로를 막지 못한다. 포털이 아닌 화면
      // (네트워크 오류)이 보이는 동안에는 포털 여부로 막는다.
      container
          .read(appInitializationProvider.notifier)
          .updateState(hasNetwork: false);
      await frames(tester, 3);
      expect(portal(), findsNothing);
      expect(
        container.read(requiredAgreementGateProvider),
        isA<MemberGateMember>(),
      );
      expect(navigatorKey.currentState!.canPop(), isFalse);

      await tester.binding.handlePushRoute('/purchase');

      expect(
        navigatorKey.currentState!.canPop(),
        isFalse,
        reason: 'no member route on top of the error screen',
      );
      await stop(tester);
    },
  );

  testWidgets(
    'App still hands a platform route to the navigator while the Portal is shown',
    (tester) async {
      await supabase.auth.signOut(scope: SignOutScope.local);
      await start(tester);
      expect(find.text('portal none'), findsOneWidget);

      await tester.binding.handlePushRoute('/purchase');

      expect(navigatorKey.currentState!.canPop(), isTrue);
      // 올라간 경로를 그리기 전에 끝낸다.
      await stop(tester);
    },
  );

  testWidgets(
    'App keeps the page and the navigator of a confirmed member across a return from background',
    (tester) async {
      _agree(_a);
      await start(tester);
      container
          .read(navigationInfoProvider.notifier)
          .pushVotePageKeepScreen(const Text('vote detail 8'));
      await frames(tester, 3);
      expect(find.text('vote detail 8'), findsOneWidget);
      final navigator = navigatorKey.currentState;
      final portalBuilds = builds.length;
      final held = Completer<int?>();
      tableGates[agreementStatusRpcKey] = (_) => held.future;

      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await frames(tester, 5);

      expect(terms(), findsNothing);
      expect(find.text('vote detail 8'), findsOneWidget);
      expect(navigatorKey.currentState, same(navigator));
      expect(BranchLinkService.instance.isHandlerReady, isTrue);

      held.complete(null);
      await frames(tester);
      expect(find.text('vote detail 8'), findsOneWidget);
      expect(navigatorKey.currentState, same(navigator));
      expect(
        builds.skip(portalBuilds).where((id) => id != _a),
        isEmpty,
        reason: 'the Portal was never built for anyone else or without a member',
      );
      await stop(tester);
    },
  );

  testWidgets(
    'App returns to the page the member was on after consent, without resending anything',
    (tester) async {
      _agree(_a);
      await start(tester);
      container
          .read(navigationInfoProvider.notifier)
          .pushVotePageKeepScreen(const Text('vote detail 7'));
      await frames(tester, 3);
      expect(find.text('vote detail 7'), findsOneWidget);

      // 서버가 더는 동의를 확인하지 않는다. 앱이 백그라운드에서 돌아오면 다시 묻는다.
      mockRequiredAgreements.clear();
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await frames(tester);
      expect(terms(), findsOneWidget);
      expect(find.text('vote detail 7'), findsNothing);
      expect(navigatorKey.currentState, isNull, reason: 'no member routes');
      final writesBefore = capturedMockWrites.length;

      await agreeToBoth(tester);

      expect(find.text('vote detail 7'), findsOneWidget);
      // 상태 RPC 는 POST 로 보내지만 읽기다. 쓰기에서는 빼고, 저장 뒤의 독립된
      // 다시 읽기로는 따로 확인한다.
      final after = [
        for (final r in capturedMockWrites.skip(writesBefore))
          r.url.path.split('/rest/v1/').last,
      ];
      expect(
        after.where((p) => p != agreementStatusRpcKey).toList(),
        [submitAgreementRpcKey],
        reason: 'only the consent is written; nothing is replayed',
      );
      expect(
        after
            .skipWhile((p) => p != submitAgreementRpcKey)
            .skip(1)
            .contains(agreementStatusRpcKey),
        isTrue,
        reason: 'the consent is read back independently after the submit',
      );
      await stop(tester);
    },
  );
}
