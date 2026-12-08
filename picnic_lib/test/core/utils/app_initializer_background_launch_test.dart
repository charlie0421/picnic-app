// AppInitializer.initializeApp 이 시작하는 백그라운드 작업과 알림 탭 핸들러.
//
// 알림 탭 핸들러는 "앱이 살아 있는가" 를 묻고, 아니면 탭을 버린다. PICNIC 앱이
// 초기화에 넘기는 context 는 시작 화면의 Navigator 이고, 회원 확인 화면은 확인하는
// 동안 그 Navigator 를 없앤다(PICNIC-3353). 핸들러가 그 context 를 보면 그 뒤의
// 알림 탭이 모두 버려진다. 핸들러는 ref 만 쓰므로 ref 의 주인이 살아 있는지만 본다.
//
// 테스트를 돌리는 컴퓨터는 모바일이 아니고 백그라운드 작업은 기기의 플러그인(상품
// 정보, 배지, 알림)을 부른다. 테스트는 그 플러그인 호출만 바꾼다. initializeApp,
// 작업을 시작하는 코드, 알림 탭 핸들러는 실제 것이다.

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/core/utils/app_initializer.dart';
import 'package:picnic_lib/presentation/pages/vote/vote_detail_page.dart';
import 'package:picnic_lib/presentation/providers/check_update_provider.dart';
import 'package:picnic_lib/presentation/providers/navigation_provider.dart';

import '../../helpers/mock_supabase.dart';
import '../../helpers/test_environment.dart';

typedef _TapHandlers = ({
  void Function(RemoteMessage) remote,
  void Function(String) local,
});

Map<String, dynamic> _voteRow(int id) {
  final now = DateTime.now().toUtc();
  return {
    'id': id,
    'title': {'ko': '테스트 투표', 'en': 'Test Vote'},
    'vote_category': 'birthday',
    'main_image': null,
    'wait_image': null,
    'result_image': null,
    'vote_content': null,
    'vote_item': <Map<String, dynamic>>[],
    'created_at': now.toIso8601String(),
    'visible_at': now.subtract(const Duration(days: 2)).toIso8601String(),
    'start_at': now.subtract(const Duration(days: 1)).toIso8601String(),
    'stop_at': now.add(const Duration(days: 7)).toIso8601String(),
    'is_ended': false,
    'is_upcoming': false,
    'is_partnership': false,
    'partner': null,
    'reward': null,
  };
}

void main() {
  final checksPass = StartupCheckOperations(
    checkNetwork: () async => true,
    checkUpdate: ({required forceRefresh}) async => const UpdateInfo(
      status: UpdateStatus.upToDate,
      currentVersion: '1.0.0',
      latestVersion: '1.0.0',
      forceVersion: '1.0.0',
    ),
    checkBan: () async => false,
  );

  // DeepLinkHandler 는 2초 안에 같은 링크가 다시 오면 버린다. 그 기록은 테스트 사이에
  // 남으므로 테스트마다 다른 링크를 쓴다.
  const ownerGivesLiveness = 335301;
  const ownerGivesNothing = 335302;
  const ownerUnmountedRemote = 335303;
  const ownerUnmountedLocal = 335304;
  String link(int voteId) => 'https://applink.picnic.fan/vote/detail/$voteId';

  late ProviderContainer container;

  setUp(() {
    initTestColors();
    setupMockSupabase({
      'vote': [
        for (final id in [
          ownerGivesLiveness,
          ownerGivesNothing,
          ownerUnmountedRemote,
          ownerUnmountedLocal,
        ])
          _voteRow(id),
      ],
    });
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
    AppInitializer.resetSupabaseAuthListenerForTest();
    tearDownMockSupabase();
  });

  /// 알림 탭이 연 투표. 아무것도 열지 않았으면 null.
  int? openedVote() {
    final stack = container.read(navigationInfoProvider).voteNavigationStack;
    if (stack == null || stack.isEmpty) return null;
    final top = stack.peek();
    return top is VoteDetailPage ? top.voteId : null;
  }

  /// 실제 initializeApp 을 돌리고, 백그라운드 작업이 알림 플러그인에 넘긴 실제
  /// 핸들러를 돌려준다.
  ///
  /// [startScreen] 은 앱이 시작 화면에서 잡는 Navigator 의 자리이다. 회원 확인이
  /// 이것을 없앤다. [isActive] 는 PICNIC 앱이 initializeApp 에 넘기는 인자이다.
  Future<_TapHandlers> start(
    WidgetTester tester, {
    required ValueNotifier<bool> startScreen,
    bool Function()? isActive,
  }) async {
    late WidgetRef ref;
    late BuildContext startContext;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Consumer(
            builder: (context, widgetRef, _) {
              ref = widgetRef;
              return ValueListenableBuilder<bool>(
                valueListenable: startScreen,
                builder: (_, shown, _) => shown
                    ? Builder(
                        builder: (context) {
                          startContext = context;
                          return const SizedBox.shrink();
                        },
                      )
                    : const SizedBox.shrink(),
              );
            },
          ),
        ),
      ),
    );

    _TapHandlers? handlers;
    await AppInitializer.initializeApp(
      startContext,
      ref,
      isActive: isActive,
      isMobilePlatform: () => true,
      startupCheckOperations: checksPass,
      backgroundTaskOperations: BackgroundTaskOperations(
        preloadProducts: (_) {},
        syncBadge: () {},
        initializePush:
            ({required onNotificationTap, required onActionUrlTap}) {
              handlers = (remote: onNotificationTap, local: onActionUrlTap);
            },
      ),
    );
    await tester.pump();
    expect(
      handlers,
      isNotNull,
      reason: 'the background tasks gave the tap handlers to the push plugin',
    );

    startScreen.value = false;
    await tester.pump();
    expect(
      startContext.mounted,
      isFalse,
      reason: 'the member check removed the navigator of the start screen',
    );
    return handlers!;
  }

  /// 탭은 다음 프레임 뒤에 처리된다. 그 프레임과 링크가 읽는 요청을 지나간다.
  Future<void> framesAfterTap(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  testWidgets(
    'a notification tap opens its link after the context given to initializeApp is unmounted',
    (tester) async {
      final startScreen = ValueNotifier<bool>(true);
      addTearDown(startScreen.dispose);
      final taps = await start(
        tester,
        startScreen: startScreen,
        isActive: () => true,
      );

      taps.remote(
        RemoteMessage(data: {'action_url': link(ownerGivesLiveness)}),
      );
      await framesAfterTap(tester);

      expect(openedVote(), ownerGivesLiveness);
    },
  );

  testWidgets(
    'a notification tap opens its link after that context is unmounted when the caller gave no liveness',
    (tester) async {
      final startScreen = ValueNotifier<bool>(true);
      addTearDown(startScreen.dispose);
      final taps = await start(tester, startScreen: startScreen);

      taps.local(link(ownerGivesNothing));
      await framesAfterTap(tester);

      expect(
        openedVote(),
        ownerGivesNothing,
        reason:
            'the handlers use the ref only; the owner of the ref is mounted',
      );
    },
  );

  testWidgets(
    'a notification tap does nothing after the owner of the ref is unmounted',
    (tester) async {
      final startScreen = ValueNotifier<bool>(true);
      addTearDown(startScreen.dispose);
      final taps = await start(
        tester,
        startScreen: startScreen,
        isActive: () => true,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      for (var i = 0; i < 20 && tester.binding.hasScheduledFrame; i++) {
        await tester.pump();
      }
      expect(
        tester.binding.hasScheduledFrame,
        isFalse,
        reason: 'precondition: nothing waits for a frame',
      );

      taps.remote(
        RemoteMessage(data: {'action_url': link(ownerUnmountedRemote)}),
      );
      taps.local(link(ownerUnmountedLocal));

      // 살아 있는 앱의 탭은 다음 프레임을 요청하고 그 프레임에서 ref 로 링크를 연다.
      // 주인이 없는 ref 를 쓰면 오류가 난다. 버린 탭은 프레임을 요청하지 않는다.
      expect(
        tester.binding.hasScheduledFrame,
        isFalse,
        reason: 'a dropped tap asks for no frame and never uses the ref',
      );
      await framesAfterTap(tester);
      expect(openedVote(), isNull);
    },
  );
}
