import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:picnic_lib/core/services/agreement_service.dart';
import 'package:picnic_lib/core/services/auth/auth_owner.dart';
import 'package:picnic_lib/core/services/required_agreement_signal.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show Session, SupabaseClient;

/// 앱이 회원 화면을 동의 확인 뒤에만 열지 정한다 (PICNIC-3353).
///
/// PICNIC 앱만 켠다. 켜면 [UserInfo] 는 [MemberGateMember] 로 확인된 계정의
/// 프로필만 읽는다. TTJA 와 테스트의 기본값은 꺼짐이며 기존 동작을 그대로 둔다.
abstract final class RequiredAgreementPolicy {
  static bool enforced = false;
}

/// 지금 로그인 계정의 필수 동의 상태.
sealed class MemberGateState {
  const MemberGateState();

  /// 이 상태의 계정. 로그인하지 않았으면 null.
  String? get userId => null;
}

/// 로그인하지 않았다. 공개 화면만 쓴다.
final class MemberGateGuest extends MemberGateState {
  const MemberGateGuest();
}

/// 로그인했지만 서버 상태를 아직 모른다. 회원 화면을 열지 않는다.
final class MemberGateChecking extends MemberGateState {
  const MemberGateChecking(this.userId);

  @override
  final String userId;
}

/// 서버가 두 동의가 없다고 확인했다. 동의 화면을 보여 준다.
final class MemberGatePending extends MemberGateState {
  const MemberGatePending(this.userId);

  @override
  final String userId;
}

/// 상태를 읽지 못했다(네트워크, 형식 오류). 다시 시도하거나 로그아웃한다.
final class MemberGateUnavailable extends MemberGateState {
  const MemberGateUnavailable(this.userId);

  @override
  final String userId;
}

enum MemberInactiveReason { withdrawn, anonymous }

/// 회원으로 쓸 수 없는 계정이다(탈퇴, 익명 로그인). 로그아웃만 할 수 있다.
final class MemberGateInactive extends MemberGateState {
  const MemberGateInactive(this.userId, this.reason);

  @override
  final String userId;
  final MemberInactiveReason reason;
}

/// 서버가 두 동의를 확인한 회원이다.
final class MemberGateMember extends MemberGateState {
  const MemberGateMember(this.userId, this.status);

  @override
  final String userId;
  final RequiredAgreementStatus status;
}

final requiredAgreementGateProvider =
    NotifierProvider<RequiredAgreementGate, MemberGateState>(
      RequiredAgreementGate.new,
      name: 'requiredAgreementGate',
    );

/// [state] 가 [userId] 계정의 확인된 회원 상태인가.
bool isConfirmedMember(MemberGateState state, String? userId) =>
    userId != null && state is MemberGateMember && state.userId == userId;

/// 지금 로그인 계정([liveUserId])에게 회원 화면과 앱 내비게이터를 열어도 되는가.
/// 로그인하지 않았거나, 그 계정이 확인된 회원일 때만 true 다.
bool isMemberGateOpen(MemberGateState state, String? liveUserId) =>
    liveUserId == null || isConfirmedMember(state, liveUserId);

/// 지금 Supabase 세션의 계정. 클라이언트가 아직 없으면 null.
String? liveAuthUserId() {
  try {
    return supabase.auth.currentUser?.id;
  } on StateError {
    return null;
  }
}

/// 지금 로그인 계정에게 회원 요청을 보내도 되는가. 필수 동의 확인을 켠 앱에서만 본다.
/// 끈 앱에서는 [ref] 를 보지 않고 true 다.
///
/// 화면과 링크가 회원 읽기를 보내기 직전에 묻는다. 회원 확인이 닫혀도 회원 화면은
/// 다음 프레임에야 사라진다. 그 사이에 앞 읽기의 응답이 오면 화면의 mounted 만으로는
/// 뒤 읽기를 막지 못한다.
///
/// 확인을 켠 앱에서 [ref] 의 화면이 사라졌으면 false 다. 끈 앱에서는 그것을 보지
/// 않으므로 화면은 자신의 mounted 를 함께 묻는다. 링크는 [ref] 만 준다. 그래서 링크를
/// 시작한 화면이 읽는 사이에 사라지면, 확인을 켠 앱에서는 그 링크가 열리지 않는다.
///
/// 계정으로 묻는다. 같은 계정의 새 로그인은 구분하지 않는다. 로그인이 바뀌었는가는
/// 읽는 쪽이 따로 확인한다.
bool memberGateOpen(WidgetRef ref) {
  if (!RequiredAgreementPolicy.enforced) return true;
  if (!ref.context.mounted) return false;
  return isMemberGateOpen(
    ref.read(requiredAgreementGateProvider),
    liveAuthUserId(),
  );
}

/// 지금 로그인 계정의 필수 동의 상태를 관리한다.
///
/// 계정이 바뀌면(복원된 세션, 로그인, 계정 전환, 같은 계정의 새 로그인) 상태를
/// [MemberGateChecking] 으로 바꾸고 서버에서 다시 읽는다. 토큰 갱신은 바뀐 것이
/// 아니다. 각 확인은 세대 번호를 가지며, 더 새 확인이나 계정 전환이 있으면 늦게
/// 끝난 확인의 결과는 버린다.
class RequiredAgreementGate extends Notifier<MemberGateState> {
  SupabaseClient? _client;
  String? _userId;
  String? _sessionId;
  int _generation = 0;
  Completer<MemberGateState>? _settled;

  /// Supabase 클라이언트를 관측하고 있는가. 클라이언트가 생기기 전에 만들어졌으면
  /// false 이고, 화면이 provider 를 다시 만든다.
  bool get attached => _client != null;

  @override
  MemberGateState build() {
    _client = null;
    final SupabaseClient client;
    try {
      client = supabase;
    } on StateError {
      return const MemberGateGuest();
    }
    _client = client;
    final auth = client.auth.onAuthStateChange.listen(
      (event) => _observe(event.session),
      // 인증 오류에는 세션 정보가 담길 수 있다. 기록하지 않고 지금 세션과 맞춘다.
      onError: (Object _, StackTrace _) => _observe(client.auth.currentSession),
    );
    final rejections = RequiredAgreementSignals.rejections.listen(_onRejected);
    ref.onDispose(() {
      _generation++;
      unawaited(auth.cancel());
      unawaited(rejections.cancel());
      final settled = _settled;
      _settled = null;
      if (settled != null && !settled.isCompleted) {
        settled.complete(const MemberGateGuest());
      }
    });
    final session = client.auth.currentSession;
    _userId = session?.user.id;
    _sessionId = authSessionIdOf(session);
    return _enter(session);
  }

  /// [owner] 의 상태가 정해질 때까지 기다린다. 로그인 화면이 쓴다.
  ///
  /// 확인 중이면 그 확인의 결과를, 아니면 지금 상태를 돌려준다. 돌려받은 상태의
  /// 계정이 [owner] 가 아닐 수 있으므로 호출 측이 [owner] 를 다시 확인한다.
  Future<MemberGateState> settle(AuthOwner owner) async {
    if (!ref.mounted) return const MemberGateGuest();
    // 로그인 직후에는 세션이 바뀌었지만 그 이벤트가 아직 오지 않았을 수 있다.
    _observe(_client?.auth.currentSession);
    while (ref.mounted) {
      final current = state;
      final settled = _settled;
      if (current is! MemberGateChecking || settled == null) return current;
      await settled.future;
    }
    return const MemberGateGuest();
  }

  /// 상태를 읽지 못한 뒤 다시 시도한다.
  void retry() {
    if (!ref.mounted) return;
    final current = state;
    if (current is MemberGateUnavailable && current.userId == _userId) {
      _restart();
    }
  }

  /// 앱이 다시 앞으로 왔을 때 서버 상태를 다시 읽는다.
  ///
  /// 이미 확인된 회원은 화면을 그대로 두고 뒤에서 읽는다. 서버가 동의가 없다고 하거나
  /// 탈퇴했다고 답할 때만 닫는다. 읽지 못하면 지금 상태를 유지하고 다음 복귀 때 다시
  /// 읽는다. 닫고 확인하면 앱을 오갈 때마다(잠금 화면, 이미지 자르기, 광고) 열려 있던
  /// 화면과 창이 사라지고, 오프라인 복귀는 회원을 다시 시도 화면에 세운다.
  ///
  /// 동의 대기와 읽기 실패 상태는 닫힌 채로 처음부터 다시 확인한다.
  void recheck() {
    if (!ref.mounted) return;
    switch (state) {
      case MemberGateMember():
        // 더 새 확인이나 계정 전환이 있으면 이 읽기의 결과는 버려진다.
        final generation = ++_generation;
        scheduleMicrotask(() => _check(generation));
      case MemberGatePending() || MemberGateUnavailable():
        _restart();
      case MemberGateChecking():
        // 닫는 답만 반영하는 확인([recheckAfterFailedRequest])이 도는 동안의 복귀다. 그
        // 확인은 서버가 두 동의를 확인해도 열지 않는다. 이 복귀를 버리면 계정이 다음
        // 복귀까지 동의 화면에 남는다. 그래서 보통 확인을 새로 시작한다(앞 확인의 결과는
        // 버려진다). 보통 확인이 도는 중이면 그 확인이 답한다.
        if (_closeOnlyGeneration == _generation) _restart();
      case MemberGateGuest() || MemberGateInactive():
        break;
    }
  }

  /// 동의 화면의 요청(저장, 탈퇴)이 실패로 끝난 뒤, 그 요청을 기다리느라 건너뛴 복귀
  /// 확인을 한다.
  ///
  /// 닫는 답만 반영한다: 탈퇴한 계정이다, 서버가 이 계정을 거절한다, 읽지 못했다.
  /// 서버가 이 계정의 두 동의가 있다고 답해도 회원 화면을 열지 않고 동의 대기로 둔다.
  /// 실패한 저장 바로 뒤에 열면, 이 계정을 기다리던 이동(링크, 알림)이 저장을 확인하지
  /// 못한 채 실행된다. 회원 화면은 다음 저장이 확인되거나 다음 확인(복귀, 다시 시도,
  /// 앱 시작)이 연다.
  ///
  /// 동의 화면은 동의 대기에서만 보인다. 다른 상태에서는 [recheck] 와 같되, 읽지 못한
  /// 상태는 그대로 둔다(다시 시도는 사람이 누른다).
  void recheckAfterFailedRequest() {
    if (!ref.mounted) return;
    switch (state) {
      case MemberGatePending():
        _restart(mayOpen: false);
      case MemberGateMember():
        recheck();
      case MemberGateGuest() ||
          MemberGateChecking() ||
          MemberGateUnavailable() ||
          MemberGateInactive():
        break;
    }
  }

  /// 동의 화면에서 저장을 확인한 뒤 부른다. [owner] 가 지금 로그인이고 [status]
  /// 가 그 계정의 확인된 동의이며, 지금 상태가 그 계정의 동의 대기일 때만 회원이
  /// 된다. 그렇지 않으면 서버에서 다시 확인한다.
  bool confirmAgreed(AuthOwner owner, RequiredAgreementStatus status) {
    if (!ref.mounted ||
        !owner.isCurrent ||
        owner.userId != _userId ||
        !status.isMemberOf(owner.userId)) {
      return false;
    }
    final current = state;
    if (isConfirmedMember(current, owner.userId)) return true;
    if (current is MemberGatePending && current.userId == owner.userId) {
      _generation++;
      _set(MemberGateMember(current.userId, status));
      return true;
    }
    if (current is! MemberGateInactive && current is! MemberGateGuest) {
      _restart();
    }
    return false;
  }

  void _observe(Session? session) {
    if (!ref.mounted) return;
    final userId = session?.user.id;
    final sessionId = authSessionIdOf(session);
    // 토큰 갱신과 같은 이벤트의 재전달은 같은 계정·같은 로그인이다.
    if (userId == _userId && sessionId == _sessionId) return;
    _userId = userId;
    _sessionId = sessionId;
    RequiredAgreementSignals.advanceEpoch();
    _set(_enter(session));
  }

  /// [session] 의 확인을 새로 시작하고 첫 상태를 돌려준다.
  MemberGateState _enter(Session? session) {
    final generation = ++_generation;
    if (session == null) return const MemberGateGuest();
    final user = session.user;
    if (user.isAnonymous) {
      return MemberGateInactive(user.id, MemberInactiveReason.anonymous);
    }
    _settled ??= Completer<MemberGateState>();
    scheduleMicrotask(() => _check(generation));
    return MemberGateChecking(user.id);
  }

  /// 지금 도는 확인이 닫는 답만 반영하는 확인이면 그 확인의 세대. [recheck] 가 본다.
  int? _closeOnlyGeneration;

  /// 닫힌 채로 처음부터 다시 확인한다. [mayOpen] 이 false 면 서버가 두 동의를
  /// 확인해도 회원 화면을 열지 않고 동의 대기로 둔다([recheckAfterFailedRequest]).
  void _restart({bool mayOpen = true}) {
    final userId = _userId;
    if (userId == null) return;
    final generation = ++_generation;
    _closeOnlyGeneration = mayOpen ? null : generation;
    _settled ??= Completer<MemberGateState>();
    _set(MemberGateChecking(userId));
    scheduleMicrotask(() => _check(generation, mayOpen: mayOpen));
  }

  /// 지금 계정의 동의 상태와 탈퇴 여부를 읽어 상태를 정한다. 읽지 못하면 회원이
  /// 아니라 [MemberGateUnavailable] 이다.
  ///
  /// 이미 확인된 회원을 다시 읽은 경우([recheck])는 다르다. 서버가 아니라고 답할 때만
  /// 상태를 바꾼다. 읽지 못했거나 여전히 회원이면 지금 상태를 그대로 둔다.
  ///
  /// 서버의 답은 셋이다: 탈퇴한 계정이다, 이 계정을 거절한다, 동의가 없다. 뒤의 둘은
  /// 탈퇴 여부를 읽지 못했어도 답이다. 그때는 확인된 회원도 닫는다.
  ///
  /// 확인된 회원의 화면은 읽는 동안 열려 있다. 그래서 두 읽기 가운데 먼저 온 답이
  /// "아니다"이면 다른 읽기를 기다리지 않고 닫는다. 응답이 없는 읽기는 30초 뒤에야
  /// 끝나므로, 기다리면 그동안 회원 화면이 열려 있다.
  Future<void> _check(int generation, {bool mayOpen = true}) async {
    if (!ref.mounted || generation != _generation) return;
    final owner = AuthOwner.captureRef(ref);
    final userId = owner.userId;
    if (userId == null || userId != _userId) return;

    final statusRead = readRequiredAgreementStatus(owner);
    final standingRead = readAccountStanding(owner);
    if (isConfirmedMember(state, userId)) {
      // 이 확인이 아직 유효하고, 그 회원의 화면이 아직 열려 있는가. 먼저 온 답이 이미
      // 닫았으면 뒤에 온 답은 상태를 바꾸지 않는다(마지막 상태는 아래에서 정한다).
      bool open() =>
          ref.mounted &&
          generation == _generation &&
          owner.isCurrent &&
          isConfirmedMember(state, userId);
      unawaited(
        statusRead.then((status) {
          if (!open() || !_isNotMember(status, userId)) return;
          // 마지막 상태(동의 대기, 다시 시도, 탈퇴)는 탈퇴 여부까지 읽은 뒤 정한다.
          _settled ??= Completer<MemberGateState>();
          _set(MemberGateChecking(userId));
        }),
      );
      unawaited(
        standingRead.then((standing) {
          if (!open() || standing != AccountStandingRead.withdrawn) return;
          _set(MemberGateInactive(userId, MemberInactiveReason.withdrawn));
        }),
      );
    }

    final (status, standing) = await (statusRead, standingRead).wait;
    if (!ref.mounted || generation != _generation || !owner.isCurrent) return;
    if (status.read == AgreementStatusRead.accountChanged ||
        standing == AccountStandingRead.accountChanged) {
      // 인증 이벤트가 새 확인을 시작한다.
      return;
    }

    final confirmed = isConfirmedMember(state, userId);
    final standingFailed = standing == AccountStandingRead.failed;
    final MemberGateState next;
    if (standing == AccountStandingRead.withdrawn) {
      next = MemberGateInactive(userId, MemberInactiveReason.withdrawn);
    } else if (status.read == AgreementStatusRead.refused) {
      next = MemberGateUnavailable(userId);
    } else if (status.read == AgreementStatusRead.failed) {
      if (confirmed) return;
      next = MemberGateUnavailable(userId);
    } else if (!status.status!.isMemberOf(userId)) {
      // 탈퇴 여부를 모르는 계정에게는 동의를 받지 않는다.
      next = standingFailed
          ? MemberGateUnavailable(userId)
          : MemberGatePending(userId);
    } else if (standingFailed) {
      if (confirmed) return;
      next = MemberGateUnavailable(userId);
    } else {
      if (confirmed) return;
      next = mayOpen
          ? MemberGateMember(userId, status.status!)
          : MemberGatePending(userId);
    }
    _set(next);
  }

  /// 상태 읽기의 답이 "이 계정은 회원이 아니다"인가: 서버가 계정을 거절했거나, 답한
  /// 동의가 이 계정의 완전한 동의가 아니다. 읽지 못한 것은 답이 아니다.
  static bool _isNotMember(AgreementStatusOutcome status, String userId) =>
      status.read == AgreementStatusRead.refused ||
      (status.read == AgreementStatusRead.ok &&
          !status.status!.isMemberOf(userId));

  void _set(MemberGateState next) {
    state = next;
    if (next is MemberGateChecking) return;
    final settled = _settled;
    _settled = null;
    if (settled != null && !settled.isCompleted) settled.complete(next);
  }

  /// 보호된 요청이 필수 동의 없음으로 거절됐다. 그 요청을 보낸 계정·로그인·세대가
  /// 지금과 같을 때만 회원 화면을 닫고 다시 확인한다. 요청은 다시 보내지 않는다.
  void _onRejected(RequiredAgreementRejection rejection) {
    if (!ref.mounted || rejection.epoch != RequiredAgreementSignals.epoch) {
      return;
    }
    final live = _client?.auth.currentSession;
    if (rejection.userId != _userId || live?.user.id != rejection.userId) {
      return;
    }
    final sessionId = authSessionIdOf(live);
    if (rejection.sessionId != null &&
        (rejection.sessionId != sessionId || sessionId != _sessionId)) {
      return;
    }
    if (state is MemberGateMember) _restart();
  }
}
