import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/presentation/pages/vote/vote_deadline_refresh.dart';
import 'package:picnic_lib/presentation/providers/vote_detail_provider.dart';
import 'package:picnic_lib/presentation/providers/vote_list_provider.dart';
import 'package:picnic_lib/data/models/vote/vote.dart';

import '../../helpers/mock_supabase.dart';

void main() {
  group('AsyncVoteDetail', () {
    late ProviderContainer container;

    final voteData = {
      'id': 1,
      'title': {'ko': '인기 투표', 'en': 'Popular Vote'},
      'vote_category': 'idol',
      'main_image': 'https://example.com/main.png',
      'wait_image': null,
      'result_image': null,
      'vote_content': null,
      'start_at': '2025-01-01T00:00:00Z',
      'stop_at': '2099-12-31T23:59:59Z',
      'visible_at': '2025-01-01T00:00:00Z',
      'created_at': '2025-01-01T00:00:00Z',
      'is_ended': false,
      'is_upcoming': false,
      'is_partnership': false,
      'partner': null,
      'vote_item': [],
      'reward': [],
    };

    setUp(() {
      setupMockSupabase({
        'vote': [voteData],
      });
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
      tearDownMockSupabase();
    });

    test('fetches vote detail from supabase', () async {
      final result = await container.read(
        asyncVoteDetailProvider(voteId: 1).future,
      );
      expect(result, isNotNull);
      expect(result!.id, 1);
      expect(result.title['ko'], '인기 투표');
      expect(result.voteCategory, 'idol');
    });

    test('fetches vote detail for pic portal', () async {
      tearDownMockSupabase();
      container.dispose();

      final picVoteData = {
        ...voteData,
        'id': 2,
        'title': {'ko': 'PIC 투표'},
      };
      setupMockSupabase({
        'pic_vote': [picVoteData],
      });
      container = ProviderContainer();

      final result = await container.read(
        asyncVoteDetailProvider(
          voteId: 2,
          votePortal: VotePortal.pic,
        ).future,
      );
      expect(result, isNotNull);
      expect(result!.id, 2);
    });
  });

  group('AsyncVoteDetail - error handling', () {
    late ProviderContainer container;

    setUp(() {
      // No vote data configured -> will cause an error when .single() is called
      // on an empty result (the mock returns null for single on empty list)
      setupMockSupabase({});
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
      tearDownMockSupabase();
    });

    test('returns null when fetch fails (error path)', () async {
      final result = await container.read(
        asyncVoteDetailProvider(voteId: 9999).future,
      );
      // The catch block should return null
      expect(result, isNull);
    });

    test('returns null on error for pic portal', () async {
      final result = await container.read(
        asyncVoteDetailProvider(
          voteId: 9999,
          votePortal: VotePortal.pic,
        ).future,
      );
      expect(result, isNull);
    });
  });

  group('AsyncVoteDetail - ended vote', () {
    late ProviderContainer container;

    setUp(() {
      setupMockSupabase({
        'vote': [
          {
            'id': 3,
            'title': {'ko': '종료된 투표'},
            'vote_category': 'birthday',
            'main_image': null,
            'wait_image': null,
            'result_image': null,
            'vote_content': null,
            'start_at': '2020-01-01T00:00:00Z',
            'stop_at': '2020-12-31T23:59:59Z',
            'visible_at': '2020-01-01T00:00:00Z',
            'created_at': '2020-01-01T00:00:00Z',
            'is_ended': true,
            'is_upcoming': false,
            'is_partnership': true,
            'partner': 'TestPartner',
            'vote_item': [],
            'reward': [],
          },
        ],
      });
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
      tearDownMockSupabase();
    });

    test('fetches ended vote and sets is_ended correctly', () async {
      final result = await container.read(
        asyncVoteDetailProvider(voteId: 3).future,
      );
      expect(result, isNotNull);
      expect(result!.id, 3);
      // The provider recalculates is_ended based on stop_at vs now
      // Since stop_at is 2020-12-31, it should be ended
      expect(result.isEnded, isTrue);
      expect(result.isPartnership, isTrue);
      expect(result.partner, 'TestPartner');
    });
  });

  group('AsyncVoteDetail - upcoming vote', () {
    late ProviderContainer container;

    setUp(() {
      setupMockSupabase({
        'vote': [
          {
            'id': 4,
            'title': {'ko': '예정 투표'},
            'vote_category': 'comeback',
            'main_image': null,
            'wait_image': null,
            'result_image': null,
            'vote_content': null,
            'start_at': '2099-01-01T00:00:00Z',
            'stop_at': '2099-12-31T23:59:59Z',
            'visible_at': '2099-01-01T00:00:00Z',
            'created_at': '2025-01-01T00:00:00Z',
            'is_ended': false,
            'is_upcoming': true,
            'is_partnership': false,
            'partner': null,
            'vote_item': [],
            'reward': [],
          },
        ],
      });
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
      tearDownMockSupabase();
    });

    test('fetches upcoming vote and sets is_upcoming correctly', () async {
      final result = await container.read(
        asyncVoteDetailProvider(voteId: 4).future,
      );
      expect(result, isNotNull);
      expect(result!.id, 4);
      // start_at is 2099, so is_upcoming should be true
      expect(result.isUpcoming, isTrue);
      expect(result.isEnded, isFalse);
    });
  });

  group('AsyncVoteItemList', () {
    late ProviderContainer container;

    final voteItems = [
      {
        'id': 10,
        'vote_id': 1,
        'vote_total': 500,
        'artist': {
          'id': 100,
          'name': {'ko': '아이유', 'en': 'IU'},
          'image': null,
          'artist_group': null,
        },
        'artist_group': null,
        'deleted_at': null,
      },
      {
        'id': 11,
        'vote_id': 1,
        'vote_total': 300,
        'artist': {
          'id': 101,
          'name': {'ko': '뷔', 'en': 'V'},
          'image': null,
          'artist_group': {
            'id': 1,
            'name': {'ko': 'BTS'},
            'image': null,
          },
        },
        'artist_group': {
          'id': 1,
          'name': {'ko': 'BTS'},
          'image': null,
        },
        'deleted_at': null,
      },
    ];

    setUp(() {
      setupMockSupabase({
        'vote_item': voteItems,
      });
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
      tearDownMockSupabase();
    });

    test('fetches vote item list from supabase', () async {
      final result = await container.read(
        asyncVoteItemListProvider(voteId: 1).future,
      );
      expect(result, isNotNull);
      expect(result.length, 2);
      expect(result[0]!.id, 10);
      expect(result[0]!.voteTotal, 500);
      expect(result[1]!.artist!.id, 101);
    });

    test('returns items sorted by vote_total descending', () async {
      final result = await container.read(
        asyncVoteItemListProvider(voteId: 1).future,
      );
      expect(result[0]!.voteTotal! >= result[1]!.voteTotal!, isTrue);
    });
  });

  group('AsyncVoteItemList - pic portal', () {
    late ProviderContainer container;

    setUp(() {
      setupMockSupabase({
        'pic_vote_item': [
          {
            'id': 20,
            'vote_id': 5,
            'vote_total': 100,
            'artist': {
              'id': 200,
              'name': {'ko': '리사', 'en': 'Lisa'},
              'image': null,
              'artist_group': null,
            },
            'artist_group': null,
            'deleted_at': null,
          },
        ],
      });
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
      tearDownMockSupabase();
    });

    test('fetches pic vote items', () async {
      final result = await container.read(
        asyncVoteItemListProvider(
          voteId: 5,
          votePortal: VotePortal.pic,
        ).future,
      );
      expect(result, isNotNull);
      expect(result.length, 1);
      expect(result[0]!.id, 20);
    });
  });

  group('AsyncVoteItemList - error handling', () {
    late ProviderContainer container;

    setUp(() {
      // Empty mock - queries will return empty but shouldn't throw
      setupMockSupabase({});
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
      tearDownMockSupabase();
    });

    test('returns empty list when no items found', () async {
      final result = await container.read(
        asyncVoteItemListProvider(voteId: 999).future,
      );
      expect(result, isEmpty);
    });
  });

  group('AsyncVoteItemList - setVoteItem', () {
    late ProviderContainer container;

    final voteItems = [
      {
        'id': 10,
        'vote_id': 1,
        'vote_total': 500,
        'artist': {
          'id': 100,
          'name': {'ko': '아이유', 'en': 'IU'},
          'image': null,
          'artist_group': null,
        },
        'artist_group': null,
        'deleted_at': null,
      },
      {
        'id': 11,
        'vote_id': 1,
        'vote_total': 300,
        'artist': {
          'id': 101,
          'name': {'ko': '뷔', 'en': 'V'},
          'image': null,
          'artist_group': null,
        },
        'artist_group': null,
        'deleted_at': null,
      },
    ];

    setUp(() {
      setupMockSupabase({
        'vote_item': voteItems,
      });
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
      tearDownMockSupabase();
    });

    test('setVoteItem updates vote total for matching item', () async {
      // First, wait for the initial fetch to complete
      await container.read(
        asyncVoteItemListProvider(voteId: 1).future,
      );

      final notifier = container.read(
        asyncVoteItemListProvider(voteId: 1).notifier,
      );

      // Update vote total for item id=11
      await notifier.setVoteItem(id: 11, voteTotal: 1000);

      final state = container.read(
        asyncVoteItemListProvider(voteId: 1),
      );
      expect(state.value, isNotNull);
      // After setVoteItem, item 11 should have voteTotal=1000
      final item11 = state.value!.firstWhere((i) => i!.id == 11);
      expect(item11!.voteTotal, 1000);
    });

    test('setVoteItem re-sorts by vote_total descending', () async {
      await container.read(
        asyncVoteItemListProvider(voteId: 1).future,
      );

      final notifier = container.read(
        asyncVoteItemListProvider(voteId: 1).notifier,
      );

      // Make item 11 have higher vote total than item 10
      await notifier.setVoteItem(id: 11, voteTotal: 1000);

      final state = container.read(
        asyncVoteItemListProvider(voteId: 1),
      );
      // Item 11 (1000) should now be first, item 10 (500) second
      expect(state.value![0]!.voteTotal, 1000);
      expect(state.value![1]!.voteTotal, 500);
    });

    test('setVoteItem with non-matching id does not change totals', () async {
      await container.read(
        asyncVoteItemListProvider(voteId: 1).future,
      );

      final notifier = container.read(
        asyncVoteItemListProvider(voteId: 1).notifier,
      );

      // Update a non-existent item
      await notifier.setVoteItem(id: 999, voteTotal: 9999);

      final state = container.read(
        asyncVoteItemListProvider(voteId: 1),
      );
      // Original values should be unchanged
      expect(state.value![0]!.voteTotal, 500);
      expect(state.value![1]!.voteTotal, 300);
    });
  });

  group('AsyncVoteItemList - refreshVoteTotals', () {
    late ProviderContainer container;

    final voteItems = [
      {
        'id': 10,
        'vote_id': 1,
        'vote_total': 500,
        'artist': {
          'id': 100,
          'name': {'ko': '아이유', 'en': 'IU'},
          'image': null,
          'artist_group': null,
        },
        'artist_group': null,
        'deleted_at': null,
      },
      {
        'id': 11,
        'vote_id': 1,
        'vote_total': 300,
        'artist': {
          'id': 101,
          'name': {'ko': '뷔', 'en': 'V'},
          'image': null,
          'artist_group': null,
        },
        'artist_group': null,
        'deleted_at': null,
      },
    ];

    setUp(() {
      setupMockSupabase({
        'vote_item': voteItems,
      });
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
      tearDownMockSupabase();
    });

    test('no-op when totals unchanged: preserves list identity', () async {
      await container.read(asyncVoteItemListProvider(voteId: 1).future);
      final before = container.read(asyncVoteItemListProvider(voteId: 1)).value;

      final notifier =
          container.read(asyncVoteItemListProvider(voteId: 1).notifier);
      // Mock returns the same vote_total values (500/300) for the
      // refreshVoteTotals select -> diffChangedItemIds is empty.
      await notifier.refreshVoteTotals(voteId: 1);

      final after = container.read(asyncVoteItemListProvider(voteId: 1)).value;
      // Same List instance: no reassignment happened.
      expect(identical(before, after), isTrue);
    });

    test('preserves identity of unchanged items when one item changes',
        () async {
      await container.read(asyncVoteItemListProvider(voteId: 1).future);
      final before = container.read(asyncVoteItemListProvider(voteId: 1)).value!;
      final beforeItem10 = before.firstWhere((i) => i!.id == 10);
      final beforeItem11 = before.firstWhere((i) => i!.id == 11);

      // Mutate only item 11's total in the mock data source so the next
      // refreshVoteTotals select returns a changed value for id 11 only.
      voteItems[1]['vote_total'] = 999;

      final notifier =
          container.read(asyncVoteItemListProvider(voteId: 1).notifier);
      await notifier.refreshVoteTotals(voteId: 1);

      final after = container.read(asyncVoteItemListProvider(voteId: 1)).value!;
      final afterItem10 = after.firstWhere((i) => i!.id == 10);
      final afterItem11 = after.firstWhere((i) => i!.id == 11);

      // Unchanged item keeps its exact object identity.
      expect(identical(beforeItem10, afterItem10), isTrue);
      // Changed item is a new (copyWith-ed) instance with the new total.
      expect(identical(beforeItem11, afterItem11), isFalse);
      expect(afterItem11!.voteTotal, 999);
      // List itself was reassigned (changedIds was non-empty).
      expect(identical(before, after), isFalse);
    });

    test('re-sorts when a lower item overtakes a higher one', () async {
      await container.read(asyncVoteItemListProvider(voteId: 1).future);

      voteItems[1]['vote_total'] = 1000; // id 11 overtakes id 10 (500)

      final notifier =
          container.read(asyncVoteItemListProvider(voteId: 1).notifier);
      await notifier.refreshVoteTotals(voteId: 1);

      final after = container.read(asyncVoteItemListProvider(voteId: 1)).value!;
      expect(after[0]!.id, 11);
      expect(after[0]!.voteTotal, 1000);
      expect(after[1]!.id, 10);
    });
  });

  // PICNIC-3392: 마감 새로고침과 투표 실패 되돌리기는 후보 전체 목록 대신 득표수만
  // 다시 받는다. 그러려면 득표수 요청이 목록을 서버와 맞췄는지 호출자가 알아야 한다.
  group('AsyncVoteItemList - totals refresh result (PICNIC-3392)', () {
    late ProviderContainer container;
    late DateTime now;
    late List<Map<String, dynamic>> rows;
    late Map<String, int> statusCodes;

    Map<String, dynamic> row(int id, int voteTotal) => {
      'id': id,
      'vote_id': 1,
      'vote_total': voteTotal,
      'artist': {
        'id': id + 90,
        'name': {'ko': '후보$id', 'en': 'Candidate$id'},
        'image': null,
        'artist_group': null,
      },
      'artist_group': null,
      'deleted_at': null,
    };

    Iterable<Uri> itemRequests() => capturedMockRequests.where(
      (u) => u.path.endsWith('/rest/v1/vote_item'),
    );
    int totalsRequests() => itemRequests()
        .where((u) => u.queryParameters['select'] == 'id,vote_total')
        .length;
    int fullRequests() => itemRequests()
        .where((u) => u.queryParameters['select'] != 'id,vote_total')
        .length;

    List<(int, int?)> listed() => [
      for (final item
          in container.read(asyncVoteItemListProvider(voteId: 1)).value!)
        (item!.id, item.voteTotal),
    ];

    /// 목록을 받아 둔 notifier. 이후 요청만 세도록 기록을 비운다.
    Future<AsyncVoteItemList> loaded() async {
      container.listen(asyncVoteItemListProvider(voteId: 1), (_, _) {});
      await container.read(asyncVoteItemListProvider(voteId: 1).future);
      capturedMockRequests.clear();
      return container.read(asyncVoteItemListProvider(voteId: 1).notifier);
    }

    /// 후보 요청 [count] 개가 서버에 닿을 때까지 기다린다. 가짜 서버는 요청이 닿은 때의
    /// 본문([serve])으로 답한다.
    Future<void> arrived(int count) async {
      for (var i = 0; i < 100 && itemRequests().length < count; i++) {
        await Future<void>.delayed(Duration.zero);
      }
      expect(itemRequests(), hasLength(count));
    }

    /// 지금부터 닿는 요청에 답할 행. 붙잡힌 요청은 닿았을 때의 행으로 답한다.
    void serve(List<Map<String, dynamic>> served) =>
        rawTableBodies['vote_item'] = jsonEncode(served);

    setUp(() {
      rows = [row(10, 500), row(11, 300)];
      statusCodes = {};
      setupMockSupabase({
        'vote_item': rows,
        'pic_vote_item': rows,
      }, tableStatusCodes: statusCodes);
      now = DateTime.utc(2026, 12, 10, 12);
      container = ProviderContainer(
        overrides: [
          voteDeadlineClockProvider.overrideWithValue(Clock(() => now)),
        ],
      );
    });

    tearDown(() {
      container.dispose();
      tearDownMockSupabase();
    });

    test('reports true after applying changed totals', () async {
      final notifier = await loaded();
      rows[1]['vote_total'] = 999;

      expect(await notifier.refreshVoteTotals(voteId: 1), isTrue);
      expect(listed(), [(11, 999), (10, 500)]);
    });

    test('reports true when the totals did not change', () async {
      final notifier = await loaded();

      expect(await notifier.refreshVoteTotals(voteId: 1), isTrue);
      expect(listed(), [(10, 500), (11, 300)]);
    });

    test(
      'reports false without a request while the list is not loaded',
      () async {
        container.listen(asyncVoteItemListProvider(voteId: 1), (_, _) {});
        final notifier = container.read(
          asyncVoteItemListProvider(voteId: 1).notifier,
        );

        expect(await notifier.refreshVoteTotals(voteId: 1), isFalse);
        expect(totalsRequests(), 0);
      },
    );

    test('reports false when the request fails', () async {
      final notifier = await loaded();
      rows[1]['vote_total'] = 999;
      statusCodes['vote_item'] = 500;

      expect(await notifier.refreshVoteTotals(voteId: 1), isFalse);
      expect(listed(), [(10, 500), (11, 300)]);
    });

    test('reports false when the server has a candidate the list lacks, '
        'and still applies the totals it can', () async {
      final notifier = await loaded();
      rows[1]['vote_total'] = 999;
      rows.add(row(12, 50));

      expect(await notifier.refreshVoteTotals(voteId: 1), isFalse);
      expect(listed(), [(11, 999), (10, 500)]);
    });

    test(
      'reports false when the list has a candidate the server lacks',
      () async {
        final notifier = await loaded();
        rows.removeLast();

        expect(await notifier.refreshVoteTotals(voteId: 1), isFalse);
      },
    );

    test('reports false when an empty list meets server candidates', () async {
      // 첫 조회가 실패하면 목록은 빈 데이터가 된다. 득표수만으로는 채울 수 없다.
      statusCodes['vote_item'] = 500;
      final notifier = await loaded();
      expect(listed(), isEmpty);
      statusCodes.clear();

      expect(await notifier.refreshVoteTotals(voteId: 1), isFalse);
    });

    test('reports true when a full fetch that started later already '
        'published the list', () async {
      final notifier = await loaded();
      final held = Completer<int?>();
      tableGates['vote_item'] = (index) =>
          index == 0 ? held.future : Future.value();

      final result = notifier.refreshVoteTotals(voteId: 1);
      await arrived(1);
      await notifier.fetch(voteId: 1);
      held.complete(null);

      expect(await result, isTrue);
    });

    // 실패한 전체 조회는 목록을 맡지 못한다. 그보다 먼저 시작한 득표수 응답을 쓴다.
    test(
      'applies the response when a full fetch that started later failed',
      () async {
        final notifier = await loaded();
        final held = Completer<int?>();
        tableGates['vote_item'] = (index) => switch (index) {
          0 => held.future,
          1 => Future.value(500),
          _ => Future.value(),
        };
        serve([row(10, 900), row(11, 300)]);

        final result = notifier.refreshVoteTotals(voteId: 1);
        await arrived(1);
        await notifier.fetch(voteId: 1);
        held.complete(null);

        expect(await result, isTrue);
        expect(listed(), [(10, 900), (11, 300)]);
      },
    );

    test('asks for the totals of the live rows of this vote only', () async {
      final notifier = await loaded();

      await notifier.refreshVoteTotals(voteId: 1);

      final query = itemRequests().single.queryParameters;
      expect(query['select'], 'id,vote_total');
      expect(query['vote_id'], 'eq.1');
      expect(query['deleted_at'], 'is.null');
    });

    test('drops a response from a request that started before the one '
        'already applied', () async {
      final notifier = await loaded();
      final held = Completer<int?>();
      tableGates['vote_item'] = (index) =>
          index == 0 ? held.future : Future.value();
      serve([row(10, 500), row(11, 300)]);
      final earlier = notifier.refreshVoteTotals(voteId: 1);
      await arrived(1);
      serve([row(10, 900), row(11, 300)]);

      expect(await notifier.refreshVoteTotals(voteId: 1), isTrue);
      expect(listed(), [(10, 900), (11, 300)]);

      held.complete(null);
      await earlier;
      expect(listed(), [(10, 900), (11, 300)]);
    });

    // 더 늦게 시작한 요청이 반영됐지만 그 목록은 서버의 후보 구성과 다르다. 밀린 응답도
    // 목록을 맞췄다고 답하지 않는다.
    test('reports false for a dropped response when the list does not match '
        'the server', () async {
      final notifier = await loaded();
      final held = Completer<int?>();
      tableGates['vote_item'] = (index) =>
          index == 0 ? held.future : Future.value();
      final earlier = notifier.refreshVoteTotals(voteId: 1);
      await arrived(1);
      rows.add(row(12, 50));
      expect(await notifier.refreshVoteTotals(voteId: 1), isFalse);

      held.complete(null);
      expect(await earlier, isFalse);
    });

    // 프로바이더 새로고침이 진행 중일 때 목록에 쓰면, 그 새로고침을 기다리는 쪽이 그
    // 값으로 끝난다. 새로고침보다 먼저 시작한 요청의 값으로 끝나면 안 된다.
    test('does not apply a response while a provider refresh that started '
        'later is in flight', () async {
      final notifier = await loaded();
      final heldTotals = Completer<int?>();
      final heldRefresh = Completer<int?>();
      tableGates['vote_item'] = (index) => switch (index) {
        0 => heldTotals.future,
        1 => heldRefresh.future,
        _ => Future.value(),
      };
      serve([row(10, 700), row(11, 300)]);
      final poll = notifier.refreshVoteTotals(voteId: 1);
      await arrived(1);
      serve([row(10, 900), row(11, 300)]);
      var refreshed = false;
      final rebuilt = container
          .refresh(asyncVoteItemListProvider(voteId: 1).future)
          .then((_) => refreshed = true);
      await arrived(2);

      heldTotals.complete(null);
      expect(await poll, isFalse);
      await pumpEventQueue();
      expect(refreshed, isFalse, reason: 'the refresh has no response yet');
      expect(listed(), [(10, 500), (11, 300)]);

      heldRefresh.complete(null);
      await rebuilt;
      await pumpEventQueue();
      expect(listed(), [(10, 900), (11, 300)]);
    });

    group('refreshVoteTotalsOrFetch', () {
      test('reads the pic table for a pic vote', () async {
        final pic = asyncVoteItemListProvider(
          voteId: 1,
          votePortal: VotePortal.pic,
        );
        container.listen(pic, (_, _) {});
        await container.read(pic.future);
        capturedMockRequests.clear();
        rows[1]['vote_total'] = 999;

        await container
            .read(pic.notifier)
            .refreshVoteTotalsOrFetch(voteId: 1, votePortal: VotePortal.pic);

        expect(itemRequests(), isEmpty);
        final request = capturedMockRequests.single;
        expect(request.path, endsWith('/rest/v1/pic_vote_item'));
        expect(request.queryParameters['select'], 'id,vote_total');
        expect(request.queryParameters['vote_id'], 'eq.1');
        expect(request.queryParameters['deleted_at'], 'is.null');
        expect(container.read(pic).value!.first!.voteTotal, 999);
      });

      // 진행 중인 전체 조회는 이 호출보다 먼저 시작했다. 그 응답은 옛 값일 수 있으므로
      // 그 조회가 끝난 뒤에 득표수를 받는다. 무거운 전체 조회를 또 보내지 않는다.
      test(
        'waits for a full fetch in flight, then asks for the totals',
        () async {
          final notifier = await loaded();
          final held = Completer<int?>();
          tableGates['vote_item'] = (index) =>
              index == 0 ? held.future : Future.value();
          serve([row(10, 500), row(11, 300)]);
          final earlier = Future.value(notifier.fetch(voteId: 1));
          await arrived(1);
          serve([row(10, 900), row(11, 300)]);

          final refreshed = notifier.refreshVoteTotalsOrFetch(voteId: 1);
          await pumpEventQueue();
          expect(itemRequests(), hasLength(1), reason: 'waits for the fetch');

          held.complete(null);
          await Future.wait([earlier, refreshed]);
          expect(listed(), [(10, 900), (11, 300)]);
          expect(totalsRequests(), 1);
          expect(fullRequests(), 1);
        },
      );

      test(
        'waits for a provider refresh in flight, then asks for the totals',
        () async {
          final notifier = await loaded();
          final held = Completer<int?>();
          tableGates['vote_item'] = (index) =>
              index == 0 ? held.future : Future.value();
          serve([row(10, 500), row(11, 300)]);
          final rebuilt = container.refresh(
            asyncVoteItemListProvider(voteId: 1).future,
          );
          await arrived(1);
          serve([row(10, 900), row(11, 300)]);

          final refreshed = notifier.refreshVoteTotalsOrFetch(voteId: 1);
          await pumpEventQueue();
          expect(itemRequests(), hasLength(1), reason: 'waits for the build');

          held.complete(null);
          await Future.wait([rebuilt, refreshed]);
          await pumpEventQueue();
          expect(listed(), [(10, 900), (11, 300)]);
          expect(totalsRequests(), 1);
          expect(fullRequests(), 1);
        },
      );

      test('waits for the first load, then asks for the totals', () async {
        final held = Completer<int?>();
        tableGates['vote_item'] = (index) =>
            index == 0 ? held.future : Future.value();
        serve([row(10, 500), row(11, 300)]);
        container.listen(asyncVoteItemListProvider(voteId: 1), (_, _) {});
        final notifier = container.read(
          asyncVoteItemListProvider(voteId: 1).notifier,
        );
        await arrived(1);
        serve([row(10, 900), row(11, 300)]);

        final refreshed = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        await pumpEventQueue();
        expect(itemRequests(), hasLength(1), reason: 'waits for the load');

        held.complete(null);
        await refreshed;
        await pumpEventQueue();
        expect(listed(), [(10, 900), (11, 300)]);
        expect(totalsRequests(), 1);
        expect(fullRequests(), 1);
      });

      // 첫 조회가 실패하면 목록은 빈다. 득표수만으로는 채울 수 없다.
      test('reloads the list after a first load that failed', () async {
        final held = Completer<int?>();
        tableGates['vote_item'] = (index) =>
            index == 0 ? held.future : Future.value();
        container.listen(asyncVoteItemListProvider(voteId: 1), (_, _) {});
        final notifier = container.read(
          asyncVoteItemListProvider(voteId: 1).notifier,
        );
        await arrived(1);

        final refreshed = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        held.complete(500);
        await refreshed;
        await pumpEventQueue();

        expect(listed(), [(10, 500), (11, 300)]);
        expect(fullRequests(), 2);
      });

      // 더 늦게 시작한 전체 조회가 실패했으면, 먼저 시작한 조회는 응답이 올 때 목록을
      // 채운다. 그 응답은 옛 값일 수 있으므로 그 조회도 기다린다.
      test('waits for an earlier full fetch that can still publish after a '
          'later one failed', () async {
        final notifier = await loaded();
        final held = Completer<int?>();
        tableGates['vote_item'] = (index) => switch (index) {
          0 => held.future,
          1 => Future.value(500),
          _ => Future.value(),
        };
        serve([row(10, 500), row(11, 300)]);
        final earlier = Future.value(notifier.fetch(voteId: 1));
        await arrived(1);
        await notifier.fetch(voteId: 1);
        serve([row(10, 900), row(11, 300)]);

        final refreshed = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        await pumpEventQueue();
        expect(itemRequests(), hasLength(2), reason: 'waits for the fetch');

        held.complete(null);
        await Future.wait([earlier, refreshed]);
        expect(listed(), [(10, 900), (11, 300)]);
        expect(totalsRequests(), 1);
        expect(fullRequests(), 2);
      });

      // 이미 밀려난 전체 조회는 응답이 와도 목록에 쓰지 못한다. 기다릴 이유가 없다.
      test('a superseded full fetch still in transport does not force a full '
          'query', () async {
        final notifier = await loaded();
        final held = Completer<int?>();
        tableGates['vote_item'] = (index) =>
            index == 0 ? held.future : Future.value();
        final obsolete = Future.value(notifier.fetch(voteId: 1));
        await arrived(1);
        await notifier.fetch(voteId: 1);
        serve([row(10, 900), row(11, 300)]);

        await notifier.refreshVoteTotalsOrFetch(voteId: 1);
        expect(listed(), [(10, 900), (11, 300)]);

        held.complete(null);
        await obsolete;
        expect(listed(), [(10, 900), (11, 300)]);
        expect(totalsRequests(), 1);
        expect(fullRequests(), 2);
      });

      // 득표수 요청보다 늦게 시작한 전체 조회가 먼저 목록을 채웠다. 어느 응답이 더 새
      // 값인지 알 수 없으므로 가벼운 요청으로 한 번 더 확인한다. 전체 조회는 또 보내지
      // 않는다.
      test('confirms with one light request when a full fetch that started '
          'later published first', () async {
        final notifier = await loaded();
        final held = Completer<int?>();
        tableGates['vote_item'] = (index) =>
            index == 0 ? held.future : Future.value();
        final rollback = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        await arrived(1);

        await notifier.fetch(voteId: 1);
        held.complete(null);
        await rollback;

        expect(totalsRequests(), 2);
        expect(fullRequests(), 1);
      });

      // 재시도로 늦게 서버에 닿은 요청은 먼저 시작했어도 더 새 값을 받아 올 수 있다.
      // 유예가 끝나 폴링이 멈춘 뒤라면 그 값을 버리고 끝내면 안 된다.
      test('confirms with one light request when a later request answered '
          'first', () async {
        final notifier = await loaded();
        final held = Completer<int?>();
        tableGates['vote_item'] = (index) =>
            index == 0 ? held.future : Future.value();
        final deadline = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        await arrived(1);
        rows[0]['vote_total'] = 6000;
        expect(await notifier.refreshVoteTotals(voteId: 1), isTrue);
        expect(listed(), [(10, 6000), (11, 300)]);

        // 붙잡힌 요청은 이제야 서버에 닿는다.
        rows[0]['vote_total'] = 7000;
        held.complete(null);
        await deadline;

        expect(listed(), [(10, 7000), (11, 300)]);
        expect(totalsRequests(), 3);
        expect(fullRequests(), 0);
      });

      // 확인 요청도 진행 중인 전체 조회보다 늦게 시작한다. 그 조회의 응답이 확인 요청의
      // 응답보다 늦게 오면 옛 값으로 목록을 덮는다.
      test(
        'the confirming request also waits for a full fetch in flight',
        () async {
          final notifier = await loaded();
          final heldTotals = Completer<int?>();
          final heldFetch = Completer<int?>();
          tableGates['vote_item'] = (index) => switch (index) {
            0 => heldTotals.future,
            2 => heldFetch.future,
            _ => Future.value(),
          };
          final deadline = notifier.refreshVoteTotalsOrFetch(voteId: 1);
          await arrived(1);
          expect(await notifier.refreshVoteTotals(voteId: 1), isTrue);
          serve([row(10, 600), row(11, 300)]);
          final rebuilt = container.refresh(
            asyncVoteItemListProvider(voteId: 1).future,
          );
          await arrived(3);
          serve([row(10, 700), row(11, 300)]);

          heldTotals.complete(null);
          await pumpEventQueue();
          expect(itemRequests(), hasLength(3), reason: 'waits for the fetch');

          heldFetch.complete(null);
          await Future.wait([rebuilt, deadline]);
          await pumpEventQueue();
          expect(listed(), [(10, 700), (11, 300)]);
          expect(totalsRequests(), 3);
          expect(fullRequests(), 1);
        },
      );

      // 실패한 전체 조회는 되돌리기를 대신하지 못한다.
      test(
        'a full fetch that failed cannot stand in for the rollback',
        () async {
          final notifier = await loaded();
          notifier.setVoteItem(id: 10, voteTotal: 505);
          serve([row(10, 500), row(11, 300)]);
          final held = Completer<int?>();
          tableGates['vote_item'] = (index) => switch (index) {
            0 => held.future,
            1 => Future.value(500),
            _ => Future.value(),
          };
          final rollback = notifier.refreshVoteTotalsOrFetch(voteId: 1);
          await arrived(1);
          await notifier.fetch(voteId: 1);
          expect(listed(), [(10, 505), (11, 300)]);

          held.complete(null);
          await rollback;

          expect(listed(), [(10, 500), (11, 300)]);
          expect(fullRequests(), 1);
        },
      );

      test('fetches the full list when a full fetch that started later and '
          'the totals request both fail', () async {
        final notifier = await loaded();
        notifier.setVoteItem(id: 10, voteTotal: 505);
        serve([row(10, 500), row(11, 300)]);
        final held = Completer<int?>();
        tableGates['vote_item'] = (index) => switch (index) {
          0 => held.future,
          1 => Future.value(500),
          _ => Future.value(),
        };
        final rollback = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        await arrived(1);
        await notifier.fetch(voteId: 1);

        held.complete(500);
        await rollback;

        expect(listed(), [(10, 500), (11, 300)]);
        expect(fullRequests(), 2);
      });

      // 실패한 프로바이더 새로고침은 목록을 비운다. 그 뒤에 온 득표수만으로는 채울 수
      // 없으므로 전체 목록을 다시 받는다.
      test('reloads the list when a provider refresh failed during the totals '
          'request', () async {
        final notifier = await loaded();
        final held = Completer<int?>();
        tableGates['vote_item'] = (index) => switch (index) {
          0 => held.future,
          1 => Future.value(500),
          _ => Future.value(),
        };
        final deadline = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        await arrived(1);
        await container.refresh(asyncVoteItemListProvider(voteId: 1).future);
        expect(listed(), isEmpty);

        held.complete(null);
        await deadline;

        expect(listed(), [(10, 500), (11, 300)]);
        expect(fullRequests(), 2);
      });

      // 전체 조회끼리도 같다. 더 늦게 시작한 전체 조회가 실패했으면 먼저 시작한 조회의
      // 응답을 쓴다.
      test('a full fetch publishes its rows when one that started later '
          'failed', () async {
        final notifier = await loaded();
        final held = Completer<int?>();
        tableGates['vote_item'] = (index) => switch (index) {
          0 => held.future,
          1 => Future.value(500),
          _ => Future.value(),
        };
        serve([row(10, 900), row(11, 300)]);
        final earlier = Future.value(notifier.fetch(voteId: 1));
        await arrived(1);
        // 실패한 프로바이더 새로고침은 목록을 비운다.
        await container.refresh(asyncVoteItemListProvider(voteId: 1).future);
        expect(listed(), isEmpty);

        held.complete(null);
        await earlier;

        expect(listed(), [(10, 900), (11, 300)]);
      });

      test('a full fetch drops its rows when one that started later already '
          'published', () async {
        final notifier = await loaded();
        final held = Completer<int?>();
        tableGates['vote_item'] = (index) =>
            index == 0 ? held.future : Future.value();
        serve([row(10, 500), row(11, 300)]);
        final earlier = Future.value(notifier.fetch(voteId: 1));
        await arrived(1);
        serve([row(10, 900), row(11, 300)]);
        await notifier.fetch(voteId: 1);

        held.complete(null);
        await earlier;

        expect(listed(), [(10, 900), (11, 300)]);
      });

      // build 가 돌려준 값은 Riverpod 이 그대로 상태로 쓴다. 더 늦게 시작한 전체 조회가
      // 이미 목록을 채웠으면 build 는 그 목록을 돌려준다.
      test('a provider refresh drops its rows when a full fetch that started '
          'later already published', () async {
        final notifier = await loaded();
        final held = Completer<int?>();
        tableGates['vote_item'] = (index) =>
            index == 0 ? held.future : Future.value();
        serve([row(10, 500), row(11, 300)]);
        final rebuilt = container.refresh(
          asyncVoteItemListProvider(voteId: 1).future,
        );
        await arrived(1);
        serve([row(10, 900), row(11, 300)]);
        await notifier.fetch(voteId: 1);

        held.complete(null);
        await rebuilt;
        await pumpEventQueue();

        expect(listed(), [(10, 900), (11, 300)]);
      });

      test('a provider refresh that fails late keeps the list a full fetch '
          'that started later published', () async {
        final notifier = await loaded();
        final held = Completer<int?>();
        tableGates['vote_item'] = (index) =>
            index == 0 ? held.future : Future.value();
        final rebuilt = container.refresh(
          asyncVoteItemListProvider(voteId: 1).future,
        );
        await arrived(1);
        serve([row(10, 900), row(11, 300)]);
        await notifier.fetch(voteId: 1);

        held.complete(500);
        await rebuilt;
        await pumpEventQueue();

        expect(listed(), [(10, 900), (11, 300)]);
      });

      // 확인 요청의 응답도 밀렸다. 목록의 값은 확인 요청보다 늦게 시작한 요청의 것이므로
      // 더 받지 않는다.
      test('stops after the confirming request when a later request answered '
          'first again', () async {
        final notifier = await loaded();
        final heldFirst = Completer<int?>();
        final heldConfirm = Completer<int?>();
        tableGates['vote_item'] = (index) => switch (index) {
          0 => heldFirst.future,
          2 => heldConfirm.future,
          _ => Future.value(),
        };
        final deadline = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        await arrived(1);
        expect(await notifier.refreshVoteTotals(voteId: 1), isTrue);
        heldFirst.complete(null);
        await arrived(3);
        rows[0]['vote_total'] = 900;
        expect(await notifier.refreshVoteTotals(voteId: 1), isTrue);

        heldConfirm.complete(null);
        await deadline;

        expect(listed(), [(10, 900), (11, 300)]);
        expect(totalsRequests(), 4);
        expect(fullRequests(), 0);
      });

      // 실패한 프로바이더 새로고침이 목록을 비웠다. 그 전에 다른 요청이 목록을 서버와
      // 맞췄더라도, 늦게 실패한 득표수 요청은 전체 목록을 다시 받아야 한다.
      test('a totals request that fails after a failed provider refresh '
          'reloads the list', () async {
        final notifier = await loaded();
        final held = Completer<int?>();
        tableGates['vote_item'] = (index) => switch (index) {
          0 => held.future,
          2 => Future.value(500),
          _ => Future.value(),
        };
        final deadline = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        await arrived(1);
        expect(await notifier.refreshVoteTotals(voteId: 1), isTrue);
        await container.refresh(asyncVoteItemListProvider(voteId: 1).future);
        expect(listed(), isEmpty);

        held.complete(500);
        await deadline;

        expect(listed(), [(10, 500), (11, 300)]);
        expect(fullRequests(), 2);
      });

      test('a late failure sends no full fetch when a later request already '
          'confirmed the list', () async {
        final notifier = await loaded();
        final held = Completer<int?>();
        tableGates['vote_item'] = (index) =>
            index == 0 ? held.future : Future.value();
        final first = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        await arrived(1);
        rows[1]['vote_total'] = 999;
        expect(await notifier.refreshVoteTotals(voteId: 1), isTrue);

        held.complete(500);
        await first;

        expect(fullRequests(), 0);
        expect(listed(), [(11, 999), (10, 500)]);
      });

      // 기다리던 전체 조회가 더 늦게 시작한 조회에 밀려 목록에 쓰지 못하게 됐다. 그
      // 조회의 전송이 끝나기를 더 기다리지 않는다.
      test('stops waiting for a full fetch once one that started later '
          'published', () async {
        final notifier = await loaded();
        final held = Completer<int?>();
        tableGates['vote_item'] = (index) =>
            index == 0 ? held.future : Future.value();
        final obsolete = Future.value(notifier.fetch(voteId: 1));
        await arrived(1);
        var done = false;
        final refreshed = notifier
            .refreshVoteTotalsOrFetch(voteId: 1)
            .then((_) => done = true);
        await pumpEventQueue();
        expect(itemRequests(), hasLength(1), reason: 'waits for the fetch');

        serve([row(10, 600), row(11, 300)]);
        await notifier.fetch(voteId: 1);
        serve([row(10, 700), row(11, 300)]);
        await pumpEventQueue();
        expect(totalsRequests(), 1, reason: 'the first fetch is obsolete');
        expect(done, isTrue);
        expect(listed(), [(10, 700), (11, 300)]);

        held.complete(null);
        await Future.wait([obsolete, refreshed]);
        expect(listed(), [(10, 700), (11, 300)]);
        expect(fullRequests(), 2);
      });

      // 더 늦게 시작한 프로바이더 새로고침이 진행 중일 때, 먼저 시작한 전체 조회가 목록에
      // 쓰면 그 새로고침을 기다리는 쪽이 옛 행으로 끝난다.
      test('a provider refresh is not completed by one that started '
          'earlier', () async {
        await loaded();
        final heldOld = Completer<int?>();
        final heldNew = Completer<int?>();
        tableGates['vote_item'] = (index) => switch (index) {
          0 => heldOld.future,
          1 => heldNew.future,
          _ => Future.value(),
        };
        serve([row(10, 700), row(11, 300)]);
        unawaited(
          container
              .refresh(asyncVoteItemListProvider(voteId: 1).future)
              .then((_) {}, onError: (_) {}),
        );
        await arrived(1);
        serve([row(10, 900), row(11, 300)]);
        var refreshed = false;
        final rebuilt = container
            .refresh(asyncVoteItemListProvider(voteId: 1).future)
            .then((_) => refreshed = true);
        await arrived(2);

        heldOld.complete(null);
        await pumpEventQueue();
        expect(refreshed, isFalse, reason: 'the refresh has no response yet');
        expect(listed(), [(10, 500), (11, 300)]);

        heldNew.complete(null);
        await rebuilt;
        await pumpEventQueue();
        expect(listed(), [(10, 900), (11, 300)]);
      });

      test('a provider refresh is not completed by a full fetch that started '
          'earlier', () async {
        final notifier = await loaded();
        final heldOld = Completer<int?>();
        final heldNew = Completer<int?>();
        tableGates['vote_item'] = (index) => switch (index) {
          0 => heldOld.future,
          1 => heldNew.future,
          _ => Future.value(),
        };
        serve([row(10, 700), row(11, 300)]);
        final earlier = Future.value(notifier.fetch(voteId: 1));
        await arrived(1);
        serve([row(10, 900), row(11, 300)]);
        var refreshed = false;
        final rebuilt = container
            .refresh(asyncVoteItemListProvider(voteId: 1).future)
            .then((_) => refreshed = true);
        await arrived(2);

        heldOld.complete(null);
        await earlier;
        await pumpEventQueue();
        expect(refreshed, isFalse, reason: 'the refresh has no response yet');
        expect(listed(), [(10, 500), (11, 300)]);

        heldNew.complete(null);
        await rebuilt;
        await pumpEventQueue();
        expect(listed(), [(10, 900), (11, 300)]);
      });

      // 직접 부른 전체 조회는 프로바이더의 future 를 끝내지 않는다. 그 조회가 진행
      // 중이어도 먼저 시작한 요청의 응답을 목록에 쓴다. 그 조회가 실패하면 그 값이 남는다.
      test('a full fetch publishes its rows while a direct full fetch that '
          'started later is in flight', () async {
        final notifier = await loaded();
        final heldOld = Completer<int?>();
        final heldNew = Completer<int?>();
        tableGates['vote_item'] = (index) => switch (index) {
          0 => heldOld.future,
          1 => heldNew.future,
          _ => Future.value(),
        };
        serve([row(10, 700), row(11, 300)]);
        final earlier = Future.value(notifier.fetch(voteId: 1));
        await arrived(1);
        final later = Future.value(notifier.fetch(voteId: 1));
        await arrived(2);

        heldOld.complete(null);
        await earlier;
        expect(listed(), [(10, 700), (11, 300)]);

        heldNew.complete(500);
        await later;
        expect(listed(), [(10, 700), (11, 300)]);
      });

      test('applies the totals response while a direct full fetch that '
          'started later is in flight', () async {
        final notifier = await loaded();
        notifier.setVoteItem(id: 10, voteTotal: 505);
        final heldTotals = Completer<int?>();
        final heldFetch = Completer<int?>();
        tableGates['vote_item'] = (index) => switch (index) {
          0 => heldTotals.future,
          1 => heldFetch.future,
          _ => Future.value(),
        };
        final rollback = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        await arrived(1);
        final later = Future.value(notifier.fetch(voteId: 1));
        await arrived(2);

        heldTotals.complete(null);
        await rollback;
        expect(listed(), [(10, 500), (11, 300)]);
        expect(totalsRequests(), 1);

        heldFetch.complete(500);
        await later;
        expect(listed(), [(10, 500), (11, 300)]);
        expect(fullRequests(), 1);
      });

      // 득표수 응답이 왔을 때 더 늦게 시작한 프로바이더 새로고침이 진행 중이다. 그
      // 응답은 쓰지 않고, 새로고침이 끝난 뒤에 가벼운 요청으로 한 번 더 받는다.
      test('waits for a provider refresh that started during the totals '
          'request', () async {
        final notifier = await loaded();
        final heldTotals = Completer<int?>();
        final heldRefresh = Completer<int?>();
        tableGates['vote_item'] = (index) => switch (index) {
          0 => heldTotals.future,
          1 => heldRefresh.future,
          _ => Future.value(),
        };
        serve([row(10, 700), row(11, 300)]);
        final deadline = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        await arrived(1);
        serve([row(10, 800), row(11, 300)]);
        var refreshed = false;
        final rebuilt = container
            .refresh(asyncVoteItemListProvider(voteId: 1).future)
            .then((_) => refreshed = true);
        await arrived(2);
        serve([row(10, 900), row(11, 300)]);

        heldTotals.complete(null);
        await pumpEventQueue();
        expect(refreshed, isFalse, reason: 'the refresh has no response yet');
        expect(listed(), [(10, 500), (11, 300)]);
        expect(itemRequests(), hasLength(2), reason: 'waits for the refresh');

        heldRefresh.complete(null);
        await Future.wait([rebuilt, deadline]);
        await pumpEventQueue();
        expect(listed(), [(10, 900), (11, 300)]);
        expect(totalsRequests(), 2);
        expect(fullRequests(), 1);
      });

      // 그 새로고침이 실패하면 목록은 빈다. 먼저 온 득표수 응답으로는 채울 수 없다.
      test('reloads the list when a provider refresh fails after the totals '
          'response arrived', () async {
        final notifier = await loaded();
        final heldTotals = Completer<int?>();
        final heldRefresh = Completer<int?>();
        tableGates['vote_item'] = (index) => switch (index) {
          0 => heldTotals.future,
          1 => heldRefresh.future,
          _ => Future.value(),
        };
        final deadline = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        await arrived(1);
        final rebuilt = container.refresh(
          asyncVoteItemListProvider(voteId: 1).future,
        );
        await arrived(2);
        heldTotals.complete(null);
        await pumpEventQueue();

        heldRefresh.complete(500);
        await Future.wait([rebuilt, deadline]);
        await pumpEventQueue();

        expect(listed(), [(10, 500), (11, 300)]);
        expect(fullRequests(), 2);
      });

      // 실패한 새로고침의 빈 목록은 Riverpod 이 조금 뒤에 상태로 쓴다. 그 사이에 온
      // 득표수 응답을 아직 남아 있는 옛 목록에 쓰고 끝내면 안 된다.
      test('reloads the list when a provider refresh fails as the totals '
          'response arrives', () async {
        final notifier = await loaded();
        final heldTotals = Completer<int?>();
        final heldRefresh = Completer<int?>();
        tableGates['vote_item'] = (index) => switch (index) {
          0 => heldTotals.future,
          1 => heldRefresh.future,
          _ => Future.value(),
        };
        final deadline = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        await arrived(1);
        final rebuilt = container.refresh(
          asyncVoteItemListProvider(voteId: 1).future,
        );
        await arrived(2);

        heldRefresh.complete(500);
        heldTotals.complete(null);
        await Future.wait([rebuilt, deadline]);
        await pumpEventQueue();

        expect(listed(), [(10, 500), (11, 300)]);
        expect(fullRequests(), 2);
      });

      // 다시 받은 응답이 왔을 때도 더 늦게 시작한 새로고침이 진행 중이다. 그 새로고침이
      // 목록을 채우면 더 받지 않는다.
      test('waits for a second provider refresh without a full fetch of its '
          'own', () async {
        final notifier = await loaded();
        final held = [for (var i = 0; i < 4; i++) Completer<int?>()];
        tableGates['vote_item'] = (index) =>
            index < held.length ? held[index].future : Future.value();
        final deadline = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        await arrived(1);
        final first = container.refresh(
          asyncVoteItemListProvider(voteId: 1).future,
        );
        await arrived(2);
        held[0].complete(null);
        await pumpEventQueue();
        held[1].complete(null);
        await first;
        await arrived(3);
        serve([row(10, 900), row(11, 300)]);
        final second = container.refresh(
          asyncVoteItemListProvider(voteId: 1).future,
        );
        await arrived(4);

        held[2].complete(null);
        await pumpEventQueue();
        expect(itemRequests(), hasLength(4), reason: 'waits for the refresh');

        held[3].complete(null);
        await Future.wait([second, deadline]);
        await pumpEventQueue();
        expect(listed(), [(10, 900), (11, 300)]);
        expect(totalsRequests(), 2);
        expect(fullRequests(), 2);
      });

      test('reloads the list when the second provider refresh fails', () async {
        final notifier = await loaded();
        final held = [for (var i = 0; i < 4; i++) Completer<int?>()];
        tableGates['vote_item'] = (index) =>
            index < held.length ? held[index].future : Future.value();
        final deadline = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        await arrived(1);
        final first = container.refresh(
          asyncVoteItemListProvider(voteId: 1).future,
        );
        await arrived(2);
        held[0].complete(null);
        await pumpEventQueue();
        held[1].complete(null);
        await first;
        await arrived(3);
        final second = container.refresh(
          asyncVoteItemListProvider(voteId: 1).future,
        );
        await arrived(4);
        held[2].complete(null);
        await pumpEventQueue();

        held[3].complete(500);
        await Future.wait([second, deadline]);
        await pumpEventQueue();
        expect(listed(), [(10, 500), (11, 300)]);
        expect(totalsRequests(), 2);
        expect(fullRequests(), 3);
      });

      // 득표수 요청이 실패했을 때 더 늦게 시작한 전체 조회가 진행 중이다. 그 조회가
      // 목록을 맞출 수 있으므로 무거운 조회를 또 보내지 않고 기다린다.
      test('a failed totals request waits for a full fetch that started '
          'later', () async {
        final notifier = await loaded();
        final heldTotals = Completer<int?>();
        final heldFetch = Completer<int?>();
        tableGates['vote_item'] = (index) => switch (index) {
          0 => heldTotals.future,
          1 => heldFetch.future,
          _ => Future.value(),
        };
        final rollback = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        await arrived(1);
        serve([row(10, 900), row(11, 300)]);
        final later = Future.value(notifier.fetch(voteId: 1));
        await arrived(2);

        heldTotals.complete(500);
        await pumpEventQueue();
        expect(fullRequests(), 1, reason: 'waits for the later fetch');

        heldFetch.complete(null);
        await Future.wait([later, rollback]);
        expect(listed(), [(10, 900), (11, 300)]);
        expect(fullRequests(), 1);
      });

      test('fetches the full list when the full fetch that started later '
          'fails after the totals request', () async {
        final notifier = await loaded();
        notifier.setVoteItem(id: 10, voteTotal: 505);
        final heldTotals = Completer<int?>();
        final heldFetch = Completer<int?>();
        tableGates['vote_item'] = (index) => switch (index) {
          0 => heldTotals.future,
          1 => heldFetch.future,
          _ => Future.value(),
        };
        final rollback = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        await arrived(1);
        final later = Future.value(notifier.fetch(voteId: 1));
        await arrived(2);

        heldTotals.complete(500);
        await pumpEventQueue();
        heldFetch.complete(500);
        await Future.wait([later, rollback]);

        expect(listed(), [(10, 500), (11, 300)]);
        expect(fullRequests(), 2);
      });

      // 득표수 응답의 후보 구성이 목록과 다를 때도 같다.
      test('a totals response with other candidates waits for a full fetch '
          'that started later', () async {
        final notifier = await loaded();
        final heldTotals = Completer<int?>();
        final heldFetch = Completer<int?>();
        tableGates['vote_item'] = (index) => switch (index) {
          0 => heldTotals.future,
          1 => heldFetch.future,
          _ => Future.value(),
        };
        rows.add(row(12, 100));
        final deadline = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        await arrived(1);
        final later = Future.value(notifier.fetch(voteId: 1));
        await arrived(2);

        heldTotals.complete(null);
        await pumpEventQueue();
        expect(fullRequests(), 1, reason: 'waits for the later fetch');

        heldFetch.complete(null);
        await Future.wait([later, deadline]);
        expect(listed(), [(10, 500), (11, 300), (12, 100)]);
        expect(fullRequests(), 1);
      });

      // 직접 부른 전체 조회가 실패해도 목록은 그대로다. 그 사이에 더 늦게 시작한 요청이
      // 맞춘 목록을 서버와 다르다고 보지 않는다.
      test('a failed full fetch leaves a list that a later request '
          'confirmed', () async {
        final notifier = await loaded();
        final heldTotals = Completer<int?>();
        final heldFetch = Completer<int?>();
        tableGates['vote_item'] = (index) => switch (index) {
          0 => heldTotals.future,
          1 => heldFetch.future,
          _ => Future.value(),
        };
        final first = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        await arrived(1);
        final direct = Future.value(notifier.fetch(voteId: 1));
        await arrived(2);
        rows[0]['vote_total'] = 900;
        expect(await notifier.refreshVoteTotals(voteId: 1), isTrue);

        heldFetch.complete(500);
        await direct;
        heldTotals.complete(500);
        await first;

        expect(listed(), [(10, 900), (11, 300)]);
        expect(fullRequests(), 1);
      });

      // 확인 요청이 실패했다. 목록의 값은 그보다 먼저 시작한 요청의 것이므로 전체 목록을
      // 다시 받는다.
      test('fetches the full list when the confirming request fails', () async {
        final notifier = await loaded();
        final held = Completer<int?>();
        tableGates['vote_item'] = (index) => switch (index) {
          0 => held.future,
          2 => Future.value(500),
          _ => Future.value(),
        };
        final deadline = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        await arrived(1);
        expect(await notifier.refreshVoteTotals(voteId: 1), isTrue);
        rows[0]['vote_total'] = 900;

        held.complete(null);
        await deadline;

        expect(listed(), [(10, 900), (11, 300)]);
        expect(totalsRequests(), 3);
        expect(fullRequests(), 1);
      });

      // 밀린 응답보다 늦게 시작한 요청이 반영한 목록이 서버의 후보 구성과 다르다. 확인
      // 요청으로는 맞출 수 없으므로 바로 전체 목록을 받는다.
      test('fetches the full list without a confirming request when the list '
          'does not match the server', () async {
        final notifier = await loaded();
        final held = Completer<int?>();
        tableGates['vote_item'] = (index) =>
            index == 0 ? held.future : Future.value();
        final deadline = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        await arrived(1);
        rows.add(row(12, 100));
        expect(await notifier.refreshVoteTotals(voteId: 1), isFalse);

        held.complete(null);
        await deadline;

        expect(listed(), [(10, 500), (11, 300), (12, 100)]);
        expect(totalsRequests(), 2);
        expect(fullRequests(), 1);
      });

      test('confirms the list with the totals request alone', () async {
        final notifier = await loaded();
        rows[1]['vote_total'] = 999;

        await notifier.refreshVoteTotalsOrFetch(voteId: 1);

        expect(listed(), [(11, 999), (10, 500)]);
        expect(totalsRequests(), 1);
        expect(fullRequests(), 0);
      });

      test('fetches the full list when the totals request fails', () async {
        final notifier = await loaded();
        rows[0]['vote_total'] = 999;
        tableGates['vote_item'] = (index) async => index == 0 ? 500 : null;

        await notifier.refreshVoteTotalsOrFetch(voteId: 1);

        expect(totalsRequests(), 1);
        expect(fullRequests(), 1);
        expect(listed(), [(10, 999), (11, 300)]);
      });

      // 전체 조회로 넘어갈 때 프로바이더를 새로 만들지 않는다. 그 조회가 실패해도
      // 목록은 남는다.
      test('keeps the list when the totals request and the full fetch '
          'both fail', () async {
        final notifier = await loaded();
        statusCodes['vote_item'] = 500;

        await notifier.refreshVoteTotalsOrFetch(voteId: 1);

        expect(totalsRequests(), 1);
        expect(fullRequests(), 1);
        expect(listed(), [(10, 500), (11, 300)]);
      });

      test('fetches the full list when the candidates differ', () async {
        final notifier = await loaded();
        rows.add(row(12, 100));

        await notifier.refreshVoteTotalsOrFetch(voteId: 1);

        expect(fullRequests(), 1);
        expect(listed(), [(10, 500), (11, 300), (12, 100)]);
      });

      test('does not fetch the full list for a disposed provider', () async {
        final notifier = await loaded();
        final totalsResponse = Completer<int?>();
        tableGates['vote_item'] = (index) =>
            index == 0 ? totalsResponse.future : Future.value();

        final result = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        container.dispose();
        totalsResponse.complete(null);
        await result;

        expect(totalsRequests(), 1);
        expect(fullRequests(), 0);
      });

      // 전체 조회를 기다리는 동안 프로바이더가 dispose 됐다. 무거운 조회를 보내지 않는다.
      test('does not fetch the full list for a provider disposed while it '
          'waits for a full fetch', () async {
        final notifier = await loaded();
        final heldTotals = Completer<int?>();
        final heldFetch = Completer<int?>();
        tableGates['vote_item'] = (index) => switch (index) {
          0 => heldTotals.future,
          1 => heldFetch.future,
          _ => Future.value(),
        };
        final rollback = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        await arrived(1);
        final later = Future.value(notifier.fetch(voteId: 1));
        await arrived(2);
        heldTotals.complete(500);
        await pumpEventQueue();

        container.dispose();
        heldFetch.complete(null);
        await Future.wait([later, rollback]);

        expect(fullRequests(), 1);
      });
    });

    // 수동 새로고침은 진행 중인 전체 조회를 기다리지 않는다. 화면이 기다리기를 멈춘
    // 조회는 끝없이 걸려 있을 수 있다 (PICNIC-3392 1단계 교차 리뷰).
    group('superseding a pending fetch', () {
      test(
        'sends a newer fetch over one in flight and drops its answer',
        () async {
          final notifier = await loaded();
          final held = Completer<int?>();
          tableGates['vote_item'] = (index) =>
              index == 0 ? held.future : Future.value();
          final earlier = Future.value(notifier.fetch(voteId: 1));
          await arrived(1);
          serve([row(10, 900), row(11, 300)]);

          await notifier.refreshVoteTotalsOrFetch(
            voteId: 1,
            override: PendingFetchOverride(on: true),
          );
          expect(listed(), [(10, 900), (11, 300)]);
          expect(totalsRequests(), 0);
          expect(fullRequests(), 2);

          held.complete(null);
          await earlier;
          expect(listed(), [
            (10, 900),
            (11, 300),
          ], reason: 'the older answer is dropped');
        },
      );

      test(
        'keeps what the pending fetch brought when the newer one fails',
        () async {
          final notifier = await loaded();
          final healthy = Completer<int?>();
          final newer = Completer<int?>();
          tableGates['vote_item'] = (index) => switch (index) {
            0 => healthy.future,
            1 => newer.future,
            _ => Future.value(),
          };
          serve([row(10, 900), row(11, 300)]);
          final pending = Future.value(notifier.fetch(voteId: 1));
          await arrived(1);
          final refreshed = notifier.refreshVoteTotalsOrFetch(
            voteId: 1,
            override: PendingFetchOverride(on: true),
          );
          await arrived(2);

          healthy.complete(null);
          await pending;
          newer.complete(500);
          await refreshed;
          expect(listed(), [(10, 900), (11, 300)]);
        },
      );

      test(
        'does not wait for a fetch started after its totals request',
        () async {
          final notifier = await loaded();
          final totals = Completer<int?>();
          final later = Completer<int?>();
          tableGates['vote_item'] = (index) => switch (index) {
            0 => totals.future,
            1 => later.future,
            _ => Future.value(),
          };
          serve([row(10, 900), row(11, 300), row(12, 100)]);
          var done = false;
          final refreshed = notifier
              .refreshVoteTotalsOrFetch(
                voteId: 1,
                override: PendingFetchOverride(on: true),
              )
              .then((_) => done = true);
          await arrived(1);
          final pending = Future.value(notifier.fetch(voteId: 1));
          await arrived(2);

          totals.complete(null);
          await pumpEventQueue();
          expect(done, isTrue);
          expect(listed(), [(10, 900), (11, 300), (12, 100)]);
          expect(fullRequests(), 2);

          later.complete(null);
          await Future.wait([pending, refreshed]);
          expect(listed(), hasLength(3));
        },
      );

      test(
        'does not wait for a build that overtook its totals request',
        () async {
          final notifier = await loaded();
          final totals = Completer<int?>();
          final build = Completer<int?>();
          tableGates['vote_item'] = (index) => switch (index) {
            0 => totals.future,
            1 => build.future,
            _ => Future.value(),
          };
          serve([row(10, 900), row(11, 300)]);
          var done = false;
          final refreshed = notifier
              .refreshVoteTotalsOrFetch(
                voteId: 1,
                override: PendingFetchOverride(on: true),
              )
              .then((_) => done = true);
          await arrived(1);
          final rebuilt = container.refresh(
            asyncVoteItemListProvider(voteId: 1).future,
          );
          await arrived(2);

          totals.complete(null);
          await pumpEventQueue();
          expect(done, isTrue);
          expect(listed(), [(10, 900), (11, 300)]);
          expect(fullRequests(), 2);

          build.complete(null);
          await Future.wait([rebuilt, refreshed]);
          await pumpEventQueue();
          expect(listed(), [(10, 900), (11, 300)]);
        },
      );

      test('stops waiting when the override turns on', () async {
        final notifier = await loaded();
        final held = Completer<int?>();
        tableGates['vote_item'] = (index) =>
            index == 0 ? held.future : Future.value();
        final earlier = Future.value(notifier.fetch(voteId: 1));
        await arrived(1);
        serve([row(10, 900), row(11, 300)]);
        final override = PendingFetchOverride();
        var done = false;
        final refreshed = notifier
            .refreshVoteTotalsOrFetch(voteId: 1, override: override)
            .then((_) => done = true);
        await pumpEventQueue();
        expect(itemRequests(), hasLength(1), reason: 'waits for the fetch');

        override.turnOn();
        await pumpEventQueue();
        expect(done, isTrue);
        expect(listed(), [(10, 900), (11, 300)]);
        expect(totalsRequests(), 0);
        expect(fullRequests(), 2);

        held.complete(null);
        await Future.wait([earlier, refreshed]);
        expect(listed(), [(10, 900), (11, 300)]);
      });

      test('an override turned on in flight also skips a later wait', () async {
        final notifier = await loaded();
        final totals = Completer<int?>();
        final later = Completer<int?>();
        tableGates['vote_item'] = (index) => switch (index) {
          0 => totals.future,
          1 => later.future,
          _ => Future.value(),
        };
        serve([row(10, 900), row(11, 300), row(12, 100)]);
        final override = PendingFetchOverride();
        var done = false;
        final refreshed = notifier
            .refreshVoteTotalsOrFetch(voteId: 1, override: override)
            .then((_) => done = true);
        await arrived(1);
        override.turnOn();
        final pending = Future.value(notifier.fetch(voteId: 1));
        await arrived(2);

        totals.complete(null);
        await pumpEventQueue();
        expect(done, isTrue);
        expect(listed(), [(10, 900), (11, 300), (12, 100)]);

        later.complete(null);
        await Future.wait([pending, refreshed]);
      });
    });

    // 수동 새로고침이 후보까지 다시 받을지 정할 때 쓴다 (PICNIC-3392 1단계).
    group('candidates age', () {
      const maxAge = Duration(minutes: 5);

      test('has no candidates before the first load', () async {
        container.listen(asyncVoteItemListProvider(voteId: 1), (_, _) {});
        final notifier = container.read(
          asyncVoteItemListProvider(voteId: 1).notifier,
        );
        expect(notifier.hasCandidatesWithin(maxAge), isFalse);
      });

      test('a load stays fresh until the max age', () async {
        final notifier = await loaded();
        now = now.add(maxAge - const Duration(milliseconds: 1));
        expect(notifier.hasCandidatesWithin(maxAge), isTrue);
        now = now.add(const Duration(milliseconds: 1));
        expect(notifier.hasCandidatesWithin(maxAge), isFalse);
      });

      test('a totals request does not reset the age', () async {
        final notifier = await loaded();
        now = now.add(const Duration(minutes: 4));
        rows[1]['vote_total'] = 999;
        expect(await notifier.refreshVoteTotals(voteId: 1), isTrue);
        now = now.add(const Duration(minutes: 1));
        expect(notifier.hasCandidatesWithin(maxAge), isFalse);
      });

      test('a fallback full fetch resets the age', () async {
        final notifier = await loaded();
        now = now.add(maxAge);
        serve([row(10, 500), row(11, 300), row(12, 100)]);
        await notifier.refreshVoteTotalsOrFetch(voteId: 1);
        expect(fullRequests(), 1);
        expect(notifier.hasCandidatesWithin(maxAge), isTrue);
      });

      test('a failed first load leaves no candidates', () async {
        statusCodes['vote_item'] = 500;
        final notifier = await loaded();
        expect(container.read(asyncVoteItemListProvider(voteId: 1)).value, []);
        expect(notifier.hasCandidatesWithin(maxAge), isFalse);
      });

      test('a failed rebuild clears the load time', () async {
        await loaded();
        statusCodes['vote_item'] = 500;
        await container.refresh(asyncVoteItemListProvider(voteId: 1).future);
        final notifier = container.read(
          asyncVoteItemListProvider(voteId: 1).notifier,
        );
        expect(container.read(asyncVoteItemListProvider(voteId: 1)).value, []);
        expect(notifier.hasCandidatesWithin(maxAge), isFalse);
      });

      test('treats a load time in the future as stale', () async {
        final notifier = await loaded();
        now = now.subtract(const Duration(minutes: 1));
        expect(notifier.hasCandidatesWithin(maxAge), isFalse);
      });

      test('a discarded full fetch response does not reset the age', () async {
        final notifier = await loaded();
        final held = Completer<int?>();
        tableGates['vote_item'] = (index) =>
            index == 0 ? held.future : Future.value();
        final earlier = Future.value(notifier.fetch(voteId: 1));
        await arrived(1);
        // 더 늦게 시작한 조회가 먼저 목록을 채운다.
        await notifier.fetch(voteId: 1);
        now = now.add(maxAge);
        held.complete(null);
        await earlier;
        expect(notifier.hasCandidatesWithin(maxAge), isFalse);
      });
    });
  });

  group('fetchVoteAchieve', () {
    late ProviderContainer container;

    setUp(() {
      setupMockSupabase({
        'vote_achieve': [
          {
            'id': 1,
            'vote_id': 1,
            'reward_id': 10,
            'order': 1,
            'amount': 100,
            'reward': {
              'id': 10,
              'title': {'ko': '포토카드'},
              'thumbnail': null,
            },
            'vote': {
              'id': 1,
              'title': {'ko': '인기 투표'},
              'vote_category': 'idol',
              'main_image': null,
              'wait_image': null,
              'result_image': null,
              'vote_content': null,
              'start_at': '2025-01-01T00:00:00Z',
              'stop_at': '2099-12-31T23:59:59Z',
              'visible_at': '2025-01-01T00:00:00Z',
              'created_at': '2025-01-01T00:00:00Z',
              'is_ended': false,
              'is_upcoming': false,
              'is_partnership': false,
              'partner': null,
              'vote_item': [],
              'reward': [],
            },
          },
        ],
      });
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
      tearDownMockSupabase();
    });

    test('fetches vote achievements from supabase', () async {
      final result = await container.read(
        fetchVoteAchieveProvider(voteId: 1).future,
      );
      expect(result, isNotNull);
      expect(result!.length, 1);
      expect(result[0].id, 1);
      expect(result[0].amount, 100);
      expect(result[0].order, 1);
      expect(result[0].reward.id, 10);
    });
  });
  group('PICNIC-2748 - request shape (query cost)', () {
    late ProviderContainer container;

    const narrowedItemColumns =
        'id,vote_id,vote_total,artist(id,name,image,artist_group(id,name,image)),artist_group(id,name,image)';

    final voteRow = {
      'id': 1,
      'title': {'ko': '주간 투표'},
      'vote_category': 'idol',
      'main_image': null,
      'wait_image': null,
      'result_image': null,
      'vote_content': null,
      'start_at': '2025-01-01T00:00:00Z',
      'stop_at': '2099-12-31T23:59:59Z',
      'visible_at': '2025-01-01T00:00:00Z',
      'created_at': '2025-01-01T00:00:00Z',
      'is_partnership': false,
      'partner': null,
      'reward': [],
    };

    String? selectOf(String table) {
      final uri = capturedMockRequests.lastWhere(
        (u) => u.path.endsWith('/rest/v1/$table'),
      );
      return uri.queryParameters['select'];
    }

    Uri requestOf(String table) => capturedMockRequests.lastWhere(
      (u) => u.path.endsWith('/rest/v1/$table'),
    );

    setUp(() {
      setupMockSupabase({
        'vote': [voteRow],
        'pic_vote': [voteRow],
        'vote_item': [],
        'pic_vote_item': [],
      });
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
      tearDownMockSupabase();
    });

    test('item list selects only the columns the UI reads', () async {
      await container.read(asyncVoteItemListProvider(voteId: 1).future);
      final select = selectOf('vote_item')!;
      expect(select, narrowedItemColumns);
      expect(select, isNot(contains('artist(*')));
      expect(select, isNot(contains('artist_group(*')));
      final uri = requestOf('vote_item');
      expect(uri.queryParameters['deleted_at'], 'is.null');
      expect(uri.queryParameters['order'], 'vote_total.desc.nullslast');
    });

    test('item list narrowing also applies to the pic portal', () async {
      await container.read(
        asyncVoteItemListProvider(voteId: 1, votePortal: VotePortal.pic).future,
      );
      expect(selectOf('pic_vote_item'), narrowedItemColumns);
    });

    test('models deserialize from narrowed columns only', () async {
      tearDownMockSupabase();
      container.dispose();
      setupMockSupabase({
        'vote_item': [
          {
            'id': 10,
            'vote_id': 1,
            'vote_total': 7,
            'artist': {
              'id': 5,
              'name': {'ko': '아티스트'},
              'image': 'a.png',
              'artist_group': {
                'id': 2,
                'name': {'ko': '그룹'},
                'image': 'g.png',
              },
            },
            'artist_group': {
              'id': 2,
              'name': {'ko': '그룹'},
              'image': 'g.png',
            },
          },
        ],
      });
      container = ProviderContainer();
      final items = await container.read(
        asyncVoteItemListProvider(voteId: 1).future,
      );
      expect(items, hasLength(1));
      expect(items.first!.artist!.name['ko'], '아티스트');
      expect(items.first!.artist!.image, 'a.png');
      expect(items.first!.artist!.artistGroup!.name['ko'], '그룹');
      expect(items.first!.artistGroup!.image, 'g.png');
    });

    test('detail page path (default) does not fetch vote items', () async {
      final result = await container.read(
        asyncVoteDetailProvider(voteId: 1).future,
      );
      final select = selectOf('vote')!;
      expect(select, isNot(contains('vote_item')));
      expect(select, contains('reward(*)'));
      expect(result, isNotNull);
      expect(result!.id, 1);
      expect(result.voteItem, isNull);
    });

    test('card path embeds only the top 3 non-deleted items', () async {
      await container.read(
        asyncVoteDetailProvider(
          voteId: 1,
          items: VoteDetailItems.top3,
        ).future,
      );
      final uri = requestOf('vote');
      final select = uri.queryParameters['select']!;
      expect(select, contains('vote_item($narrowedItemColumns)'));
      expect(select, isNot(contains('vote_item(*')));
      expect(uri.queryParameters['vote_item.order'], 'vote_total.desc.nullslast');
      expect(uri.queryParameters['vote_item.limit'], '3');
      expect(uri.queryParameters['vote_item.deleted_at'], 'is.null');
    });

    // NOTE: `all` is currently only reachable programmatically (VoteInfoCard
    // wires refresh for active only) — this is request-shape coverage, not UI.
    test('upcoming card path embeds all items, narrowed and unlimited',
        () async {
      await container.read(
        asyncVoteDetailProvider(
          voteId: 1,
          items: VoteDetailItems.all,
        ).future,
      );
      final uri = requestOf('vote');
      final select = uri.queryParameters['select']!;
      expect(select, contains('vote_item($narrowedItemColumns)'));
      expect(select, isNot(contains('vote_item(*')));
      expect(uri.queryParameters.containsKey('vote_item.limit'), isFalse);
      expect(uri.queryParameters['vote_item.order'], 'vote_total.desc.nullslast');
      expect(uri.queryParameters['vote_item.deleted_at'], 'is.null');
    });

    test('pic portal card path uses pic_vote_item', () async {
      await container.read(
        asyncVoteDetailProvider(
          voteId: 1,
          votePortal: VotePortal.pic,
          items: VoteDetailItems.top3,
        ).future,
      );
      final uri = requestOf('pic_vote');
      expect(uri.queryParameters['select'],
          contains('pic_vote_item($narrowedItemColumns)'));
      expect(uri.queryParameters['pic_vote_item.limit'], '3');
      expect(uri.queryParameters['pic_vote_item.order'], 'vote_total.desc.nullslast');
    });
  });
}
