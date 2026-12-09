import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
      container = ProviderContainer();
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

    test(
      'reports false when a full fetch started during the request',
      () async {
        final notifier = await loaded();
        final totalsResponse = Completer<int?>();
        tableGates['vote_item'] = (index) =>
            index == 0 ? totalsResponse.future : Future.value();

        final result = notifier.refreshVoteTotals(voteId: 1);
        await notifier.fetch(voteId: 1);
        totalsResponse.complete(null);

        expect(await result, isFalse);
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

      // 진행 중인 전체 조회는 이 호출보다 먼저 시작했다. 그 응답이 늦게 와도 이 호출이
      // 받은 값을 덮지 못한다.
      test(
        'replaces a full fetch in flight, whose late rows are dropped',
        () async {
          final notifier = await loaded();
          final held = Completer<int?>();
          tableGates['vote_item'] = (index) =>
              index == 0 ? held.future : Future.value();
          serve([row(10, 500), row(11, 300)]);
          final earlier = Future.value(notifier.fetch(voteId: 1));
          await arrived(1);
          serve([row(10, 900), row(11, 300)]);

          await notifier.refreshVoteTotalsOrFetch(voteId: 1);
          expect(listed(), [(10, 900), (11, 300)]);

          held.complete(null);
          await earlier;
          expect(listed(), [(10, 900), (11, 300)]);
          expect(totalsRequests(), 0);
          expect(fullRequests(), 2);
        },
      );

      test(
        'a provider refresh in flight cannot publish its rows afterwards',
        () async {
          final notifier = await loaded();
          final held = Completer<int?>();
          tableGates['vote_item'] = (index) =>
              index == 0 ? held.future : Future.value();
          serve([row(10, 500), row(11, 300)]);
          final refreshed = container.refresh(
            asyncVoteItemListProvider(voteId: 1).future,
          );
          await arrived(1);
          serve([row(10, 900), row(11, 300)]);

          await notifier.refreshVoteTotalsOrFetch(voteId: 1);
          expect(listed(), [(10, 900), (11, 300)]);

          held.complete(null);
          await refreshed;
          await pumpEventQueue();
          expect(listed(), [(10, 900), (11, 300)]);
          expect(totalsRequests(), 0);
          expect(fullRequests(), 2);
        },
      );

      test(
        'an initial load in flight cannot publish its rows afterwards',
        () async {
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

          await notifier.refreshVoteTotalsOrFetch(voteId: 1);
          expect(listed(), [(10, 900), (11, 300)]);

          held.complete(null);
          await pumpEventQueue();
          expect(listed(), [(10, 900), (11, 300)]);
        },
      );

      test('a failed initial load cannot empty the list afterwards', () async {
        final held = Completer<int?>();
        tableGates['vote_item'] = (index) =>
            index == 0 ? held.future : Future.value();
        container.listen(asyncVoteItemListProvider(voteId: 1), (_, _) {});
        final notifier = container.read(
          asyncVoteItemListProvider(voteId: 1).notifier,
        );
        await arrived(1);

        await notifier.refreshVoteTotalsOrFetch(voteId: 1);
        expect(listed(), [(10, 500), (11, 300)]);

        held.complete(500);
        await pumpEventQueue();
        expect(listed(), [(10, 500), (11, 300)]);
      });

      // 득표수 요청이 답하기 전에 더 새 전체 조회가 목록을 맡았다. 그 조회가 목록을
      // 맞추므로 전체 조회를 또 보내지 않는다.
      test('a newer full fetch stands in for the totals request it '
          'superseded', () async {
        final notifier = await loaded();
        final held = Completer<int?>();
        tableGates['vote_item'] = (index) =>
            index == 0 ? held.future : Future.value();
        final rollback = notifier.refreshVoteTotalsOrFetch(voteId: 1);
        await arrived(1);

        await notifier.fetch(voteId: 1);
        held.complete(null);
        await rollback;

        expect(totalsRequests(), 1);
        expect(fullRequests(), 1);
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

      test('fetches the full list when the list is not loaded', () async {
        container.listen(asyncVoteItemListProvider(voteId: 1), (_, _) {});
        final notifier = container.read(
          asyncVoteItemListProvider(voteId: 1).notifier,
        );

        await notifier.refreshVoteTotalsOrFetch(voteId: 1);

        expect(totalsRequests(), 0);
        // 프로바이더의 첫 조회 1번 + 되돌아간 전체 조회 1번.
        expect(fullRequests(), 2);
        expect(listed(), [(10, 500), (11, 300)]);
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
