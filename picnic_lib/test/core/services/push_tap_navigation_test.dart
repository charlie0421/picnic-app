import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
// ignore: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/core/services/branch_link_service.dart';
import 'package:picnic_lib/core/services/push_token_service.dart';
import 'package:picnic_lib/core/utils/app_initializer.dart';
import 'package:picnic_lib/presentation/pages/vote/vote_detail_page.dart';
import 'package:picnic_lib/presentation/providers/navigation_provider.dart';
import 'package:picnic_lib/presentation/providers/required_agreement_gate_provider.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SignOutScope;
import 'package:visibility_detector/visibility_detector.dart';

import '../../helpers/ignore_image_errors.dart';
import '../../helpers/mock_supabase.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_environment.dart';

/// End-to-end coverage for PICNIC-2693: a tapped vote-progress push must reach
/// the vote detail page through the real wiring - the coordinator's opened
/// message stream, [PushTokenService]'s tap dispatch and the
/// [AppInitializer] handler that performs the deep link.
///
/// Nothing here calls a debug tap handler: the only test-owned pieces are the
/// Firebase message sources (Messaging has no platform in a widget test), the
/// mocked Firebase core app, and
/// the launch-details reader (no platform plugin).

Map<String, dynamic> _voteRow({int id = 1}) {
  final now = DateTime.now().toUtc();
  return {
    'id': id,
    'title': {'ko': '테스트 투표', 'en': 'Test Vote'},
    'vote_category': 'birthday',
    'main_image': null,
    'wait_image': null,
    'result_image': null,
    'vote_content': null,
    'vote_item': [_voteItemRow(voteId: id)],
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

Map<String, dynamic> _voteItemRow({int voteId = 1}) => {
      'id': 1,
      'vote_id': voteId,
      'vote_total': 5000,
      'artist': {
        'id': 10,
        'name': {'ko': '지민', 'en': 'Jimin'},
        'image': null,
        'artist_group': {
          'id': 1,
          'name': {'ko': 'BTS', 'en': 'BTS'},
          'image': null,
        },
      },
      'artist_group': null,
    };

/// Runs the production push initialization the way `AppInitializer` does, then
/// renders whatever the navigation stack currently points at.
class _PushHarness extends ConsumerStatefulWidget {
  const _PushHarness();

  @override
  ConsumerState<_PushHarness> createState() => _PushHarnessState();
}

class _PushHarnessState extends ConsumerState<_PushHarness> {
  @override
  void initState() {
    super.initState();
    unawaited(
      PushTokenService.initialize(
        onNotificationTap: AppInitializer.buildPushTapHandler(ref, () => true),
        onActionUrlTap:
            AppInitializer.buildActionUrlTapHandler(ref, () => true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stack = ref.watch(navigationInfoProvider).voteNavigationStack;
    if (stack == null || stack.isEmpty) return const SizedBox.shrink();
    return stack.peek();
  }
}

/// Names the top of the stack without building it, for the frame-scheduling
/// test where a real page would keep frames scheduled forever.
class _StackTopProbe extends ConsumerWidget {
  const _StackTopProbe();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stack = ref.watch(navigationInfoProvider).voteNavigationStack;
    final name = stack == null || stack.isEmpty
        ? 'empty'
        : stack.peek().runtimeType.toString();
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text(name),
    );
  }
}

class _ProbeHarness extends ConsumerStatefulWidget {
  const _ProbeHarness();

  @override
  ConsumerState<_ProbeHarness> createState() => _ProbeHarnessState();
}

class _ProbeHarnessState extends ConsumerState<_ProbeHarness> {
  @override
  void initState() {
    super.initState();
    unawaited(
      PushTokenService.initialize(
        onNotificationTap: AppInitializer.buildPushTapHandler(ref, () => true),
        onActionUrlTap:
            AppInitializer.buildActionUrlTapHandler(ref, () => true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => const _StackTopProbe();
}

/// The real plugin channel. Faking the platform here - and nothing above it -
/// keeps `_initializeLocalNotifications`, the plugin's own dispatch and
/// `_readLaunchPayload` in the path under test.
const MethodChannel _localNotificationsChannel =
    MethodChannel('dexterous.com/flutter/local_notifications');

/// Payload shape the plugin's Android channel mapper expects.
Map<String, dynamic> _launchedBy(String actionUrl) => <String, dynamic>{
      'notificationLaunchedApp': true,
      'notificationResponse': <String, dynamic>{
        'notificationId': 1,
        'actionId': null,
        'input': null,
        'notificationResponseType': 0,
        'payload': 'action_url: $actionUrl',
      },
    };

/// Delivers a notification tap the way the platform does, into the handler
/// the production `_initializeLocalNotifications` registered.
Future<void> _tapLocalNotification(String actionUrl) {
  return TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .handlePlatformMessage(
    _localNotificationsChannel.name,
    const StandardMethodCodec().encodeMethodCall(
      MethodCall('didReceiveNotificationResponse', <String, dynamic>{
        'notificationId': 1,
        'actionId': null,
        'input': null,
        'notificationResponseType': 0,
        'payload': 'action_url: $actionUrl',
      }),
    ),
    (_) {},
  );
}

void main() {
  late void Function() restoreImages;
  late Map<String, dynamic> launchDetails;

  // Push setup waits for the default Firebase app, as on device after
  // `MainInitializer`. The app is mocked; Messaging is still replaced by the
  // message sources below.
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseCoreMocks();
  setUpAll(Firebase.initializeApp);

  setUp(() {
    initTestColors();
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    setupMockSupabase({
      'vote': [
        _voteRow(),
        _voteRow(id: 2693),
        _voteRow(id: 2694),
        _voteRow(id: 2695),
      ],
      'vote_item': [
        _voteItemRow(),
        _voteItemRow(voteId: 2693),
        _voteItemRow(voteId: 2694),
        _voteItemRow(voteId: 2695),
      ],
    });
    restoreImages = suppressImageErrors();
    // Widget tests never run plugin registration, so the platform instance
    // the plugin resolves to has to be installed by hand. This is the real
    // Android implementation talking to the faked channel below.
    FlutterLocalNotificationsPlatform.instance =
        AndroidFlutterLocalNotificationsPlugin();
    launchDetails = <String, dynamic>{'notificationLaunchedApp': false};
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_localNotificationsChannel, (call) async {
      switch (call.method) {
        case 'getNotificationAppLaunchDetails':
          return launchDetails;
        case 'initialize':
          return true;
        default:
          return null;
      }
    });
  });

  tearDown(() async {
    restoreImages();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_localNotificationsChannel, null);
    await PushTokenService.debugResetForTest();
    tearDownMockSupabase();
  });

  RemoteMessage voteTap(int voteId) => RemoteMessage(
        data: {
          'type': 'vote_progress',
          'vote_id': '$voteId',
          'action_url': 'https://applink.picnic.fan/vote/detail/$voteId',
        },
      );

  testWidgets(
    'a push tapped while the app is idle requests the frame that navigates',
    (tester) async {
      final opened = StreamController<Object>.broadcast();
      addTearDown(opened.close);
      PushTokenService.debugUseMessageSources(
        PushMessageSources(
          tokenRefreshes: const Stream.empty(),
          foregroundMessages: const Stream.empty(),
          openedMessages: opened.stream,
          getInitialMessage: () async => null,
        ),
      );

      await tester.pumpWidget(
        const ProviderScope(child: _ProbeHarness()),
      );
      for (var i = 0; i < 20 && tester.binding.hasScheduledFrame; i++) {
        await tester.pump();
      }
      expect(
        tester.binding.hasScheduledFrame,
        isFalse,
        reason: 'precondition: the app has gone idle',
      );

      opened.add(voteTap(2693));
      await tester.pump();

      expect(
        tester.binding.hasScheduledFrame,
        isTrue,
        reason: 'the tap must request the frame that performs the navigation; '
            'addPostFrameCallback alone never schedules one',
      );

      // Two frames: the requested one performs the deep link, the next one
      // rebuilds the probe from the new stack.
      await tester.pump();
      await tester.pump();
      expect(find.text('VoteDetailPage'), findsOneWidget);
    },
  );

  testWidgets(
    'a push tapped from a terminated app renders the vote detail page',
    (tester) async {
      PushTokenService.debugUseMessageSources(
        PushMessageSources(
          tokenRefreshes: const Stream.empty(),
          foregroundMessages: const Stream.empty(),
          openedMessages: const Stream.empty(),
          getInitialMessage: () async => voteTap(1),  // distinct from the idle test
        ),
      );

      await pumpWidgetAndIgnoreErrors(
        tester,
        buildTestApp(
          const _PushHarness(),
          // The real notifier: MockNavigationInfo stubs out the stack rebuild
          // this test is about.
          overrideNavigation: false,
        ),
      );
      // Pump only the frames the app itself asks for. A dispatch that never
      // requests a frame therefore never gets one, exactly as on device.
      var pumps = 0;
      while (tester.binding.hasScheduledFrame && pumps < 60) {
        await tester.pump(const Duration(milliseconds: 16));
        pumps++;
      }
      drainExpectedImageErrors(tester);

      expect(
        find.byType(VoteDetailPage),
        findsOneWidget,
        reason: 'the launch notification must land on the detail page',
      );
    },
  );

  testWidgets(
    'a local notification that launched the app renders the vote detail page',
    (tester) async {
      // No Dart seam: the production `_readLaunchPayload` calls the real
      // plugin, which asks the (faked) platform for the launch details.
      launchDetails =
          _launchedBy('https://applink.picnic.fan/vote/detail/2694');
      PushTokenService.debugUseMessageSources(
        const PushMessageSources(
          tokenRefreshes: Stream.empty(),
          foregroundMessages: Stream.empty(),
          openedMessages: Stream.empty(),
        ),
      );

      await pumpWidgetAndIgnoreErrors(
        tester,
        buildTestApp(const _PushHarness(), overrideNavigation: false),
      );
      var pumps = 0;
      while (tester.binding.hasScheduledFrame && pumps < 60) {
        await tester.pump(const Duration(milliseconds: 16));
        pumps++;
      }
      drainExpectedImageErrors(tester);

      expect(
        find.byType(VoteDetailPage),
        findsOneWidget,
        reason: 'a local cold-launch tap must reach the detail page',
      );
    },
  );

  testWidgets(
    'a local notification tapped in the foreground renders the detail page',
    (tester) async {
      PushTokenService.debugUseMessageSources(
        const PushMessageSources(
          tokenRefreshes: Stream.empty(),
          foregroundMessages: Stream.empty(),
          openedMessages: Stream.empty(),
        ),
      );

      await pumpWidgetAndIgnoreErrors(
        tester,
        buildTestApp(const _PushHarness(), overrideNavigation: false),
      );
      var pumps = 0;
      while (tester.binding.hasScheduledFrame && pumps < 60) {
        await tester.pump(const Duration(milliseconds: 16));
        pumps++;
      }
      expect(
        find.byType(VoteDetailPage),
        findsNothing,
        reason: 'precondition: nothing has navigated yet',
      );

      // The platform reports the tap through the handler the production
      // `_initializeLocalNotifications` registered with the plugin.
      await _tapLocalNotification(
        'https://applink.picnic.fan/vote/detail/2695',
      );
      pumps = 0;
      while (tester.binding.hasScheduledFrame && pumps < 60) {
        await tester.pump(const Duration(milliseconds: 16));
        pumps++;
      }
      drainExpectedImageErrors(tester);

      expect(find.byType(VoteDetailPage), findsOneWidget);
    },
  );

  // PICNIC-3353: 로그인했지만 회원으로 확인되지 않은 계정의 알림 탭은 바로 열지 않는다.
  // 링크 대기 줄에 세워, 같은 계정이 확인된 뒤 앱이 준비됐다고 알릴 때 한 번 연다.
  group('with the required agreement enforced', () {
    const account = '00000000-0000-4000-8000-00000000000a';

    setUp(() async {
      // 동의 기록이 없는 로그인 계정.
      await setupMockSupabaseWithAuth({
        'vote': [_voteRow(id: 3353)],
        'vote_item': [_voteItemRow(voteId: 3353)],
        'qna_threads': <Map<String, dynamic>>[],
      }, userId: account);
      RequiredAgreementPolicy.enforced = true;
    });

    tearDown(() => RequiredAgreementPolicy.enforced = false);

    testWidgets(
      'a push tapped by an account without consent waits in the link queue',
      (tester) async {
        final handed = <String>[];
        final owner = BranchLinkService.instance.attachHandler(
          (url) async => handed.add(url),
        );
        addTearDown(() => BranchLinkService.instance.detachHandler(owner));
        final opened = StreamController<Object>.broadcast();
        addTearDown(opened.close);
        PushTokenService.debugUseMessageSources(
          PushMessageSources(
            tokenRefreshes: const Stream.empty(),
            foregroundMessages: const Stream.empty(),
            openedMessages: opened.stream,
            getInitialMessage: () async => null,
          ),
        );
        await tester.pumpWidget(const ProviderScope(child: _ProbeHarness()));
        for (var i = 0; i < 20 && tester.binding.hasScheduledFrame; i++) {
          await tester.pump();
        }

        final before = tester.widget<Text>(find.byType(Text)).data!;

        const voteLink = 'https://applink.picnic.fan/vote/detail/3353';
        const qnaLink = 'https://applink.picnic.fan/qna/42';
        opened.add(voteTap(3353));
        await tester.pump();
        await tester.pump();
        opened.add(RemoteMessage(data: const {'action_url': qnaLink}));
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 20));
        }

        expect(
          find.text('VoteDetailPage'),
          findsNothing,
          reason: 'the tap must not put a page on the stack behind the gate',
        );
        expect(find.text(before), findsOneWidget);
        expect(
          [
            for (final u in capturedMockRequests)
              if (u.path.endsWith('/rest/v1/qna_threads')) u,
          ],
          isEmpty,
          reason: 'no member request before the account is confirmed',
        );
        expect(handed, isEmpty, reason: 'the app has not said it is ready');

        BranchLinkService.instance.setHandlerReady(owner, true);
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 20));
        }
        expect(handed, [voteLink, qnaLink]);
      },
    );

    // 탭은 다음 프레임 뒤에 처리된다. 그 사이에 로그인이 바뀌면 그 탭은 다음 사람의
    // 것이 아니다.
    group('a tap and the login that made it', () {
      const other = '00000000-0000-4000-8000-00000000000b';
      const voteLink = 'https://applink.picnic.fan/vote/detail/3353';
      late List<String> handed;
      late int owner;
      late StreamController<Object> opened;

      Future<void> startHarness(WidgetTester tester) async {
        handed = [];
        owner = BranchLinkService.instance.attachHandler(
          (url) async => handed.add(url),
        );
        addTearDown(() => BranchLinkService.instance.detachHandler(owner));
        opened = StreamController<Object>.broadcast();
        addTearDown(opened.close);
        PushTokenService.debugUseMessageSources(
          PushMessageSources(
            tokenRefreshes: const Stream.empty(),
            foregroundMessages: const Stream.empty(),
            openedMessages: opened.stream,
            getInitialMessage: () async => null,
          ),
        );
        await tester.pumpWidget(const ProviderScope(child: _ProbeHarness()));
        for (var i = 0; i < 20 && tester.binding.hasScheduledFrame; i++) {
          await tester.pump();
        }
      }

      /// 탭을 전달한다. 프레임은 그리지 않는다.
      Future<void> tapBeforeTheFrame(WidgetTester tester) async {
        opened.add(voteTap(3353));
        await tester.idle();
      }

      /// 프레임을 그린 뒤, 앱이 준비됐다고 알렸을 때 줄에서 나온 링크.
      Future<List<String>> handedWhenReady(WidgetTester tester) async {
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 20));
        }
        expect(find.text('VoteDetailPage'), findsNothing);
        BranchLinkService.instance.setHandlerReady(owner, true);
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 20));
        }
        return handed;
      }

      testWidgets(
        'another account signs in before the frame: the tap is dropped',
        (tester) async {
          await startHarness(tester);
          await tapBeforeTheFrame(tester);

          nextSignInUserId = other;
          await supabase.auth.signInWithPassword(
            email: 'b@test.com',
            password: 'x',
          );

          expect(await handedWhenReady(tester), isEmpty);
        },
      );

      testWidgets(
        'the same account logs out and signs in again before the frame: the tap is dropped',
        (tester) async {
          await startHarness(tester);
          await tapBeforeTheFrame(tester);

          await supabase.auth.signOut(scope: SignOutScope.local);
          await supabase.auth.signInWithPassword(
            email: 'a@test.com',
            password: 'x',
          );

          expect(await handedWhenReady(tester), isEmpty);
        },
      );

      testWidgets('the account logs out before the frame: the tap is dropped', (
        tester,
      ) async {
        await startHarness(tester);
        await tapBeforeTheFrame(tester);

        await supabase.auth.signOut(scope: SignOutScope.local);

        expect(await handedWhenReady(tester), isEmpty);
        expect(find.text('VoteDetailPage'), findsNothing);
      });

      testWidgets('a token refresh before the frame keeps the tap', (
        tester,
      ) async {
        await startHarness(tester);
        await tapBeforeTheFrame(tester);

        await supabase.auth.refreshSession();

        expect(await handedWhenReady(tester), [voteLink]);
      });

      testWidgets(
        'a tap made while nobody was signed in is kept for the account that signs in',
        (tester) async {
          // 줄에서 기다리는 링크와 같은 규칙이다(콜드 스타트: 링크가 세션 복원보다 먼저).
          await supabase.auth.signOut(scope: SignOutScope.local);
          await startHarness(tester);
          await tapBeforeTheFrame(tester);

          await supabase.auth.signInWithPassword(
            email: 'a@test.com',
            password: 'x',
          );

          expect(await handedWhenReady(tester), [voteLink]);
        },
      );
    });
  });
}
