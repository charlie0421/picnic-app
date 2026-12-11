import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:picnic_lib/data/models/vote/vote.dart';
import 'package:picnic_lib/presentation/pages/vote/vote_deadline_refresh.dart';
import 'package:picnic_lib/presentation/widgets/vote/list/countdown_timer.dart';
import 'package:picnic_lib/presentation/providers/vote_detail_provider.dart';
import 'package:picnic_lib/presentation/providers/vote_list_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/presentation/pages/vote/vote_detail_page.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../../helpers/ignore_image_errors.dart';
import '../../../helpers/mock_supabase.dart';
import '../../../helpers/test_app.dart';
import '../../../helpers/test_environment.dart';

/// `is_ended`/`is_upcoming` 은 서버 컬럼이 아니라 `AsyncVoteDetail.fetch` 가
/// `start_at`/`stop_at` 에서 로컬 계산해 써 넣는다 — 종료/예정 상태는 반드시
/// 시각으로 만들어야 한다.
Map<String, dynamic> _voteRow({DateTime? startAt, DateTime? stopAt}) {
  final now = DateTime.now().toUtc();
  return {
    'id': 1,
    'title': {'ko': '테스트 투표', 'en': 'Test Vote'},
    'vote_category': 'birthday',
    'main_image': null,
    'wait_image': null,
    'result_image': null,
    'vote_content': null,
    'vote_item': null,
    'created_at': now.toIso8601String(),
    'visible_at': now.subtract(const Duration(days: 2)).toIso8601String(),
    'start_at': (startAt ?? now.subtract(const Duration(days: 1)))
        .toIso8601String(),
    'stop_at': (stopAt ?? now.add(const Duration(days: 7))).toIso8601String(),
    'is_ended': false,
    'is_upcoming': false,
    'is_partnership': false,
    'partner': null,
    'reward': null,
  };
}

Map<String, dynamic> _voteItemRow({required int id, required int voteTotal}) =>
    {
      'id': id,
      'vote_id': 1,
      'vote_total': voteTotal,
      'artist': {
        'id': id + 10,
        'name': {'ko': '아티스트$id', 'en': 'Artist$id'},
        'image': null,
        'artist_group': {
          'id': 1,
          'name': {'ko': '그룹', 'en': 'Group'},
          'image': null,
        },
      },
      'artist_group': null,
    };

void main() {
  late DateTime now;
  late DateTime stopAt;
  late void Function() restore;

  /// 서버의 후보 행. 붙잡힌 요청은 풀려날 때의 행으로 답한다 ([serveTotal] 을 쓰지
  /// 않은 테스트에서).
  late List<Map<String, dynamic>> itemRows;
  setUp(() {
    now = DateTime.now().toUtc();
    initTestColors();
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    restore = suppressImageErrors();
  });
  tearDown(() {
    restore();
    tearDownMockSupabase();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    bool upcoming = false,
    int delaySeconds = 3,
    Map<String, int>? statusCodes,
    ValueNotifier<int>? voteId,
    VoidCallback? beforeMount,
    Duration stopIn = const Duration(seconds: 20),
  }) async {
    stopAt = now.add(stopIn);
    setupMockSupabase({
      'vote': [
        _voteRow(
          startAt: upcoming ? now.add(const Duration(seconds: 10)) : null,
          stopAt: stopAt,
        ),
      ],
      'vote_item': itemRows = [_voteItemRow(id: 1, voteTotal: 5000)],
    }, tableStatusCodes: statusCodes);
    beforeMount?.call();
    await pumpWidgetAndIgnoreErrors(
      tester,
      buildTestAppPage(
        voteId == null
            ? const VoteDetailPage(voteId: 1)
            : ValueListenableBuilder<int>(
                valueListenable: voteId,
                builder: (_, id, _) => VoteDetailPage(voteId: id),
              ),
        extraOverrides: [
          voteDeadlineClockProvider.overrideWithValue(Clock(() => now)),
          voteDeadlineRefreshDelayProvider.overrideWithValue(
            () => Duration(seconds: delaySeconds),
          ),
        ],
      ),
    );
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      drainExpectedImageErrors(tester);
    }
    capturedMockRequests.clear();
  }

  Future<void> pump(WidgetTester tester, Duration duration) async {
    await tester.pump(duration);
    drainExpectedImageErrors(tester);
    await tester.pump();
    drainExpectedImageErrors(tester);
  }

  List<Uri> getRequests(String table) =>
      capturedMockRequests.where((u) => u.path.endsWith('/$table')).toList();

  /// 득표수만 받는 가벼운 요청과, 후보 전체를 받는 무거운 요청 (PICNIC-3392).
  bool isTotalsOnly(Uri u) => u.queryParameters['select'] == 'id,vote_total';
  List<Uri> totalsRequests() =>
      getRequests('vote_item').where(isTotalsOnly).toList();
  List<Uri> candidateRequests() =>
      getRequests('vote_item').where((u) => !isTotalsOnly(u)).toList();

  /// 지금부터 닿는 후보 요청에 답할 득표수. 붙잡힌 요청은 닿았을 때의 값으로 답한다.
  void serveTotal(int voteTotal) => rawTableBodies['vote_item'] = jsonEncode([
    _voteItemRow(id: 1, voteTotal: voteTotal),
  ]);

  /// 화면의 목록이 보여 주는 득표수.
  int? shownTotal(WidgetTester tester) => ProviderScope.containerOf(
    tester.element(find.byType(VoteDetailPage)),
  ).read(asyncVoteItemListProvider(voteId: 1)).value?.single?.voteTotal;

  /// 화면의 목록.
  List<VoteItemModel?>? shownItems(WidgetTester tester) =>
      ProviderScope.containerOf(
        tester.element(find.byType(VoteDetailPage)),
      ).read(asyncVoteItemListProvider(voteId: 1)).value;

  Future<void> pumpSeconds(WidgetTester tester, int seconds) async {
    for (var i = 0; i < seconds; i++) {
      await pump(tester, const Duration(seconds: 1));
    }
  }

  VoidCallback expire(WidgetTester tester) {
    final callback = tester
        .widget<CountdownTimer>(find.byType(CountdownTimer))
        .onRefresh!;
    now = stopAt;
    callback();
    return callback;
  }

  Future<void> pull(WidgetTester tester) => tester
      .widget<RefreshIndicator>(find.byType(RefreshIndicator))
      .onRefresh();

  Future<void> dispose(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 10));
  }

  testWidgets(
    'deadline closes locally before staggered detail and totals requests',
    (tester) async {
      await pumpPage(tester);
      final callback = expire(tester);
      await pump(tester, Duration.zero);
      expect(
        tester.widget<CountdownTimer>(find.byType(CountdownTimer)).status,
        VoteStatus.end,
      );
      expect(getRequests('vote'), isEmpty);
      expect(getRequests('vote_item'), isEmpty);
      callback();
      await pump(tester, const Duration(milliseconds: 2999));
      expect(getRequests('vote'), isEmpty);
      expect(
        getRequests('vote_item'),
        isEmpty,
        reason: 'polling must not bypass the delay',
      );
      await pump(tester, const Duration(milliseconds: 1));
      expect(getRequests('vote'), hasLength(1));
      expect(totalsRequests(), hasLength(1));
      expect(
        candidateRequests(),
        isEmpty,
        reason: 'the deadline changes totals, not candidates',
      );
      callback();
      await pump(tester, const Duration(seconds: 1));
      expect(getRequests('vote'), hasLength(1));
      await dispose(tester);
    },
  );

  testWidgets('poll tick detects deadline before sending a totals request', (
    tester,
  ) async {
    await pumpPage(tester);
    now = now.add(const Duration(seconds: 20));
    await pump(tester, const Duration(seconds: 1));
    expect(
      tester.widget<CountdownTimer>(find.byType(CountdownTimer)).status,
      VoteStatus.end,
    );
    expect(getRequests('vote_item'), isEmpty);
    expect(getRequests('vote'), isEmpty);
    await dispose(tester);
  });

  testWidgets('disposing cancels the delayed final refresh', (tester) async {
    await pumpPage(tester);
    expire(tester);
    await pump(tester, Duration.zero);
    capturedMockRequests.clear();
    await dispose(tester);
    expect(getRequests('vote'), isEmpty);
    expect(getRequests('vote_item'), isEmpty);
  });

  testWidgets(
    'manual refresh is immediate and consumes the pending final refresh',
    (tester) async {
      await pumpPage(tester);
      expire(tester);
      await pump(tester, Duration.zero);
      final refresh = tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await pump(tester, Duration.zero);
      await refresh;
      expect(getRequests('vote'), hasLength(1));
      expect(totalsRequests(), hasLength(1));
      expect(
        candidateRequests(),
        isEmpty,
        reason: 'a fresh list reloads only the totals',
      );
      await pump(tester, const Duration(seconds: 4));
      expect(getRequests('vote'), hasLength(1));
      expect(totalsRequests(), hasLength(1));
      expect(candidateRequests(), isEmpty);
      await dispose(tester);
    },
  );

  testWidgets('upcoming start refresh is immediate', (tester) async {
    await pumpPage(tester, upcoming: true);
    now = now.add(const Duration(seconds: 10));
    tester.widget<CountdownTimer>(find.byType(CountdownTimer)).onRefresh!();
    await pump(tester, Duration.zero);
    expect(getRequests('vote'), hasLength(1));
    expect(
      candidateRequests(),
      hasLength(1),
      reason: 'a vote opening still reloads the candidates',
    );
    expect(
      tester.widget<CountdownTimer>(find.byType(CountdownTimer)).status,
      VoteStatus.active,
    );
    await dispose(tester);
  });
  for (final seconds in [1, 5]) {
    testWidgets('final refresh starts at the ${seconds}s jitter boundary', (
      tester,
    ) async {
      await pumpPage(tester, delaySeconds: seconds);
      expire(tester);
      await pump(tester, Duration(milliseconds: seconds * 1000 - 1));
      expect(getRequests('vote'), isEmpty);
      expect(getRequests('vote_item'), isEmpty);
      await pump(tester, const Duration(milliseconds: 1));
      expect(getRequests('vote'), hasLength(1));
      await dispose(tester);
    });
  }
  testWidgets('a fresh manual refresh during a slow final refresh joins it', (
    tester,
  ) async {
    await pumpPage(tester);
    tableResponseDelays['vote'] = const Duration(seconds: 2);
    tableResponseDelays['vote_item'] = const Duration(seconds: 2);
    expire(tester);
    await pump(tester, const Duration(seconds: 3));
    expect(totalsRequests(), hasLength(1));
    final refresh = pull(tester);
    await pump(tester, Duration.zero);
    expect(getRequests('vote'), hasLength(1));
    expect(totalsRequests(), hasLength(1));
    expect(candidateRequests(), isEmpty);
    await pump(tester, const Duration(seconds: 2));
    await refresh;
    expect(getRequests('vote'), hasLength(1));
    expect(totalsRequests(), hasLength(1));
    expect(candidateRequests(), isEmpty);
    await dispose(tester);
  });
  testWidgets(
    'a stale manual refresh during a slow final refresh still reloads the candidates',
    (tester) async {
      await pumpPage(tester);
      tableResponseDelays['vote'] = const Duration(seconds: 2);
      tableResponseDelays['vote_item'] = const Duration(seconds: 2);
      expire(tester);
      await pump(tester, const Duration(seconds: 3));
      expect(totalsRequests(), hasLength(1));
      expect(candidateRequests(), isEmpty);
      now = now.add(voteCandidatesMaxAge);
      final refresh = tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await pump(tester, Duration.zero);
      expect(
        candidateRequests(),
        hasLength(1),
        reason: 'the final refresh asked for totals only',
      );
      await pump(tester, const Duration(seconds: 2));
      await refresh;
      expect(
        candidateRequests(),
        hasLength(1),
        reason: 'the totals request it replaced must not add a fallback',
      );
      expect(
        getRequests('vote'),
        hasLength(1),
        reason: 'the detail request of the final refresh is recent enough',
      );
      await dispose(tester);
    },
  );
  for (final stale in [false, true]) {
    testWidgets(
      'a second manual refresh joins the first without duplicate requests '
      '(${stale ? 'stale' : 'fresh'} list)',
      (tester) async {
        await pumpPage(tester, stopIn: const Duration(minutes: 10));
        if (stale) now = now.add(voteCandidatesMaxAge);
        tableResponseDelays['vote'] = const Duration(seconds: 2);
        tableResponseDelays['vote_item'] = const Duration(seconds: 2);
        final first = pull(tester);
        await pump(tester, Duration.zero);
        final second = pull(tester);
        await pump(tester, const Duration(seconds: 2));
        await Future.wait([first, second]);
        expect(getRequests('vote'), hasLength(1));
        expect(candidateRequests(), hasLength(stale ? 1 : 0));
        expect(totalsRequests(), hasLength(stale ? 0 : 1));
        await dispose(tester);
      },
    );
  }
  testWidgets('failed final requests release the automatic polling gate', (
    tester,
  ) async {
    final codes = <String, int>{};
    await pumpPage(tester, statusCodes: codes);
    codes['vote'] = 500;
    codes['vote_item'] = 500;
    expire(tester);
    await pump(tester, const Duration(seconds: 3));
    capturedMockRequests.clear();
    codes.clear();
    for (var i = 0; i < 6; i++) {
      await pump(tester, const Duration(seconds: 1));
    }
    expect(getRequests('vote_item'), isNotEmpty);
    await dispose(tester);
  });
  testWidgets('changing vote cancels the previous deadline reservation', (
    tester,
  ) async {
    final id = ValueNotifier(1);
    addTearDown(id.dispose);
    await pumpPage(tester, voteId: id);
    expire(tester);
    await pump(tester, Duration.zero);
    id.value = 2;
    await pump(tester, Duration.zero);
    await pump(tester, Duration.zero);
    capturedMockRequests.clear();
    await pump(tester, const Duration(seconds: 3));
    expect(
      getRequests('vote'),
      isEmpty,
      reason: 'old deadline callback must not refresh the new vote',
    );
    await dispose(tester);
  });
  testWidgets('pre-deadline refresh cannot consume the post-deadline refresh', (
    tester,
  ) async {
    await pumpPage(tester);
    tableResponseDelays['vote'] = const Duration(seconds: 6);
    tableResponseDelays['vote_item'] = const Duration(seconds: 6);
    final manual = tester
        .widget<RefreshIndicator>(find.byType(RefreshIndicator))
        .onRefresh();
    await pump(tester, Duration.zero);
    expect(getRequests('vote'), hasLength(1));
    expire(tester);
    await pump(tester, const Duration(seconds: 3));
    expect(
      getRequests('vote'),
      hasLength(2),
      reason: 'one request must start after the deadline',
    );
    await pump(tester, const Duration(seconds: 6));
    await manual;
    await dispose(tester);
  });

  testWidgets('scroll settling cannot bypass a pending deadline refresh', (
    tester,
  ) async {
    await pumpPage(tester);
    expire(tester);
    await pump(tester, Duration.zero);
    final context = tester.element(find.byType(CustomScrollView));
    final metrics = FixedScrollMetrics(
      minScrollExtent: 0,
      maxScrollExtent: 1000,
      pixels: 200,
      viewportDimension: 400,
      axisDirection: AxisDirection.down,
      devicePixelRatio: 1,
    );
    ScrollStartNotification(
      metrics: metrics,
      context: context,
    ).dispatch(context);
    ScrollEndNotification(metrics: metrics, context: context).dispatch(context);
    await pump(tester, const Duration(milliseconds: 500));
    expect(getRequests('vote'), isEmpty);
    expect(getRequests('vote_item'), isEmpty);
    await dispose(tester);
  });
  testWidgets(
    'manual refresh after the deadline replaces a pre-deadline request',
    (tester) async {
      await pumpPage(tester);
      tableResponseDelays['vote'] = const Duration(seconds: 6);
      tableResponseDelays['vote_item'] = const Duration(seconds: 6);
      final before = tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await pump(tester, Duration.zero);
      expire(tester);
      await pump(tester, Duration.zero);
      final after = tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await pump(tester, Duration.zero);
      expect(getRequests('vote'), hasLength(2));
      await pump(tester, const Duration(seconds: 6));
      await Future.wait([before, after]);
      await dispose(tester);
    },
  );

  // 마감 전에 시작한 수동 새로고침의 응답이, 마감 뒤에 시작한 수동 새로고침보다 먼저
  // 온다. 마감 뒤 새로고침은 자기 응답이 올 때까지 끝나지 않고, 마감 전 값을 보여 주지
  // 않는다.
  testWidgets(
    'a stale pre-deadline manual refresh that answers late does not finish the post-deadline one',
    (tester) async {
      await pumpPage(tester, stopIn: const Duration(minutes: 6));
      final heldBefore = Completer<int?>();
      final heldAfter = Completer<int?>();
      tableGates['vote_item'] = (index) => switch (index) {
        0 => heldBefore.future,
        1 => heldAfter.future,
        _ => Future.value(),
      };
      serveTotal(5500);
      now = now.add(voteCandidatesMaxAge);
      final before = tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await pump(tester, Duration.zero);
      expire(tester);
      serveTotal(6000);
      await pump(tester, Duration.zero);
      var finished = false;
      final after = tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh()
          .then((_) => finished = true);
      await pump(tester, Duration.zero);
      expect(candidateRequests(), hasLength(2));

      heldBefore.complete(null);
      await pump(tester, Duration.zero);
      expect(finished, isFalse, reason: 'its own response has not arrived');
      expect(shownTotal(tester), 5000);

      heldAfter.complete(null);
      await pump(tester, Duration.zero);
      await Future.wait([before, after]);
      expect(shownTotal(tester), 6000);
      expect(candidateRequests(), hasLength(2));
      await dispose(tester);
    },
  );

  // 득표수만 받는 경우. 마감 전 응답이 먼저 와도 마감 뒤 새로고침은 자기 응답을
  // 기다린다. 그 사이에 보이는 마감 전 득표수는 1초 폴링도 보여 주는 값이다.
  testWidgets(
    'a pre-deadline totals refresh that answers late does not finish the post-deadline one',
    (tester) async {
      await pumpPage(tester);
      final heldBefore = Completer<int?>();
      final heldAfter = Completer<int?>();
      tableGates['vote_item'] = (index) => switch (index) {
        0 => heldBefore.future,
        1 => heldAfter.future,
        _ => Future.value(),
      };
      serveTotal(5500);
      final before = pull(tester);
      await pump(tester, Duration.zero);
      expire(tester);
      serveTotal(6000);
      await pump(tester, Duration.zero);
      var finished = false;
      final after = pull(tester).then((_) => finished = true);
      await pump(tester, Duration.zero);
      expect(totalsRequests(), hasLength(2));
      expect(candidateRequests(), isEmpty);

      heldBefore.complete(null);
      await pump(tester, Duration.zero);
      expect(finished, isFalse, reason: 'its own response has not arrived');

      heldAfter.complete(null);
      await pump(tester, Duration.zero);
      await Future.wait([before, after]);
      expect(shownTotal(tester), 6000);
      expect(candidateRequests(), isEmpty);
      await dispose(tester);
    },
  );

  testWidgets(
    'totals keep polling through the grace window after the final refresh, then stop',
    (tester) async {
      await pumpPage(tester);
      expire(tester);
      await pump(tester, const Duration(seconds: 3));
      expect(getRequests('vote'), hasLength(1));

      // 마감 직전 표는 서버에서 늦게 합산된다 — 최종 재조회보다 뒤에 올 수 있다.
      now = now
          .add(voteEndedPollGrace)
          .subtract(const Duration(milliseconds: 1));
      capturedMockRequests.clear();
      await pumpSeconds(tester, 10);
      expect(
        getRequests('vote_item'),
        isNotEmpty,
        reason: 'totals that land after the final refresh must still arrive',
      );

      now = now.add(const Duration(milliseconds: 1));
      capturedMockRequests.clear();
      await pumpSeconds(tester, 10);
      expect(getRequests('vote_item'), isEmpty);
      expect(getRequests('vote'), isEmpty);
      await dispose(tester);
    },
  );

  testWidgets(
    'deadline noticed after the grace window still gets one final refresh, then no polling',
    (tester) async {
      await pumpPage(tester);
      // 앱이 마감을 넘겨 한참 멈춰 있다 돌아온 경우: 마감도, 유예 창도 지났다.
      now = now
          .add(const Duration(seconds: 20))
          .add(voteEndedPollGrace)
          .add(const Duration(seconds: 1));
      await pump(tester, const Duration(seconds: 1));
      expect(
        tester.widget<CountdownTimer>(find.byType(CountdownTimer)).status,
        VoteStatus.end,
      );
      await pump(tester, const Duration(seconds: 3));
      expect(
        getRequests('vote'),
        hasLength(1),
        reason: 'the page still holds pre-deadline totals',
      );

      capturedMockRequests.clear();
      await pumpSeconds(tester, 10);
      expect(getRequests('vote_item'), isEmpty);
      expect(getRequests('vote'), isEmpty);
      await dispose(tester);
    },
  );

  testWidgets(
    'final refresh reloads the candidates when the totals request fails',
    (tester) async {
      await pumpPage(tester);
      tableGates['vote_item'] = (index) async => index == 0 ? 500 : null;
      expire(tester);
      await pump(tester, const Duration(seconds: 3));
      expect(totalsRequests(), hasLength(1));
      expect(candidateRequests(), hasLength(1));
      await dispose(tester);
    },
  );

  testWidgets(
    'final refresh reloads the candidates when the first load left none',
    (tester) async {
      final codes = <String, int>{'vote_item': 500};
      await pumpPage(tester, statusCodes: codes);
      codes.clear();
      expire(tester);
      await pump(tester, const Duration(seconds: 3));
      expect(totalsRequests(), hasLength(1));
      expect(
        candidateRequests(),
        hasLength(1),
        reason: 'totals alone cannot fill an empty list',
      );
      await dispose(tester);
    },
  );

  testWidgets(
    'a totals request that does not answer releases the polling gate',
    (tester) async {
      await pumpPage(tester);
      final held = Completer<int?>();
      tableGates['vote_item'] = (index) =>
          index == 0 ? held.future : Future.value();
      expire(tester);
      await pump(tester, const Duration(seconds: 3));
      await pumpSeconds(tester, 7);
      expect(totalsRequests(), hasLength(1), reason: 'polling waits');
      // 8초에 문이 열린다. 종료된 투표는 5번째 틱마다 받는다.
      await pumpSeconds(tester, 7);
      expect(totalsRequests(), hasLength(2), reason: 'polling resumed');
      expect(candidateRequests(), isEmpty);
      held.complete(null);
      await pump(tester, Duration.zero);
      await dispose(tester);
    },
  );

  // 화면은 8초 뒤 기다리기를 멈춘다. 요청은 HTTP 클라이언트가 끝낸다. 실패로 끝나면
  // 그때 후보 목록을 다시 받는다. 유예가 지나 폴링이 없어도 마찬가지다.
  testWidgets(
    'a final totals request that fails late still reloads the candidates',
    (tester) async {
      await pumpPage(tester);
      final held = Completer<int?>();
      tableGates['vote_item'] = (index) =>
          index == 0 ? held.future : Future.value();
      now = now
          .add(const Duration(seconds: 20))
          .add(voteEndedPollGrace)
          .add(const Duration(seconds: 1));
      await pump(tester, const Duration(seconds: 1));
      await pump(tester, const Duration(seconds: 3));
      await pumpSeconds(tester, 10);
      expect(totalsRequests(), hasLength(1));
      expect(candidateRequests(), isEmpty);

      serveTotal(6000);
      held.complete(500);
      await pump(tester, Duration.zero);
      expect(candidateRequests(), hasLength(1));
      expect(shownTotal(tester), 6000);
      await dispose(tester);
    },
  );

  // 마감 전에 보낸 요청의 응답은 마감 전 득표수다. 마감 뒤 응답보다 늦게 와도 그 값을
  // 덮으면 안 된다. 유예가 끝나면 폴링이 멈춰 바로잡을 요청도 없다.
  testWidgets('late pre-deadline poll cannot replace final totals', (
    tester,
  ) async {
    await pumpPage(tester);
    final held = Completer<int?>();
    tableGates['vote_item'] = (index) =>
        index == 0 ? held.future : Future.value();
    serveTotal(5000);
    await pump(tester, const Duration(seconds: 1));
    expect(totalsRequests(), hasLength(1), reason: 'the poll is in flight');

    expire(tester);
    serveTotal(6000);
    await pump(tester, const Duration(seconds: 3));
    expect(totalsRequests(), hasLength(2));
    expect(shownTotal(tester), 6000);

    now = now.add(voteEndedPollGrace);
    held.complete(null);
    await pump(tester, Duration.zero);
    expect(shownTotal(tester), 6000);
    expect(candidateRequests(), isEmpty);
    await dispose(tester);
  });

  // 마감 전에 시작한 수동 새로고침이 아직 응답을 기다린다. 마감 새로고침은 그 조회가
  // 끝난 뒤에 득표수를 받는다. 무거운 후보 조회를 또 보내지 않는다.
  testWidgets(
    'late stale pre-deadline manual refresh cannot replace final totals',
    (tester) async {
      await pumpPage(tester, stopIn: const Duration(minutes: 6));
      final held = Completer<int?>();
      tableGates['vote_item'] = (index) =>
          index == 0 ? held.future : Future.value();
      serveTotal(5000);
      now = now.add(voteCandidatesMaxAge);
      final manual = tester
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh();
      await pump(tester, Duration.zero);
      expect(candidateRequests(), hasLength(1));

      expire(tester);
      serveTotal(6000);
      await pump(tester, const Duration(seconds: 3));
      expect(
        getRequests('vote_item'),
        hasLength(1),
        reason: 'the final refresh waits for the manual refresh',
      );

      now = now.add(voteEndedPollGrace);
      held.complete(null);
      await pump(tester, Duration.zero);
      await manual;
      expect(shownTotal(tester), 6000);
      expect(totalsRequests(), hasLength(1));
      expect(candidateRequests(), hasLength(1));
      await dispose(tester);
    },
  );

  // 득표수만 받는 경우. 늦게 온 마감 전 응답은 마감 득표수를 덮지 못한다.
  testWidgets(
    'late pre-deadline manual totals refresh cannot replace final totals',
    (tester) async {
      await pumpPage(tester);
      final held = Completer<int?>();
      tableGates['vote_item'] = (index) =>
          index == 0 ? held.future : Future.value();
      serveTotal(5000);
      final manual = pull(tester);
      await pump(tester, Duration.zero);
      expect(totalsRequests(), hasLength(1));
      expect(candidateRequests(), isEmpty);

      expire(tester);
      serveTotal(6000);
      await pump(tester, const Duration(seconds: 3));
      expect(shownTotal(tester), 6000);

      now = now.add(voteEndedPollGrace);
      held.complete(null);
      await pump(tester, Duration.zero);
      await manual;
      expect(shownTotal(tester), 6000);
      expect(candidateRequests(), isEmpty);
      await dispose(tester);
    },
  );

  // 첫 후보 조회가 마감을 넘겨 응답을 기다린다. 그 응답은 마감 전 득표수일 수 있다.
  // 마감 새로고침은 그 조회가 끝난 뒤에 득표수를 받는다.
  testWidgets('final totals follow an initial candidate load still in flight', (
    tester,
  ) async {
    final held = Completer<int?>();
    await pumpPage(
      tester,
      beforeMount: () {
        tableGates['vote_item'] = (index) =>
            index == 0 ? held.future : Future.value();
        serveTotal(5000);
      },
    );
    serveTotal(6000);
    // 마감도 유예도 지났다. 이 뒤로는 폴링이 없다.
    now = now
        .add(const Duration(seconds: 20))
        .add(voteEndedPollGrace)
        .add(const Duration(seconds: 1));
    await pump(tester, const Duration(seconds: 1));
    await pump(tester, const Duration(seconds: 3));
    expect(
      getRequests('vote_item'),
      isEmpty,
      reason: 'the final refresh waits for the initial load',
    );

    held.complete(null);
    await pump(tester, Duration.zero);
    expect(shownTotal(tester), 6000);
    expect(totalsRequests(), hasLength(1));
    expect(candidateRequests(), isEmpty);
    await dispose(tester);
  });

  // 마감 득표수 요청이 재시도 끝에 늦게 서버에 닿았다. 그 응답은 먼저 답한 마지막
  // 폴링보다 새 값이다. 유예가 끝나 폴링이 없으므로 가벼운 요청으로 한 번 더 확인한다.
  testWidgets(
    'a final totals response that arrives after the last grace poll is confirmed',
    (tester) async {
      await pumpPage(tester);
      final held = Completer<int?>();
      tableGates['vote_item'] = (index) =>
          index == 0 ? held.future : Future.value();
      expire(tester);
      await pump(tester, const Duration(seconds: 3));
      expect(totalsRequests(), hasLength(1));

      itemRows[0]['vote_total'] = 6000;
      await pumpSeconds(tester, 14);
      expect(shownTotal(tester), 6000, reason: 'a grace poll answered');

      now = now.add(voteEndedPollGrace);
      itemRows[0]['vote_total'] = 7000;
      held.complete(null);
      await pump(tester, Duration.zero);
      expect(shownTotal(tester), 7000);
      expect(candidateRequests(), isEmpty);

      capturedMockRequests.clear();
      await pumpSeconds(tester, 10);
      expect(getRequests('vote_item'), isEmpty, reason: 'polling stays off');
      await dispose(tester);
    },
  );

  // PICNIC-3392 1단계: 수동 새로고침은 후보를 받은 지 5분 안이면 득표수만 받는다.
  testWidgets('a manual refresh right after entry reloads only the totals', (
    tester,
  ) async {
    await pumpPage(tester);
    itemRows[0]['vote_total'] = 6000;
    final refresh = pull(tester);
    await pump(tester, Duration.zero);
    await refresh;
    expect(getRequests('vote'), hasLength(1));
    expect(totalsRequests(), hasLength(1));
    expect(candidateRequests(), isEmpty);
    expect(shownTotal(tester), 6000);
    await dispose(tester);
  });

  testWidgets('reloads the candidates once the list is five minutes old', (
    tester,
  ) async {
    await pumpPage(tester, stopIn: const Duration(minutes: 10));
    // The design fixes five minutes; the test does not follow the constant.
    now = now.add(const Duration(minutes: 5) - const Duration(milliseconds: 1));
    var refresh = pull(tester);
    await pump(tester, Duration.zero);
    await refresh;
    expect(totalsRequests(), hasLength(1));
    expect(candidateRequests(), isEmpty);

    now = now.add(const Duration(milliseconds: 1));
    capturedMockRequests.clear();
    refresh = pull(tester);
    await pump(tester, Duration.zero);
    await refresh;
    expect(candidateRequests(), hasLength(1));
    expect(totalsRequests(), isEmpty);
    await dispose(tester);
  });

  // 마감 득표수 요청이 실패해 대신 보낸 후보 조회가 응답하지 않는다. 화면은 8초 뒤
  // 기다리기를 멈춘다. 그 뒤의 당김은 그 조회 뒤에서 기다리지 않고 새로 후보를 받는다
  // (교차 리뷰 지적).
  testWidgets(
    'a pull after a candidate fetch the page stopped waiting for reloads the candidates',
    (tester) async {
      await pumpPage(tester);
      final held = Completer<int?>();
      tableGates['vote_item'] = (index) => switch (index) {
        0 => Future.value(500),
        1 => held.future,
        _ => Future.value(),
      };
      expire(tester);
      await pump(tester, const Duration(seconds: 3));
      expect(totalsRequests(), hasLength(1));
      expect(candidateRequests(), hasLength(1), reason: 'the fallback is held');
      await pumpSeconds(tester, 9);

      now = now.add(voteEndedPollGrace);
      serveTotal(6000);
      final refresh = pull(tester);
      await pump(tester, Duration.zero);
      expect(candidateRequests(), hasLength(2));
      expect(shownTotal(tester), 6000);

      held.complete(null);
      await pump(tester, Duration.zero);
      await refresh;
      expect(
        shownTotal(tester),
        6000,
        reason: 'the older response is discarded',
      );
      await dispose(tester);
    },
  );

  // 화면이 아직 그 후보 조회를 기다리는 동안의 당김은 거기에 합류한다. 무거운 조회를
  // 또 보내지 않는다.
  testWidgets(
    'a pull while the page still waits for a candidate fetch joins it',
    (tester) async {
      await pumpPage(tester);
      final held = Completer<int?>();
      tableGates['vote_item'] = (index) => switch (index) {
        0 => Future.value(500),
        1 => held.future,
        _ => Future.value(),
      };
      expire(tester);
      await pump(tester, const Duration(seconds: 3));
      expect(candidateRequests(), hasLength(1));
      final refresh = pull(tester);
      await pump(tester, Duration.zero);
      expect(candidateRequests(), hasLength(1));
      expect(getRequests('vote'), hasLength(1));

      held.complete(null);
      await pump(tester, Duration.zero);
      await refresh;
      expect(candidateRequests(), hasLength(1));
      await dispose(tester);
    },
  );

  // 마감 전에 시작한 새로고침에는 마감 뒤 당김이 합류할 수 없다. 그 새로고침의 후보
  // 조회가 걸려 있으면, 득표수 요청은 그 뒤에서 기다린다. 후보를 새로 받는다.
  testWidgets(
    'a post-deadline pull behind a pre-deadline candidate fetch reloads the candidates',
    (tester) async {
      await pumpPage(tester);
      final held = Completer<int?>();
      tableGates['vote_item'] = (index) => switch (index) {
        0 => Future.value(500),
        1 => held.future,
        _ => Future.value(),
      };
      unawaited(pull(tester));
      await pump(tester, Duration.zero);
      expect(totalsRequests(), hasLength(1));
      expect(candidateRequests(), hasLength(1));

      expire(tester);
      serveTotal(6000);
      final refresh = pull(tester);
      await pump(tester, Duration.zero);
      expect(candidateRequests(), hasLength(2));
      expect(shownTotal(tester), 6000);
      await refresh;

      held.complete(null);
      await pump(tester, Duration.zero);
      expect(shownTotal(tester), 6000);
      await dispose(tester);
    },
  );

  // 화면이 기다리기를 멈춘 마감 득표수 요청이 당김 뒤에 실패해 후보 조회를 띄운다.
  // 당김의 득표수 응답은 후보 구성이 다르다. 당김은 그 후보 조회 뒤에서 기다리지 않고
  // 후보를 새로 받는다 (교차 리뷰 재검증 지적).
  testWidgets(
    'a pull whose totals mismatch does not wait behind a candidate fetch started after it',
    (tester) async {
      await pumpPage(tester);
      final deadlineTotals = Completer<int?>();
      final pullTotals = Completer<int?>();
      final abandoned = Completer<int?>();
      tableGates['vote_item'] = (index) => switch (index) {
        0 => deadlineTotals.future,
        1 => pullTotals.future,
        2 => abandoned.future,
        _ => Future.value(),
      };
      expire(tester);
      await pump(tester, const Duration(seconds: 3));
      expect(totalsRequests(), hasLength(1));
      now = now.add(voteEndedPollGrace);
      await pumpSeconds(tester, 9);
      expect(getRequests('vote_item'), hasLength(1), reason: 'no polling');

      rawTableBodies['vote_item'] = jsonEncode([
        _voteItemRow(id: 1, voteTotal: 6000),
        _voteItemRow(id: 2, voteTotal: 100),
      ]);
      final refresh = pull(tester);
      await pump(tester, Duration.zero);
      expect(totalsRequests(), hasLength(2));
      deadlineTotals.complete(500);
      await pump(tester, Duration.zero);
      expect(candidateRequests(), hasLength(1), reason: 'the late fallback');

      pullTotals.complete(null);
      await pump(tester, Duration.zero);
      expect(candidateRequests(), hasLength(2));
      expect(shownItems(tester), hasLength(2));
      await refresh;

      abandoned.complete(null);
      await pump(tester, Duration.zero);
      expect(shownItems(tester), hasLength(2));
      await dispose(tester);
    },
  );

  // 투표 뒤의 다른 조회(JMA 투표 성공 등)가 진행 중일 때 당긴다. 당김이 보낸 조회가
  // 실패해도, 그 조회가 앞선 조회의 성공을 버리고 목록을 비우면 안 된다 (교차 리뷰
  // 재검증 지적).
  testWidgets(
    'a failed pull over a healthy candidate fetch keeps the list that fetch brought',
    (tester) async {
      await pumpPage(tester);
      final healthy = Completer<int?>();
      final pulled = Completer<int?>();
      tableGates['vote_item'] = (index) => switch (index) {
        0 => healthy.future,
        1 => pulled.future,
        _ => Future.value(),
      };
      serveTotal(6000);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(VoteDetailPage)),
      );
      unawaited(
        Future.sync(
          () => container
              .read(asyncVoteItemListProvider(voteId: 1).notifier)
              .fetch(voteId: 1),
        ),
      );
      await pump(tester, Duration.zero);
      expect(candidateRequests(), hasLength(1));

      final refresh = pull(tester);
      await pump(tester, Duration.zero);
      healthy.complete(null);
      await pump(tester, Duration.zero);
      pulled.complete(500);
      await pump(tester, Duration.zero);
      await refresh;
      expect(shownItems(tester), hasLength(1));
      expect(shownTotal(tester), 6000);
      await dispose(tester);
    },
  );

  // 마감 전 다른 조회(JMA 투표 성공 등)가 걸려 있어 마감 새로고침의 득표수 경로가 그
  // 뒤에서 기다린다. 그 사이의 당김은 합류만 하면 그 조회를 넘지 못한다 (2차 재검증 지적).
  testWidgets(
    'a pull during a final refresh stuck behind a pending fetch gets the totals now',
    (tester) async {
      await pumpPage(tester);
      final background = Completer<int?>();
      tableGates['vote_item'] = (index) => switch (index) {
        0 => background.future,
        _ => Future.value(),
      };
      final container = ProviderScope.containerOf(
        tester.element(find.byType(VoteDetailPage)),
      );
      unawaited(
        Future.sync(
          () => container
              .read(asyncVoteItemListProvider(voteId: 1).notifier)
              .fetch(voteId: 1),
        ),
      );
      await pump(tester, Duration.zero);
      expect(candidateRequests(), hasLength(1));

      expire(tester);
      await pump(tester, const Duration(seconds: 3));
      expect(getRequests('vote'), hasLength(1));
      expect(totalsRequests(), isEmpty, reason: 'waits for the fetch');

      serveTotal(6000);
      final refresh = pull(tester);
      await pump(tester, Duration.zero);
      expect(shownTotal(tester), 6000);

      background.complete(null);
      await pump(tester, Duration.zero);
      await refresh;
      expect(shownTotal(tester), 6000);
      await dispose(tester);
    },
  );

  // 득표수가 맞지 않은 마감 새로고침이 그 뒤에 시작한 다른 조회를 기다린다. 그 사이의
  // 당김은 합류하지 않는다 (2차 재검증 지적).
  testWidgets(
    'a pull during a final refresh waiting behind a later fetch gets the candidates now',
    (tester) async {
      await pumpPage(tester);
      final deadlineTotals = Completer<int?>();
      final background = Completer<int?>();
      tableGates['vote_item'] = (index) => switch (index) {
        0 => deadlineTotals.future,
        1 => background.future,
        _ => Future.value(),
      };
      rawTableBodies['vote_item'] = jsonEncode([
        _voteItemRow(id: 1, voteTotal: 6000),
        _voteItemRow(id: 2, voteTotal: 100),
      ]);
      expire(tester);
      await pump(tester, const Duration(seconds: 3));
      expect(totalsRequests(), hasLength(1));
      final container = ProviderScope.containerOf(
        tester.element(find.byType(VoteDetailPage)),
      );
      unawaited(
        Future.sync(
          () => container
              .read(asyncVoteItemListProvider(voteId: 1).notifier)
              .fetch(voteId: 1),
        ),
      );
      await pump(tester, Duration.zero);
      deadlineTotals.complete(null);
      await pump(tester, Duration.zero);
      expect(candidateRequests(), hasLength(1), reason: 'the refresh waits');

      final refresh = pull(tester);
      await pump(tester, Duration.zero);
      expect(candidateRequests(), hasLength(2));
      expect(shownItems(tester), hasLength(2));

      background.complete(null);
      await pump(tester, Duration.zero);
      await refresh;
      expect(shownItems(tester), hasLength(2));
      await dispose(tester);
    },
  );

  // 첫 당김이 마감 새로고침을 깨워 후보를 새로 받는 동안, 다음 당김은 무거운 조회를 또
  // 보내지 않는다.
  testWidgets(
    'a second pull adds no candidate query while the first one is in flight',
    (tester) async {
      await pumpPage(tester);
      final background = Completer<int?>();
      final superseding = Completer<int?>();
      tableGates['vote_item'] = (index) => switch (index) {
        0 => background.future,
        1 => superseding.future,
        _ => Future.value(),
      };
      final container = ProviderScope.containerOf(
        tester.element(find.byType(VoteDetailPage)),
      );
      unawaited(
        Future.sync(
          () => container
              .read(asyncVoteItemListProvider(voteId: 1).notifier)
              .fetch(voteId: 1),
        ),
      );
      await pump(tester, Duration.zero);
      expire(tester);
      await pump(tester, const Duration(seconds: 3));
      expect(totalsRequests(), isEmpty, reason: 'the final refresh waits');

      final first = pull(tester);
      await pump(tester, Duration.zero);
      expect(candidateRequests(), hasLength(2));
      final second = pull(tester);
      await pump(tester, Duration.zero);
      expect(candidateRequests(), hasLength(2));

      superseding.complete(null);
      background.complete(null);
      await pump(tester, Duration.zero);
      await Future.wait([first, second]);
      await dispose(tester);
    },
  );

  // 후보를 다시 받는 새로고침(투표 시작)은 진행 중인 조회 뒤에서 기다리지 않는다. 다른
  // 득표수 새로고침이 그 뒤에서 기다려도, 당김은 그 새로고침에 합류한다.
  testWidgets(
    'a pull joins the start refresh while a totals refresh waits behind it',
    (tester) async {
      await pumpPage(tester, upcoming: true);
      final reload = Completer<int?>();
      tableGates['vote_item'] = (index) => switch (index) {
        0 => reload.future,
        _ => Future.value(),
      };
      now = now.add(const Duration(seconds: 10));
      tester.widget<CountdownTimer>(find.byType(CountdownTimer)).onRefresh!();
      await pump(tester, Duration.zero);
      expect(candidateRequests(), hasLength(1));
      final rollback =
          ProviderScope.containerOf(tester.element(find.byType(VoteDetailPage)))
              .read(asyncVoteItemListProvider(voteId: 1).notifier)
              .refreshVoteTotalsOrFetch(voteId: 1);
      await pump(tester, Duration.zero);
      expect(totalsRequests(), isEmpty, reason: 'the rollback waits');

      final refresh = pull(tester);
      await pump(tester, Duration.zero);
      expect(candidateRequests(), hasLength(1));
      expect(getRequests('vote'), hasLength(1));

      reload.complete(null);
      await pump(tester, Duration.zero);
      await Future.wait([refresh, rollback]);
      await dispose(tester);
    },
  );

  // 당김이 득표수 요청이 오가는 마감 새로고침에 합류한 뒤, 다른 조회가 시작되고 마감
  // 새로고침이 후보 불일치로 그 조회를 기다린다 (3차 재검증 지적).
  testWidgets(
    'a pull joined before the final refresh starts waiting still gets the candidates',
    (tester) async {
      await pumpPage(tester);
      final deadlineTotals = Completer<int?>();
      final background = Completer<int?>();
      tableGates['vote_item'] = (index) => switch (index) {
        0 => deadlineTotals.future,
        1 => background.future,
        _ => Future.value(),
      };
      rawTableBodies['vote_item'] = jsonEncode([
        _voteItemRow(id: 1, voteTotal: 6000),
        _voteItemRow(id: 2, voteTotal: 100),
      ]);
      expire(tester);
      await pump(tester, const Duration(seconds: 3));
      expect(totalsRequests(), hasLength(1));
      final refresh = pull(tester);
      await pump(tester, Duration.zero);
      expect(getRequests('vote_item'), hasLength(1), reason: 'the pull joins');

      final container = ProviderScope.containerOf(
        tester.element(find.byType(VoteDetailPage)),
      );
      unawaited(
        Future.sync(
          () => container
              .read(asyncVoteItemListProvider(voteId: 1).notifier)
              .fetch(voteId: 1),
        ),
      );
      await pump(tester, Duration.zero);
      deadlineTotals.complete(null);
      await pump(tester, Duration.zero);
      expect(candidateRequests(), hasLength(2));
      expect(shownItems(tester), hasLength(2));

      background.complete(null);
      await pump(tester, Duration.zero);
      await refresh;
      expect(shownItems(tester), hasLength(2));
      await dispose(tester);
    },
  );

  testWidgets(
    'a manual refresh reloads the candidates when the candidate set changed',
    (tester) async {
      await pumpPage(tester);
      rawTableBodies['vote_item'] = jsonEncode([
        _voteItemRow(id: 1, voteTotal: 5000),
        _voteItemRow(id: 2, voteTotal: 100),
      ]);
      final refresh = pull(tester);
      await pump(tester, Duration.zero);
      await refresh;
      expect(totalsRequests(), hasLength(1));
      expect(candidateRequests(), hasLength(1));
      expect(
        ProviderScope.containerOf(
          tester.element(find.byType(VoteDetailPage)),
        ).read(asyncVoteItemListProvider(voteId: 1)).value,
        hasLength(2),
      );
      await dispose(tester);
    },
  );

  testWidgets(
    'a manual refresh reloads the candidates when the first load failed',
    (tester) async {
      final codes = <String, int>{'vote_item': 500};
      await pumpPage(tester, statusCodes: codes);
      codes.clear();
      final refresh = pull(tester);
      await pump(tester, Duration.zero);
      await refresh;
      expect(candidateRequests(), hasLength(1));
      expect(totalsRequests(), isEmpty);
      await dispose(tester);
    },
  );
}
