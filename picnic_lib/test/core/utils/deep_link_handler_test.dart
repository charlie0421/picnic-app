import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/core/utils/deep_link_handler.dart';
import 'package:picnic_lib/enums.dart';
import 'package:picnic_lib/presentation/common/navigator_key.dart';
import 'package:picnic_lib/presentation/pages/my_page/notice_detail_page.dart';
import 'package:picnic_lib/presentation/pages/vote/vote_detail_achieve_page.dart';
import 'package:picnic_lib/presentation/pages/vote/vote_detail_page.dart';
import 'package:picnic_lib/presentation/providers/navigation_provider.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SignOutScope;

import '../../helpers/mock_supabase.dart';
import '../../helpers/test_environment.dart';

/// Stand-in for whatever the user was already looking at. Its survival proves
/// the deep link did not reset the portal stack back to the start screen.
class _OpenPage extends StatelessWidget {
  const _OpenPage();

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Records the routes pushed on the app navigator, without building them.
class _Pushes extends NavigatorObserver {
  _Pushes(this.routes);

  final List<Route<dynamic>> routes;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      routes.add(route);
}

/// PICNIC-2693: tapping a vote-progress push must land on the vote detail
/// page, not on the start screen.
void main() {
  late WidgetRef ref;

  setUpAll(initTestColors);

  Future<void> mountRef(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, widgetRef, _) {
            ref = widgetRef;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  /// Distinct per test so the 2s duplicate-deep-link guard never swallows one.
  var uniqueId = 1000;
  String voteDetailUrl() =>
      'https://applink.picnic.fan/vote/detail/${uniqueId++}';

  testWidgets('a vote detail deep link lands on the detail page immediately',
      (tester) async {
    await mountRef(tester);
    final notifier = ref.read(navigationInfoProvider.notifier);
    notifier.setCurrentPage(const _OpenPage());

    await DeepLinkHandler.handleDeepLink(ref, voteDetailUrl());

    final stack = ref.read(navigationInfoProvider).voteNavigationStack!;
    expect(
      stack.peek(),
      isA<VoteDetailPage>(),
      reason: 'the detail page must be on top before the next frame',
    );
  });

  testWidgets('a vote detail deep link keeps the pages already open',
      (tester) async {
    await mountRef(tester);
    final notifier = ref.read(navigationInfoProvider.notifier);
    notifier.setCurrentPage(const _OpenPage());

    await DeepLinkHandler.handleDeepLink(ref, voteDetailUrl());

    final stack = ref.read(navigationInfoProvider).voteNavigationStack!;
    expect(
      stack.items.whereType<_OpenPage>(),
      isNotEmpty,
      reason: 'switching to the start screen would discard the open page',
    );
  });

  testWidgets('an achieve deep link resolves to the achieve detail page',
      (tester) async {
    await mountRef(tester);

    await DeepLinkHandler.handleDeepLink(
      ref,
      '${voteDetailUrl()}?type=achieve',
    );

    final stack = ref.read(navigationInfoProvider).voteNavigationStack!;
    expect(stack.peek(), isA<VoteDetailAchievePage>());
  });

  testWidgets('a notice deep link still lands on the notice detail page',
      (tester) async {
    await mountRef(tester);
    final notifier = ref.read(navigationInfoProvider.notifier);
    notifier.setCurrentPage(const _OpenPage());

    await DeepLinkHandler.handleDeepLink(
      ref,
      'https://applink.picnic.fan/notice/${uniqueId++}',
    );

    final navigation = ref.read(navigationInfoProvider);
    expect(navigation.voteNavigationStack!.peek(), isA<NoticeDetailPage>());
    expect(
      navigation.voteNavigationStack!.items.whereType<_OpenPage>(),
      isNotEmpty,
    );
  });

  testWidgets('a vote deep link from another portal switches back to vote',
      (tester) async {
    await mountRef(tester);
    final notifier = ref.read(navigationInfoProvider.notifier);
    notifier.setPortal(PortalType.goongHap);

    await DeepLinkHandler.handleDeepLink(ref, voteDetailUrl());

    final navigation = ref.read(navigationInfoProvider);
    expect(navigation.portalType, PortalType.vote);
    expect(
      navigation.voteNavigationStack!.peek(),
      isA<VoteDetailPage>(),
      reason: 'the user must not be parked on the vote home page',
    );
  });

  testWidgets('a malformed vote detail deep link changes nothing',
      (tester) async {
    await mountRef(tester);
    final notifier = ref.read(navigationInfoProvider.notifier);
    notifier.setCurrentPage(const _OpenPage());
    final lengthBefore =
        ref.read(navigationInfoProvider).voteNavigationStack!.length;

    await DeepLinkHandler.handleDeepLink(
      ref,
      'https://applink.picnic.fan/vote/detail',
    );

    final stack = ref.read(navigationInfoProvider).voteNavigationStack!;
    expect(stack.length, lengthBefore);
    expect(stack.peek(), isA<_OpenPage>());
  });

  testWidgets('a negative voteId is rejected', (tester) async {
    await mountRef(tester);
    final notifier = ref.read(navigationInfoProvider.notifier);
    notifier.setCurrentPage(const _OpenPage());
    final lengthBefore =
        ref.read(navigationInfoProvider).voteNavigationStack!.length;

    await DeepLinkHandler.handleDeepLink(
      ref,
      'https://applink.picnic.fan/vote/detail/-1',
    );

    final stack = ref.read(navigationInfoProvider).voteNavigationStack!;
    expect(stack.length, lengthBefore);
    expect(stack.peek(), isA<_OpenPage>());
  });

  testWidgets('a zero voteId is rejected', (tester) async {
    await mountRef(tester);
    final notifier = ref.read(navigationInfoProvider.notifier);
    notifier.setCurrentPage(const _OpenPage());

    await DeepLinkHandler.handleDeepLink(
      ref,
      'https://applink.picnic.fan/vote/detail/0',
    );

    expect(
      ref.read(navigationInfoProvider).voteNavigationStack!.peek(),
      isA<_OpenPage>(),
    );
  });

  testWidgets('a negative achieve voteId is rejected', (tester) async {
    await mountRef(tester);
    final notifier = ref.read(navigationInfoProvider.notifier);
    notifier.setCurrentPage(const _OpenPage());

    await DeepLinkHandler.handleDeepLink(
      ref,
      'https://applink.picnic.fan/vote/detail/-7?type=achieve',
    );

    expect(
      ref.read(navigationInfoProvider).voteNavigationStack!.peek(),
      isA<_OpenPage>(),
    );
  });

  testWidgets('a non-numeric voteId is rejected', (tester) async {
    await mountRef(tester);
    final notifier = ref.read(navigationInfoProvider.notifier);
    notifier.setCurrentPage(const _OpenPage());

    await DeepLinkHandler.handleDeepLink(
      ref,
      'https://applink.picnic.fan/vote/detail/abc',
    );

    expect(
      ref.read(navigationInfoProvider).voteNavigationStack!.peek(),
      isA<_OpenPage>(),
    );
  });

  // PICNIC-3353: 문의는 계정의 것이다. 링크를 연 계정이 응답을 기다리는 사이 로그아웃
  // 하거나 다른 계정으로 바뀌면, 늦게 온 문의를 다음 사람의 화면에 올리지 않는다.
  group('a Q&A deep link and the account that opened it', () {
    const a = '00000000-0000-4000-8000-00000000000a';
    const b = '00000000-0000-4000-8000-00000000000b';
    late List<Route<dynamic>> pushed;

    setUp(() async {
      await setupMockSupabaseWithAuth({
        'qna_threads': [
          {
            'id': 42,
            'user_id': a,
            'title': 'question of A',
            'created_at': '2026-12-01T00:00:00.000Z',
            'updated_at': '2026-12-01T00:00:00.000Z',
            'status': 'RECEIVED',
          },
        ],
        'qna_messages': <Map<String, dynamic>>[],
      }, userId: a);
      pushed = [];
    });

    tearDown(tearDownMockSupabase);

    /// The app navigator and a ref. Returns the number of routes already on it.
    Future<int> mountNavigator(WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            navigatorKey: navigatorKey,
            navigatorObservers: [_Pushes(pushed)],
            home: Consumer(
              builder: (context, widgetRef, _) {
                ref = widgetRef;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      return pushed.length;
    }

    /// Ends the test before the pushed page is built.
    Future<void> unmount(WidgetTester tester) =>
        tester.pumpWidget(const SizedBox.shrink());

    String qnaUrl() => 'https://applink.picnic.fan/qna/42?t=${uniqueId++}';

    testWidgets('the same account: the answer opens the thread', (tester) async {
      final before = await mountNavigator(tester);

      await DeepLinkHandler.handleDeepLink(ref, qnaUrl());
      await tester.pump();

      expect(pushed.skip(before), hasLength(1));
      await unmount(tester);
    });

    testWidgets('logs out while the answer is outstanding: nothing opens', (
      tester,
    ) async {
      final before = await mountNavigator(tester);
      final held = Completer<int?>();
      tableGates['qna_threads'] = (_) => held.future;

      final handled = DeepLinkHandler.handleDeepLink(ref, qnaUrl());
      await tester.pump();
      await supabase.auth.signOut(scope: SignOutScope.local);
      held.complete(null);
      await handled;
      await tester.pump();

      expect(pushed.skip(before), isEmpty);
      await unmount(tester);
    });

    testWidgets(
      'another account signs in while the answer is outstanding: nothing opens',
      (tester) async {
        final before = await mountNavigator(tester);
        final held = Completer<int?>();
        tableGates['qna_threads'] = (_) => held.future;

        final handled = DeepLinkHandler.handleDeepLink(ref, qnaUrl());
        await tester.pump();
        nextSignInUserId = b;
        await supabase.auth.signInWithPassword(
          email: 'b@test.com',
          password: 'x',
        );
        held.complete(null);
        await handled;
        // 답이 온 때에 이미 다른 로그인이다. 다음 프레임을 기다리지 않고 끝낸다.
        // 다음 로그인의 하단 메뉴를 한 프레임도 숨기지 않는다.
        expect(ref.read(navigationInfoProvider).showBottomNavigation, isTrue);
        await tester.pump();

        expect(pushed.skip(before), isEmpty);
        await unmount(tester);
      },
    );

    // 계정 ID 만 비교하면 아래 세 경우를 같은 계정으로 본다. 로그인(세션)으로 비교한다.
    testWidgets(
      'logs out and signs in again while the answer is outstanding: nothing opens',
      (tester) async {
        final before = await mountNavigator(tester);
        final held = Completer<int?>();
        tableGates['qna_threads'] = (_) => held.future;

        final handled = DeepLinkHandler.handleDeepLink(ref, qnaUrl());
        await tester.pump();
        await supabase.auth.signOut(scope: SignOutScope.local);
        await supabase.auth.signInWithPassword(
          email: 'a@test.com',
          password: 'x',
        );
        held.complete(null);
        await handled;
        // 답이 온 때에 이미 다른 로그인이다. 다음 프레임을 기다리지 않고 끝낸다.
        // 다음 로그인의 하단 메뉴를 한 프레임도 숨기지 않는다.
        expect(ref.read(navigationInfoProvider).showBottomNavigation, isTrue);
        await tester.pump();

        expect(supabase.auth.currentUser?.id, a);
        expect(pushed.skip(before), isEmpty);
        await unmount(tester);
      },
    );

    testWidgets(
      'another account signs in and the first one comes back while the answer is outstanding: nothing opens',
      (tester) async {
        final before = await mountNavigator(tester);
        final held = Completer<int?>();
        tableGates['qna_threads'] = (_) => held.future;

        final handled = DeepLinkHandler.handleDeepLink(ref, qnaUrl());
        await tester.pump();
        nextSignInUserId = b;
        await supabase.auth.signInWithPassword(
          email: 'b@test.com',
          password: 'x',
        );
        nextSignInUserId = null;
        await supabase.auth.signInWithPassword(
          email: 'a@test.com',
          password: 'x',
        );
        held.complete(null);
        await handled;
        // 답이 온 때에 이미 다른 로그인이다. 다음 프레임을 기다리지 않고 끝낸다.
        // 다음 로그인의 하단 메뉴를 한 프레임도 숨기지 않는다.
        expect(ref.read(navigationInfoProvider).showBottomNavigation, isTrue);
        await tester.pump();

        expect(supabase.auth.currentUser?.id, a);
        expect(pushed.skip(before), isEmpty);
        await unmount(tester);
      },
    );

    testWidgets(
      'logs out and signs in again after the answer, before the frame: nothing opens',
      (tester) async {
        final before = await mountNavigator(tester);

        await DeepLinkHandler.handleDeepLink(ref, qnaUrl());
        await supabase.auth.signOut(scope: SignOutScope.local);
        await supabase.auth.signInWithPassword(
          email: 'a@test.com',
          password: 'x',
        );
        await tester.pump();

        expect(pushed.skip(before), isEmpty);
        expect(ref.read(navigationInfoProvider).showBottomNavigation, isTrue);
        await unmount(tester);
      },
    );

    testWidgets(
      'a token refresh while the answer is outstanding: the thread opens',
      (tester) async {
        final before = await mountNavigator(tester);
        final held = Completer<int?>();
        tableGates['qna_threads'] = (_) => held.future;

        final handled = DeepLinkHandler.handleDeepLink(ref, qnaUrl());
        await tester.pump();
        await supabase.auth.refreshSession();
        held.complete(null);
        await handled;
        await tester.pump();

        expect(pushed.skip(before), hasLength(1));
        await unmount(tester);
      },
    );

    testWidgets('logs out after the answer, before the frame: nothing opens', (
      tester,
    ) async {
      final before = await mountNavigator(tester);

      await DeepLinkHandler.handleDeepLink(ref, qnaUrl());
      await supabase.auth.signOut(scope: SignOutScope.local);
      await tester.pump();

      expect(pushed.skip(before), isEmpty);
      expect(
        ref.read(navigationInfoProvider).showBottomNavigation,
        isTrue,
        reason: 'the bottom navigation hidden for the push comes back',
      );
      await unmount(tester);
    });

    testWidgets(
      'the navigator goes away after the answer, before the frame: nothing opens',
      (tester) async {
        await mountNavigator(tester);

        await DeepLinkHandler.handleDeepLink(ref, qnaUrl());
        // 동의 확인이 닫히면 앱 내비게이터가 사라진다.
        await tester.pumpWidget(
          ProviderScope(
            child: Consumer(
              builder: (context, widgetRef, _) {
                ref = widgetRef;
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        await tester.pump();

        expect(tester.takeException(), isNull);
      },
    );
  });
}
