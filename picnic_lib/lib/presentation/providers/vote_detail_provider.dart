// ignore_for_file: strict_top_level_inference

import 'dart:async';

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
  /// 요청(전체 조회와 득표수 요청)이 시작한 순번.
  int _requestsStarted = 0;

  /// 지금 목록의 값을 받아 온 요청의 순번. 그보다 먼저 시작한 득표수 요청의 응답은
  /// 목록에 쓰지 않는다. 늦게 온 옛 응답이 더 새 득표수를 덮지 못하게 한다.
  int _appliedRequest = 0;

  /// [_appliedRequest] 의 응답을 반영한 목록이 서버의 후보 구성과 같았는지.
  bool _appliedInSync = false;

  /// 가장 늦게 시작한 전체 조회의 순번.
  int _latestFetch = 0;

  /// 목록을 채운 전체 조회 중 가장 늦게 시작한 것의 순번. 그보다 먼저 시작한 전체
  /// 조회의 응답은 버린다.
  int _publishedFetch = 0;

  /// 응답을 기다리는 전체 조회. 순번마다, 그 조회가 성공이든 실패든 끝나면 완료된다.
  final Map<int, Completer<void>> _pendingFetches = {};

  /// 응답이 오면 목록을 채울 전체 조회 중 가장 먼저 시작한 것. 더 늦게 시작한 조회가
  /// 이미 목록을 채웠으면 그 응답은 버려지므로 세지 않는다.
  Completer<void>? get _pendingWriter {
    for (final fetch in _pendingFetches.entries) {
      if (fetch.key > _publishedFetch) return fetch.value;
    }
    return null;
  }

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
    final order = ++_requestsStarted;
    _latestFetch = order;
    final settled = _pendingFetches[order] = Completer<void>();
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
      if (!ref.mounted) return voteItemList;
      // 더 늦게 시작한 전체 조회가 이미 목록을 채웠다. build 가 돌려준 값은 Riverpod 이
      // 그대로 상태로 쓰므로, 이 조회가 build 의 것이어도 늦게 온 옛 행이 목록을 덮지
      // 않게 지금 목록을 돌려준다. 더 늦게 시작한 조회가 아직 답하지 않았거나 실패했으면
      // 이 응답을 쓴다.
      if (order < _publishedFetch) return state.value ?? voteItemList;

      state = AsyncValue.data(voteItemList);
      _publishedFetch = order;
      _appliedRequest = order;
      _appliedInSync = true;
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

      // 더 늦게 시작한 전체 조회가 목록을 맡는다. 늦게 실패한 옛 build 가 그 목록을
      // 비우지 않게 한다.
      if (ref.mounted && order != _latestFetch) {
        return state.value ?? [];
      }
      // 이 조회가 build 의 것이면 Riverpod 이 아래의 빈 목록을 상태로 쓴다. 목록이
      // 서버와 같다고 볼 수 없다.
      _appliedInSync = false;
      return [];
    } finally {
      _pendingFetches.remove(order);
      settled.complete();
    }
  }

  /// 폴링용 경량 쿼리: id, vote_total만 가져와서 기존 state를 업데이트
  ///
  /// 목록이 서버의 후보 구성과 같고, 이 요청이 시작한 뒤에 받은 득표수를 담고 있으면
  /// true 를 돌려준다. 목록이 아직 없거나, 후보 구성이 서버와 다르거나, 요청이
  /// 실패했고 그 뒤에 시작한 다른 요청도 목록을 맞추지 못했으면 false 다. 득표수만으로는
  /// 후보를 더하거나 뺄 수 없으므로, 최종 값이 필요한 호출자는
  /// [refreshVoteTotalsOrFetch] 를 쓴다.
  Future<bool> refreshVoteTotals({
    required int voteId,
    VotePortal votePortal = VotePortal.vote,
  }) async {
    final outcome = await _loadTotals(voteId: voteId, votePortal: votePortal);
    return outcome == _TotalsOutcome.inSync ||
        outcome == _TotalsOutcome.unordered;
  }

  Future<_TotalsOutcome> _loadTotals({
    required int voteId,
    required VotePortal votePortal,
  }) async {
    if (!ref.mounted) return _TotalsOutcome.gone;
    if (state.value == null) return _TotalsOutcome.outOfSync;
    final order = ++_requestsStarted;
    final voteItemTable = votePortal == VotePortal.vote
        ? 'vote_item'
        : 'pic_vote_item';
    try {
      final response = await supabase
          .from(voteItemTable)
          .select('id, vote_total')
          .eq('vote_id', voteId)
          .filter('deleted_at', 'is', null);

      if (!ref.mounted) return _TotalsOutcome.gone;
      // 더 늦게 시작한 요청의 값이 이미 목록에 있다. 이 응답은 그보다 옛 값일 수 있으므로
      // 목록에 쓰지 않는다.
      if (order < _appliedRequest) {
        return _appliedInSync
            ? _TotalsOutcome.unordered
            : _TotalsOutcome.outOfSync;
      }
      final currentList = state.value;
      if (currentList == null) return _TotalsOutcome.outOfSync;

      final totalsMap = <int, int>{};
      for (final row in response) {
        totalsMap[row['id'] as int] = (row['vote_total'] as int?) ?? 0;
      }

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
      _appliedRequest = order;
      _appliedInSync = sameCandidates;
      final outcome = sameCandidates
          ? _TotalsOutcome.inSync
          : _TotalsOutcome.outOfSync;

      // Nothing actually changed since last poll: do NOT reassign state.
      // Keeping the same list identity prevents the 1Hz rebuild storm —
      // ref.watch consumers see an identical AsyncValue and skip rebuilding.
      if (changedIds.isEmpty) {
        return outcome;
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
      return outcome;
    } catch (e, s) {
      logger.e('[VoteItems] refreshVoteTotals error', error: e, stackTrace: s);
      if (!ref.mounted) return _TotalsOutcome.gone;
      // 더 늦게 시작한 요청이 이미 목록을 서버와 맞췄다.
      if (order < _appliedRequest && _appliedInSync) {
        return _TotalsOutcome.inSync;
      }
      return _TotalsOutcome.outOfSync;
    }
  }

  /// 득표수만 다시 받는다. 그것으로 목록을 서버와 맞추지 못하면 전체 목록을 다시
  /// 받는다.
  ///
  /// 후보 구성은 그대로이고 득표수만 바뀌는 시점(투표 마감, 투표 실패 뒤 되돌리기)에
  /// 쓴다. 후보 전체 조회는 후보 수만큼 무겁다 (PICNIC-3392).
  ///
  /// 성공하면 목록은 이 호출이 시작한 뒤에 서버가 답한 값이다. 득표수 요청이 실패하면
  /// 전체 목록을 다시 받고, 그것도 실패하면 목록을 그대로 둔다.
  Future<void> refreshVoteTotalsOrFetch({
    required int voteId,
    VotePortal votePortal = VotePortal.vote,
  }) async {
    var outcome = await _loadTotalsAfterFetches(
      voteId: voteId,
      votePortal: votePortal,
    );
    if (outcome == _TotalsOutcome.unordered) {
      // 이 응답보다 늦게 시작한 요청의 값이 목록에 있다. 재시도로 늦게 서버에 닿은
      // 요청의 응답이면 이쪽이 더 새 값이다. 어느 쪽이 새 값인지 알 수 없으므로 가벼운
      // 요청으로 한 번 더 받는다. 그 응답도 밀리면, 목록의 값은 이 확인 요청보다 늦게
      // 시작한 요청의 것이다.
      outcome = await _loadTotalsAfterFetches(
        voteId: voteId,
        votePortal: votePortal,
      );
    }
    // 듣는 화면이 없으면([_TotalsOutcome.gone]) 결과도 버려진다.
    if (outcome != _TotalsOutcome.outOfSync) return;
    await fetch(voteId: voteId, votePortal: votePortal);
  }

  /// 목록을 채울 전체 조회가 모두 끝난 뒤에 득표수를 받는다.
  ///
  /// 진행 중인 전체 조회는 이 요청보다 먼저 시작했다. 그 응답이 이 요청의 응답보다 늦게
  /// 오면 옛 값으로 목록을 덮는다. 그 조회를 새 전체 조회로 바꾸지 않고 기다린다.
  Future<_TotalsOutcome> _loadTotalsAfterFetches({
    required int voteId,
    required VotePortal votePortal,
  }) async {
    while (ref.mounted) {
      final writer = _pendingWriter;
      if (writer == null) break;
      await writer.future;
    }
    return _loadTotals(voteId: voteId, votePortal: votePortal);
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

/// 득표수 요청 한 번의 결과.
enum _TotalsOutcome {
  /// 응답을 목록에 반영했고 후보 구성이 서버와 같다. 또는 요청은 실패했지만 더 늦게
  /// 시작한 요청이 이미 목록을 서버와 맞췄다.
  inSync,

  /// 득표수만으로는 목록을 서버와 맞추지 못했다. 전체 목록이 필요하다.
  outOfSync,

  /// 응답을 목록에 쓰지 않았다. 더 늦게 시작한 요청의 값이 이미 목록에 있고 그 목록은
  /// 서버의 후보 구성과 같았다. 두 응답 중 어느 쪽이 더 새 값인지는 알 수 없다.
  unordered,

  /// 프로바이더가 dispose 됐다.
  gone,
}
