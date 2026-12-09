// ignore_for_file: strict_top_level_inference

import 'package:picnic_lib/core/utils/logger.dart';
import 'package:picnic_lib/data/models/vote/vote.dart';
import 'package:picnic_lib/presentation/pages/vote/vote_detail_helper.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'vote_list_provider.dart';

part '../../generated/providers/vote_detail_provider.g.dart';

/// 투표 화면이 실제로 읽는 후보(item) 컬럼. artist / artist_group 은 이름·이미지·
/// id 만 쓴다(`*` 로 받던 22+10 컬럼은 화면에서 읽지 않는다 — PICNIC-2748).
const String _voteItemColumns =
    'id,vote_id,vote_total,artist(id,name,image,artist_group(id,name,image)),artist_group(id,name,image)';

/// [AsyncVoteDetail] 이 vote 와 함께 내려받을 후보(item) 범위.
enum VoteDetailItems {
  /// 후보를 받지 않는다 — 상세 페이지 경로(후보는 [AsyncVoteItemList] 가 받는다).
  none,

  /// vote_total 내림차순 상위 3개(삭제 제외) — 진행중/종료 카드 갱신 경로.
  top3,

  /// 삭제되지 않은 전체 후보 — upcoming 카드의 썸네일 그리드 경로.
  all,
}

@riverpod
class AsyncVoteDetail extends _$AsyncVoteDetail {
  @override
  Future<VoteModel?> build({
    required int voteId,
    VotePortal votePortal = VotePortal.vote,
    VoteDetailItems items = VoteDetailItems.none,
  }) async {
    return fetch(voteId: voteId, votePortal: votePortal, items: items);
  }

  Future<VoteModel?> fetch({
    required int voteId,
    VotePortal votePortal = VotePortal.vote,
    VoteDetailItems items = VoteDetailItems.none,
  }) async {
    final voteTable = votePortal == VotePortal.vote ? 'vote' : 'pic_vote';
    final voteItemTable = votePortal == VotePortal.vote
        ? 'vote_item'
        : 'pic_vote_item';

    try {
      final startedAt = DateTime.now();
      logger.d('[VoteDetail] fetch start voteId=$voteId portal=$votePortal');
      final itemSelect = items == VoteDetailItems.none
          ? ''
          : '$voteItemTable($_voteItemColumns), ';
      var query = supabase
          .from(voteTable)
          .select(
            'id, main_image, title, start_at, stop_at, visible_at, vote_category, area, is_partnership, partner, ${itemSelect}reward(*)',
          )
          .eq('id', voteId);
      if (items != VoteDetailItems.none) {
        query = query.filter('$voteItemTable.deleted_at', 'is', null);
      }
      dynamic ordered = query;
      if (items != VoteDetailItems.none) {
        ordered = query.order(
          'vote_total',
          referencedTable: voteItemTable,
          ascending: false,
        );
      }
      if (items == VoteDetailItems.top3) {
        ordered = ordered.limit(3, referencedTable: voteItemTable);
      }
      final Map<String, dynamic> response = await ordered.single();

      final now = DateTime.now().toUtc();

      // Add a new field to indicate if the current time is after end_at
      response['is_ended'] = now.isAfter(DateTime.parse(response['stop_at']));
      response['is_upcoming'] = now.isBefore(
        DateTime.parse(response['start_at']),
      );

      final result = VoteModel.fromJson(response);
      final elapsedMs = DateTime.now().difference(startedAt).inMilliseconds;
      logger.d(
        '[VoteDetail] fetch success voteId=$voteId portal=$votePortal in ${elapsedMs}ms',
      );
      return result;
    } catch (e, s) {
      final elapsedMs = DateTime.now()
          .difference(DateTime.now())
          .inMilliseconds;
      logger.e(
        '[VoteDetail] fetch error voteId=$voteId portal=$votePortal in ${elapsedMs}ms',
        error: e,
        stackTrace: s,
      );
      Sentry.captureException(e, stackTrace: s);
    }
    return null;
  }
}

@riverpod
class AsyncVoteItemList extends _$AsyncVoteItemList {
  int _fetchGeneration = 0;

  @override
  FutureOr<List<VoteItemModel?>> build({
    required int voteId,
    VotePortal votePortal = VotePortal.vote,
  }) async {
    return fetch(voteId: voteId, votePortal: votePortal);
  }

  FutureOr<List<VoteItemModel?>> fetch({
    required int voteId,
    VotePortal votePortal = VotePortal.vote,
  }) async {
    final generation = ++_fetchGeneration;
    final voteItemTable = votePortal == VotePortal.vote
        ? 'vote_item'
        : 'pic_vote_item';
    try {
      final startedAt = DateTime.now();
      // logger.d('[VoteItems] fetch start voteId=$voteId portal=$votePortal');
      final response = await supabase
          .from(voteItemTable)
          .select(_voteItemColumns)
          .eq('vote_id', voteId)
          .filter('deleted_at', 'is', null)
          .order('vote_total', ascending: false);

      List<VoteItemModel> voteItemList = List<VoteItemModel>.from(
        response.map((e) => VoteItemModel.fromJson(e)),
      );

      // async 작업 후 provider가 dispose되었는지 확인
      if (!ref.mounted || generation != _fetchGeneration) return voteItemList;

      state = AsyncValue.data(voteItemList);
      final elapsedMs = DateTime.now().difference(startedAt).inMilliseconds;
      logger.d(
        '[VoteItems] fetch success voteId=$voteId count=${voteItemList.length} portal=$votePortal in ${elapsedMs}ms',
      );
      return voteItemList;
    } catch (e, s) {
      logger.e(
        '[VoteItems] fetch error voteId=$voteId portal=$votePortal',
        error: e,
        stackTrace: s,
      );
      Sentry.captureException(e, stackTrace: s);

      return [];
    }
  }

  /// 폴링용 경량 쿼리: id, vote_total만 가져와서 기존 state를 업데이트
  ///
  /// 목록의 후보와 득표수가 서버와 같아졌으면 true 를 돌려준다. 목록이 아직 없거나,
  /// 요청이 실패했거나, 그 사이 전체 조회가 시작됐거나, 후보 구성이 서버와 다르면
  /// false 다. 득표수만으로는 후보를 더하거나 뺄 수 없으므로, 최종 값이 필요한
  /// 호출자는 false 일 때 [fetch] 로 전체 목록을 다시 받는다
  /// ([refreshVoteTotalsOrFetch]).
  Future<bool> refreshVoteTotals({
    required int voteId,
    VotePortal votePortal = VotePortal.vote,
  }) async {
    if (!ref.mounted || state.value == null) return false;
    final generation = _fetchGeneration;
    final voteItemTable = votePortal == VotePortal.vote
        ? 'vote_item'
        : 'pic_vote_item';
    try {
      final response = await supabase
          .from(voteItemTable)
          .select('id, vote_total')
          .eq('vote_id', voteId)
          .filter('deleted_at', 'is', null);

      if (!ref.mounted || generation != _fetchGeneration || state.value == null) {
        return false;
      }

      final totalsMap = <int, int>{};
      for (final row in response) {
        totalsMap[row['id'] as int] = (row['vote_total'] as int?) ?? 0;
      }

      final currentList = state.value!;
      // 후보 id 는 겹치지 않으므로, 개수가 같고 목록의 모든 id 가 응답에 있으면
      // 두 구성은 같다.
      final sameCandidates =
          currentList.length == totalsMap.length &&
          currentList.every(
            (item) => item != null && totalsMap.containsKey(item.id),
          );
      final changedIds = VoteDetailHelper.diffChangedItemIds(
        currentList,
        totalsMap,
      );

      // Nothing actually changed since last poll: do NOT reassign state.
      // Keeping the same list identity prevents the 1Hz rebuild storm —
      // ref.watch consumers see an identical AsyncValue and skip rebuilding.
      if (changedIds.isEmpty) {
        return sameCandidates;
      }

      // Reuse unchanged item object identities; only copyWith the changed
      // ones. (VoteItemModel is freezed: copyWith allocates a new instance,
      // so we avoid it for items that didn't move.)
      final updatedList =
          currentList.map<VoteItemModel>((item) {
            if (item != null && changedIds.contains(item.id)) {
              return item.copyWith(voteTotal: totalsMap[item.id]);
            }
            return item!;
          }).toList()..sort((a, b) {
            final voteDiff = (b.voteTotal ?? 0).compareTo(a.voteTotal ?? 0);
            if (voteDiff != 0) return voteDiff;
            return a.id.compareTo(b.id);
          });

      state = AsyncValue.data(updatedList);
      return sameCandidates;
    } catch (e, s) {
      logger.e('[VoteItems] refreshVoteTotals error', error: e, stackTrace: s);
      return false;
    }
  }

  /// 득표수만 다시 받는다. 그것으로 목록을 서버와 맞추지 못하면 전체 목록을 다시
  /// 받는다.
  ///
  /// 후보 구성은 그대로이고 득표수만 바뀌는 시점(투표 마감, 투표 실패 뒤 되돌리기)에
  /// 쓴다. 후보 전체 조회는 후보 수만큼 무겁다 (PICNIC-3392).
  Future<void> refreshVoteTotalsOrFetch({
    required int voteId,
    VotePortal votePortal = VotePortal.vote,
  }) async {
    if (await refreshVoteTotals(voteId: voteId, votePortal: votePortal)) return;
    // 듣는 화면이 없으면 전체 조회의 결과도 버려진다.
    if (!ref.mounted) return;
    await fetch(voteId: voteId, votePortal: votePortal);
  }

  setVoteItem({required int id, required int voteTotal}) {
    try {
      if (!ref.mounted || state.value == null) return;

      final updatedList =
          state.value!.map<VoteItemModel>((item) {
            if (item != null && item.id == id) {
              return item.copyWith(voteTotal: voteTotal);
            }
            return item!;
          }).toList()..sort((a, b) {
            final voteDiff = (b.voteTotal ?? 0).compareTo(a.voteTotal ?? 0);
            if (voteDiff != 0) return voteDiff;
            return a.id.compareTo(b.id);
          });

      state = AsyncValue.data(updatedList);

      logger.i('Updated vote item in state: $id with voteTotal: $voteTotal');
    } catch (e, s) {
      logger.e('error', error: e, stackTrace: s);
      rethrow;
    }
  }
}

@riverpod
Future<List<VoteAchieve>?> fetchVoteAchieve(ref, {required int voteId}) async {
  try {
    final response = await supabase
        .from('vote_achieve')
        .select('id, vote_id, reward_id, order, amount, reward(*), vote(*)')
        .eq('vote_id', voteId)
        .order('order', ascending: true);

    return response.map<VoteAchieve>((e) => VoteAchieve.fromJson(e)).toList();
  } catch (e, s) {
    logger.e(s, stackTrace: s);
    Sentry.captureException(e, stackTrace: s);

    return null;
  }
}
