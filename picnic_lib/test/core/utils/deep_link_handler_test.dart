import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/core/services/auth/auth_owner.dart';
import 'package:picnic_lib/core/services/required_agreement_signal.dart';
import 'package:picnic_lib/core/utils/deep_link_handler.dart';
import 'package:picnic_lib/enums.dart';
import 'package:picnic_lib/presentation/common/navigator_key.dart';
import 'package:picnic_lib/presentation/pages/my_page/notice_detail_page.dart';
import 'package:picnic_lib/presentation/pages/vote/vote_detail_achieve_page.dart';
import 'package:picnic_lib/presentation/pages/vote/vote_detail_page.dart';
import 'package:picnic_lib/presentation/providers/navigation_provider.dart';
import 'package:picnic_lib/presentation/providers/required_agreement_gate_provider.dart';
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

    // 링크는 문의 전체(스레드 행, 메시지)를 읽은 뒤에만 화면을 연다. 읽기마다 링크를 연
    // 로그인의 토큰을 싣고, 앞 읽기를 기다리는 사이 로그인이 바뀌면 뒤 읽기를 보내지
    // 않는다.
    testWidgets(
      'the link reads the whole thread before the page opens, as the account that opened it',
      (tester) async {
        final before = await mountNavigator(tester);
        capturedMockRequestUsers.clear();

        await DeepLinkHandler.handleDeepLink(ref, qnaUrl());
        expect(
          [for (final r in capturedMockRequestUsers) (r.table, r.userId)],
          [('qna_threads', a), ('qna_messages', a)],
        );
        await tester.pump();

        expect(pushed.skip(before), hasLength(1));
        await unmount(tester);
      },
    );

    // 스레드 행만 읽고 화면을 열면, 뒤 읽기가 실패한 화면에 문의의 제목과 상태가 남는다.
    // 그 사이 로그아웃했으면 다음 사람이 그것을 본다.
    testWidgets(
      'logs out while the messages are outstanding and that read fails: nothing opens',
      (tester) async {
        final before = await mountNavigator(tester);
        final held = Completer<int?>();
        tableGates['qna_messages'] = (_) => held.future;
        capturedMockRequestUsers.clear();

        final handled = DeepLinkHandler.handleDeepLink(ref, qnaUrl());
        await tester.pump();
        await tester.pump();
        expect(
          pushed.skip(before),
          isEmpty,
          reason: 'no page before the whole thread is read',
        );
        expect(
          capturedMockRequestUsers.map((r) => r.table),
          ['qna_threads', 'qna_messages'],
          reason: 'precondition: the messages are outstanding',
        );
        await supabase.auth.signOut(scope: SignOutScope.local);
        held.complete(500);
        await handled;
        await tester.pump();

        expect(pushed.skip(before), isEmpty);
        await unmount(tester);
      },
    );

    // 인식한 문의 링크의 읽기가 실패하면 거기서 끝낸다. 정적 경로 처리로 넘기면 그
    // 처리가 회원 프로필 읽기를 시작한다.
    testWidgets(
      'the read of the thread fails: nothing opens and the link does not go on to the static routes',
      (tester) async {
        final before = await mountNavigator(tester);
        rawTableErrors['qna_threads'] = (status: 500, body: '{"message":"x"}');
        capturedMockRequestUsers.clear();

        await DeepLinkHandler.handleDeepLink(ref, qnaUrl());
        await tester.pump();
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 10));
        }

        expect(pushed.skip(before), isEmpty);
        expect(
          capturedMockRequestUsers.map((r) => r.table),
          ['qna_threads'],
          reason: 'no profile read is started for a failed Q&A link',
        );
        await unmount(tester);
      },
    );

    testWidgets(
      'another account signs in while the answer is outstanding: nothing of the link is read as that account',
      (tester) async {
        final before = await mountNavigator(tester);
        final held = Completer<int?>();
        tableGates['qna_threads'] = (_) => held.future;
        capturedMockRequestUsers.clear();

        final handled = DeepLinkHandler.handleDeepLink(ref, qnaUrl());
        await tester.pump();
        nextSignInUserId = b;
        await supabase.auth.signInWithPassword(
          email: 'b@test.com',
          password: 'x',
        );
        held.complete(null);
        await handled;
        await tester.pump();

        expect(pushed.skip(before), isEmpty);
        expect(
          [for (final r in capturedMockRequestUsers) (r.table, r.userId)],
          [('qna_threads', a)],
          reason: 'no later read goes out with the token of B',
        );
        await unmount(tester);
      },
    );

    /// A 가 수명이 [life] 인 토큰으로 다시 로그인한다. 그 뒤의 토큰은 한 시간짜리다.
    Future<String> signInWithShortToken(Duration life) async {
      mockTokenLife = life;
      await supabase.auth.signInWithPassword(email: 'a@test.com', password: 'x');
      mockTokenLife = const Duration(hours: 1);
      return supabase.auth.currentSession!.accessToken;
    }

    // 읽기에는 링크를 연 로그인의 토큰을 직접 싣는다. 직접 실은 토큰은 SDK 가 바꾸지
    // 않으므로, 만료가 가까우면 먼저 갱신한다.
    testWidgets(
      'the token of the account that opened the link is about to expire: it is refreshed first and the thread is read with the new token',
      (tester) async {
        final short = await signInWithShortToken(const Duration(seconds: 20));
        final before = await mountNavigator(tester);
        capturedMockRequestUsers.clear();

        await DeepLinkHandler.handleDeepLink(ref, qnaUrl());
        await tester.pump();

        expect(pushed.skip(before), hasLength(1));
        expect(
          [for (final r in capturedMockRequestUsers) (r.table, r.userId)],
          [('qna_threads', a), ('qna_messages', a)],
        );
        for (final read in capturedMockRequestUsers) {
          expect(read.authorization, isNot('Bearer $short'));
          expect(
            read.authorization,
            'Bearer ${supabase.auth.currentSession!.accessToken}',
          );
        }
        await unmount(tester);
      },
    );

    // SDK 의 여유(30초)보다 조금 더 남은 토큰. SDK 는 이 토큰을 갱신하지 않고 보낸다.
    // 링크도 갱신을 시작하지 않는다. 링크만 시작한 갱신의 응답이 늦게 오면, 그 사이
    // 로그인한 다른 계정의 세션을 SDK 가 그 응답으로 덮어쓴다.
    testWidgets(
      'the token of the account that opened the link has a little more life than the SDK margin: no refresh is started and the thread is read with that token',
      (tester) async {
        final token = await signInWithShortToken(const Duration(seconds: 35));
        final before = await mountNavigator(tester);
        var refreshes = 0;
        onMockTokenRefresh = () async {
          refreshes++;
          return 200;
        };
        capturedMockRequestUsers.clear();

        await DeepLinkHandler.handleDeepLink(ref, qnaUrl());
        await tester.pump();

        expect(refreshes, 0, reason: 'no refresh by the link');
        expect(pushed.skip(before), hasLength(1));
        expect(
          [
            for (final r in capturedMockRequestUsers)
              (r.table, r.userId, r.authorization),
          ],
          [
            ('qna_threads', a, 'Bearer $token'),
            ('qna_messages', a, 'Bearer $token'),
          ],
        );
        await unmount(tester);
      },
    );

    // 서버가 주는 토큰의 수명이 SDK 의 여유(30초)보다 짧으면, 갱신으로 받은 토큰도 SDK 가
    // 보내기 직전에 갱신을 다시 기다린다. 읽기는 그 토큰이 만료 전이면 보낸다(SDK 가
    // 스스로 보내는 요청과 같은 기준). 쓰기는 보내지 않는다.
    testWidgets(
      'the server gives tokens that live less than the SDK margin: the thread is read with the refreshed token while it is not past its end',
      (tester) async {
        mockTokenLife = const Duration(seconds: 10);
        await supabase.auth.signInWithPassword(
          email: 'a@test.com',
          password: 'x',
        );
        final short = supabase.auth.currentSession!.accessToken;
        mockTokenLife = const Duration(seconds: 12);
        mockDeclaredTokenLife = 12;
        final login = liveAuthLogin();
        final before = await mountNavigator(tester);
        capturedMockRequestUsers.clear();

        await DeepLinkHandler.handleDeepLink(ref, qnaUrl());
        await tester.pump();

        expect(
          isSameAuthLogin(liveAuthLogin(), login),
          isTrue,
          reason: 'precondition: the same login',
        );
        expect(
          [for (final r in capturedMockRequestUsers) (r.table, r.userId)],
          [('qna_threads', a), ('qna_messages', a)],
        );
        for (final read in capturedMockRequestUsers) {
          expect(read.authorization, isNot('Bearer $short'));
        }
        expect(pushed.skip(before), hasLength(1));
        // 올린 화면을 그리기 전에 끝낸다. 새 세션이 만든 0초 타이머를 지나간다.
        await unmount(tester);
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 10));
        }
      },
    );

    // 인증 서버만 잠시 답하지 않는다. 갱신하지 못한 토큰도 만료 전이면 SDK 는 그 토큰으로
    // 보낸다. 링크도 같은 로그인의 그 토큰으로 읽는다. 목적지를 버리지 않는다.
    testWidgets(
      'the token cannot be refreshed for a while and is not past its end: the thread is read with it and opens',
      (tester) async {
        final unrefreshed = await signInWithShortToken(
          const Duration(seconds: 28),
        );
        final before = await mountNavigator(tester);
        // 첫 갱신 요청부터 23초 동안 인증 서버가 답하지 않는다. 이 테스트의 시계로 SDK 의
        // 갱신은 22.4초 뒤에 실패로 끝난다(그때 토큰은 아직 만료 전이다).
        DateTime? downSince;
        var failures = 0;
        onMockTokenRefresh = () async {
          final since = downSince ??= clock.now();
          if (clock.now().difference(since) < const Duration(seconds: 23)) {
            failures++;
            return 503;
          }
          return 200;
        };
        capturedMockRequestUsers.clear();

        var ended = false;
        final handled = DeepLinkHandler.handleDeepLink(
          ref,
          qnaUrl(),
        ).whenComplete(() => ended = true);
        for (var i = 0; i < 200 && !ended; i++) {
          await tester.pump(const Duration(milliseconds: 500));
        }
        await handled;
        // 화면은 링크가 끝난 프레임의 끝에 올라간다. 올린 화면을 그리지 않도록, 아직
        // 올라가지 않았을 때만 한 프레임을 더 보낸다.
        if (pushed.skip(before).isEmpty) await tester.pump();

        expect(failures, greaterThan(1), reason: 'the refresh failed');
        expect(
          [for (final r in capturedMockRequestUsers) (r.table, r.userId)],
          [('qna_threads', a), ('qna_messages', a)],
        );
        expect(
          capturedMockRequestUsers.first.authorization,
          'Bearer $unrefreshed',
          reason: 'the first read goes out with the token that was not refreshed',
        );
        expect(pushed.skip(before), hasLength(1));
        // 올린 화면을 그리기 전에 끝낸다. 새 세션이 만든 0초 타이머를 지나간다.
        await unmount(tester);
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 10));
        }
      },
    );

    // 시계가 서버보다 앞선 기기에서는 서버가 방금 준 토큰도 기기의 시계로는 만료가
    // 가깝다. SDK 는 그런 기기에서 요청마다 갱신하고 그 토큰으로 보내며, 서버는 자기
    // 시계로 받아들인다. 링크도 갱신한 토큰으로 읽는다.
    testWidgets(
      'the clock of the device runs ahead of the server: the refreshed token looks close to its end and the thread is still read with it',
      (tester) async {
        // 기기의 시계로는 10초 남짓 남은 토큰이다. 서버가 적은 수명은 한 시간이다.
        final short = await signInWithShortToken(const Duration(seconds: 10));
        mockTokenLife = const Duration(seconds: 12);
        final before = await mountNavigator(tester);
        capturedMockRequestUsers.clear();

        await DeepLinkHandler.handleDeepLink(ref, qnaUrl());
        await tester.pump();

        expect(pushed.skip(before), hasLength(1));
        final read = capturedMockRequestUsers.singleWhere(
          (r) => r.table == 'qna_threads',
        );
        expect(read.userId, a);
        expect(read.authorization, isNot('Bearer $short'));
        await unmount(tester);
      },
    );

    testWidgets(
      'the token is not refreshed in time and the login stays: nothing is read and nothing opens',
      (tester) async {
        await signInWithShortToken(const Duration(seconds: 20));
        final login = liveAuthLogin();
        final before = await mountNavigator(tester);
        // 갱신 요청이 응답하지 않는다. 로그인은 그대로이다.
        final held = Completer<int>();
        addTearDown(() {
          if (!held.isCompleted) held.complete(200);
        });
        onMockTokenRefresh = () => held.future;
        capturedMockRequestUsers.clear();

        var ended = false;
        final handled = DeepLinkHandler.handleDeepLink(
          ref,
          qnaUrl(),
        ).whenComplete(() => ended = true);
        await tester.pump(const Duration(seconds: 31));
        await tester.pump();

        // 링크가 요청으로 넘어가면 SDK 가 같은 갱신을 기다리므로 끝나지 않는다.
        expect(
          ended,
          isTrue,
          reason: 'the link ends when the wait for the refresh ends',
        );
        await handled;
        expect(
          isSameAuthLogin(liveAuthLogin(), login),
          isTrue,
          reason: 'precondition: the same login, so only the refresh stops it',
        );
        expect(
          capturedMockRequestUsers.where((r) => r.table == 'qna_threads'),
          isEmpty,
        );
        expect(pushed.skip(before), isEmpty);

        // 테스트를 끝내려고 갱신을 푼다. 새 세션을 본 프로필 읽기가 0초 타이머를 몇 번
        // 만든다. 그것들을 지나간다.
        held.complete(200);
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 10));
        }
        await unmount(tester);
      },
    );

    testWidgets(
      'the server refuses the refresh and the SDK signs the account out: nothing is read and nothing opens',
      (tester) async {
        await signInWithShortToken(const Duration(seconds: 20));
        final before = await mountNavigator(tester);
        onMockTokenRefresh = () async => 400;
        capturedMockRequestUsers.clear();

        await DeepLinkHandler.handleDeepLink(ref, qnaUrl());
        await tester.pump();

        expect(capturedMockRequestUsers.where((r) => r.table == 'qna_threads'), isEmpty);
        expect(pushed.skip(before), isEmpty);
        await unmount(tester);
      },
    );

    testWidgets(
      'another account signs in while the link refreshes the token: nothing is read',
      (tester) async {
        await signInWithShortToken(const Duration(seconds: 20));
        final before = await mountNavigator(tester);
        onMockTokenRefresh = () async {
          nextSignInUserId = b;
          await supabase.auth.signInWithPassword(
            email: 'b@test.com',
            password: 'x',
          );
          return 200;
        };
        capturedMockRequestUsers.clear();

        await DeepLinkHandler.handleDeepLink(ref, qnaUrl());
        await tester.pump();

        expect(supabase.auth.currentUser?.id, b);
        expect(
          capturedMockRequestUsers.where((r) => r.table == 'qna_threads'),
          isEmpty,
          reason: 'the link of A is not read with the token of B',
        );
        expect(pushed.skip(before), isEmpty);
        await unmount(tester);
      },
    );

    testWidgets(
      'another account signs in while the SDK refreshes the token before it sends: the read goes out with the token of the account that opened the link',
      (tester) async {
        // A 의 토큰은 SDK 의 만료 여유(30초) 안이다. 링크는 그런 토큰을 갱신하지 않고는
        // 싣지 않는다. 운영에서 SDK 만 갱신을 기다리는 일은 두 경우다: 링크가 본 직후
        // 토큰이 여유 안으로 들어온 때, 그리고 갱신으로 받은 토큰도 기기의 시계로 여유
        // 안인 때(시계가 서버보다 토큰의 수명 가까이 앞선 기기, [sdkWaitsToRefresh]).
        // 첫 경우를 만들려고 링크의 판단만 바꾼다.
        mockTokenLife = const Duration(seconds: 10);
        await supabase.auth.signInWithPassword(
          email: 'a@test.com',
          password: 'x',
        );
        sdkWaitsToRefresh = (_) => false;
        addTearDown(resetSdkWaitsToRefresh);
        final before = await mountNavigator(tester);
        var refreshes = 0;
        onMockTokenRefresh = () async {
          refreshes++;
          // SDK 의 갱신을 기다리는 동안 B 가 로그인하고, A 의 갱신은 오류로 끝난다.
          mockTokenLife = const Duration(hours: 1);
          nextSignInUserId = b;
          await supabase.auth.signInWithPassword(
            email: 'b@test.com',
            password: 'x',
          );
          return 400;
        };
        capturedMockRequestUsers.clear();

        await DeepLinkHandler.handleDeepLink(ref, qnaUrl());
        await tester.pump();

        expect(refreshes, greaterThan(0), reason: 'the SDK waited for a refresh');
        expect(
          [
            for (final r in capturedMockRequestUsers)
              if (r.table == 'qna_threads') r.userId,
          ],
          [a],
          reason: 'the link of A is never read as B',
        );
        expect(pushed.skip(before), isEmpty);
        await unmount(tester);
      },
    );

    // 위와 같은 순서에서 A 의 갱신이 일시 오류로 끝난다. 이때 SDK 는 세션을 지우지
    // 않으므로 B 가 로그인으로 남고, SDK 에 맡긴 읽기는 B 의 토큰으로 나간다.
    testWidgets(
      'another account signs in while the SDK refreshes the token before it sends and that refresh fails for a moment: the read goes out with the token of the account that opened the link',
      (tester) async {
        mockTokenLife = const Duration(seconds: 10);
        await supabase.auth.signInWithPassword(
          email: 'a@test.com',
          password: 'x',
        );
        sdkWaitsToRefresh = (_) => false;
        addTearDown(resetSdkWaitsToRefresh);
        final before = await mountNavigator(tester);
        var refreshes = 0;
        onMockTokenRefresh = () async {
          if (refreshes++ == 0) {
            mockTokenLife = const Duration(hours: 1);
            nextSignInUserId = b;
            await supabase.auth.signInWithPassword(
              email: 'b@test.com',
              password: 'x',
            );
          }
          return 503;
        };
        capturedMockRequestUsers.clear();

        var ended = false;
        final handled = DeepLinkHandler.handleDeepLink(
          ref,
          qnaUrl(),
        ).whenComplete(() => ended = true);
        // SDK 가 갱신을 다시 시도하는 시간을 흘린다.
        for (var i = 0; i < 40 && !ended; i++) {
          await tester.pump(const Duration(seconds: 1));
        }
        await handled;

        expect(refreshes, greaterThan(0), reason: 'the SDK waited for a refresh');
        expect(
          supabase.auth.currentUser?.id,
          b,
          reason: 'precondition: B is the login when the read is sent',
        );
        expect(
          [
            for (final r in capturedMockRequestUsers)
              if (r.table == 'qna_threads') r.userId,
          ],
          [a],
          reason: 'the link of A is never read as B',
        );
        expect(pushed.skip(before), isEmpty);
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 10));
        }
        await unmount(tester);
      },
    );

    // 회원 확인이 닫혀 있으면 링크는 읽지 않는다. 보내지 않을 읽기를 위해 토큰을
    // 갱신하지도 않는다.
    testWidgets(
      'the member check is closed and the token is inside the expiry margin: no refresh is started and nothing is read',
      (tester) async {
        RequiredAgreementPolicy.enforced = true;
        addTearDown(() => RequiredAgreementPolicy.enforced = false);
        final before = await mountNavigator(tester);
        MemberGateState gate() => ref.read(requiredAgreementGateProvider);
        gate();
        for (var i = 0; i < 20 && gate() is! MemberGatePending; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        mockTokenLife = const Duration(seconds: 20);
        await supabase.auth.refreshSession();
        mockTokenLife = const Duration(hours: 1);
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(
          gate(),
          isA<MemberGatePending>(),
          reason: 'precondition: the account has not agreed',
        );
        var refreshes = 0;
        onMockTokenRefresh = () async {
          refreshes++;
          return 200;
        };
        capturedMockRequestUsers.clear();

        await DeepLinkHandler.handleDeepLink(ref, qnaUrl());
        await tester.pump();

        expect(refreshes, 0, reason: 'no refresh for a read that is not sent');
        expect(
          capturedMockRequestUsers.where((r) => r.table == 'qna_threads'),
          isEmpty,
        );
        expect(pushed.skip(before), isEmpty);
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 10));
        }
        await unmount(tester);
      },
    );

    testWidgets(
      'the member check closes while the token is refreshed: nothing is read and nothing opens',
      (tester) async {
        RequiredAgreementPolicy.enforced = true;
        addTearDown(() => RequiredAgreementPolicy.enforced = false);
        mockRequiredAgreements[a] = {
          'terms': '2026-12-01T00:00:00Z',
          'privacy': '2026-12-01T00:00:00Z',
        };
        final before = await mountNavigator(tester);
        MemberGateState gate() => ref.read(requiredAgreementGateProvider);
        gate();
        for (var i = 0; i < 20 && gate() is! MemberGateMember; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(gate(), isA<MemberGateMember>());
        // 같은 로그인의 토큰이 만료에 가까워졌다. 링크가 갱신을 기다린다.
        mockTokenLife = const Duration(seconds: 20);
        await supabase.auth.refreshSession();
        mockTokenLife = const Duration(hours: 1);
        final held = Completer<void>();
        onMockTokenRefresh = () async {
          await held.future;
          return 200;
        };
        capturedMockRequestUsers.clear();

        final handled = DeepLinkHandler.handleDeepLink(ref, qnaUrl());
        await tester.pump();
        // 기다리는 동안 서버가 이 계정의 보호된 요청을 동의 없음으로 거절했다.
        RequiredAgreementSignals.report(
          RequiredAgreementRejection(
            userId: a,
            sessionId: null,
            epoch: RequiredAgreementSignals.epoch,
          ),
        );
        await tester.pump();
        expect(gate(), isA<MemberGateChecking>());
        held.complete();
        await handled;
        await tester.pump();

        expect(
          capturedMockRequestUsers.where((r) => r.table == 'qna_threads'),
          isEmpty,
        );
        expect(pushed.skip(before), isEmpty);
        // 회원 확인이 끝난 뒤에 마친다(읽기의 시간 제한 타이머가 남지 않게).
        for (var i = 0; i < 20 && gate() is MemberGateChecking; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(pushed.skip(before), isEmpty, reason: 'the link is not kept');
        await unmount(tester);
      },
    );

    // 앞 읽기를 기다리는 사이 회원 확인이 닫히면 뒤 읽기를 보내지 않는다. 같은 로그인이
    // 살아 있어도 그렇다.
    testWidgets(
      'the member check closes while the thread row is outstanding: the message read is not sent and nothing opens',
      (tester) async {
        RequiredAgreementPolicy.enforced = true;
        addTearDown(() => RequiredAgreementPolicy.enforced = false);
        mockRequiredAgreements[a] = {
          'terms': '2026-12-01T00:00:00Z',
          'privacy': '2026-12-01T00:00:00Z',
        };
        final before = await mountNavigator(tester);
        MemberGateState gate() => ref.read(requiredAgreementGateProvider);
        gate();
        for (var i = 0; i < 20 && gate() is! MemberGateMember; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(gate(), isA<MemberGateMember>());
        final held = Completer<int?>();
        tableGates['qna_threads'] = (_) => held.future;
        capturedMockRequestUsers.clear();
        final login = liveAuthLogin();

        final handled = DeepLinkHandler.handleDeepLink(ref, qnaUrl());
        await tester.pump();
        // 기다리는 동안 서버가 이 계정의 보호된 요청을 동의 없음으로 거절했다. 다시 물은
        // 상태도 동의 없음이다.
        mockRequiredAgreements.remove(a);
        RequiredAgreementSignals.report(
          RequiredAgreementRejection(
            userId: a,
            sessionId: null,
            epoch: RequiredAgreementSignals.epoch,
          ),
        );
        await tester.pump();
        expect(gate(), isNot(isA<MemberGateMember>()));
        expect(
          isSameAuthLogin(liveAuthLogin(), login),
          isTrue,
          reason: 'precondition: the same login, so only the member check stops it',
        );
        held.complete(null);
        await handled;
        await tester.pump();

        expect(
          [
            for (final r in capturedMockRequestUsers)
              if (r.table.startsWith('qna_')) r.table,
          ],
          ['qna_threads'],
          reason: 'no later read is sent',
        );
        expect(pushed.skip(before), isEmpty);
        for (var i = 0; i < 20 && gate() is MemberGateChecking; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        await unmount(tester);
      },
    );

    // 마지막 읽기를 기다리는 사이 회원 확인이 닫히면, 그 읽기가 성공해도 문의를 열지
    // 않는다. 같은 로그인이 살아 있어도 그렇다.
    testWidgets(
      'the member check closes while the messages are outstanding and that read succeeds: nothing opens',
      (tester) async {
        RequiredAgreementPolicy.enforced = true;
        addTearDown(() => RequiredAgreementPolicy.enforced = false);
        mockRequiredAgreements[a] = {
          'terms': '2026-12-01T00:00:00Z',
          'privacy': '2026-12-01T00:00:00Z',
        };
        final before = await mountNavigator(tester);
        MemberGateState gate() => ref.read(requiredAgreementGateProvider);
        gate();
        for (var i = 0; i < 20 && gate() is! MemberGateMember; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(gate(), isA<MemberGateMember>());
        final held = Completer<int?>();
        tableGates['qna_messages'] = (_) => held.future;
        capturedMockRequestUsers.clear();
        final login = liveAuthLogin();

        final handled = DeepLinkHandler.handleDeepLink(ref, qnaUrl());
        await tester.pump();
        await tester.pump();
        expect(
          [
            for (final r in capturedMockRequestUsers)
              if (r.table.startsWith('qna_')) r.table,
          ],
          ['qna_threads', 'qna_messages'],
          reason: 'precondition: the messages are outstanding',
        );
        mockRequiredAgreements.remove(a);
        RequiredAgreementSignals.report(
          RequiredAgreementRejection(
            userId: a,
            sessionId: null,
            epoch: RequiredAgreementSignals.epoch,
          ),
        );
        await tester.pump();
        expect(gate(), isNot(isA<MemberGateMember>()));
        expect(
          isSameAuthLogin(liveAuthLogin(), login),
          isTrue,
          reason: 'precondition: the same login, so only the member check stops it',
        );
        held.complete(null);
        await handled;
        await tester.pump();

        expect(pushed.skip(before), isEmpty);
        for (var i = 0; i < 20 && gate() is MemberGateChecking; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(pushed.skip(before), isEmpty, reason: 'the link is not kept');
        await unmount(tester);
      },
    );

    // 스레드 번호가 없는 문의 경로는 문의 링크로 보지 않는다. 정적 경로 처리로 넘긴다
    // (그 처리가 회원 프로필 읽기를 시작한다).
    testWidgets(
      'a Q&A path without a thread number: no thread is read and the link goes on to the static routes',
      (tester) async {
        final before = await mountNavigator(tester);
        capturedMockRequestUsers.clear();

        await DeepLinkHandler.handleDeepLink(
          ref,
          'https://applink.picnic.fan/qna/abc?t=${uniqueId++}',
        );
        await tester.pump();
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 10));
        }

        expect(pushed.skip(before), isEmpty);
        expect(
          capturedMockRequestUsers.where((r) => r.table.startsWith('qna_')),
          isEmpty,
        );
        expect(
          capturedMockRequestUsers.map((r) => r.table),
          contains('user_profiles'),
          reason: 'the static routes start the profile read',
        );
        await unmount(tester);
      },
    );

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
