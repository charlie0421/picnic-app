import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show Session, SupabaseClient;

/// 현재 Supabase 클라이언트. 초기화되지 않았으면 null.
SupabaseClient? _authClient() {
  try {
    return supabase;
  } on StateError {
    return null;
  }
}

/// 이 ProviderScope 가 관측한 계정 전환 횟수.
///
/// 컨테이너당 하나이고 컨테이너와 함께 구독을 해제한다. 다이얼로그마다
/// 리스너를 붙이지 않으므로 barrier 로 닫힌 다이얼로그가 리스너를 남기지 않는다.
/// 사용자 ID 가 바뀔 때만 센다 - 같은 계정의 토큰 갱신과 리플레이는 전환이
/// 아니다.
final class _AuthTransitions {
  _AuthTransitions(this.client);

  final SupabaseClient? client;
  int count = 0;

  /// 마지막으로 관측한 계정.
  String? current;

  void observe(String? userId) {
    if (userId == current) return;
    current = userId;
    count++;
  }

  /// 컨테이너와 함께 폐기되면 true. 이 tracker 로 잡은 소유자는 무효가 된다.
  bool disposed = false;

  /// 소유자가 끝나기를 기다리는 일.
  final Set<_WhenEnded> waiting = {};

  void runEnded() {
    for (final w in waiting.toList()) {
      if (w.owner.isCurrent || !waiting.remove(w)) continue;
      w.action();
    }
  }
}

final class _WhenEnded {
  _WhenEnded(this.owner, this.action);

  final AuthOwner owner;
  final void Function() action;
}

final _authTransitionsProvider = Provider<_AuthTransitions>((ref) {
  final client = _authClient();
  final tracker = _AuthTransitions(client);
  if (client == null) return tracker;
  tracker.current = client.auth.currentUser?.id;
  final events = client.auth.onAuthStateChange.listen(
    (state) {
      tracker
        ..observe(state.session?.user.id)
        ..runEnded();
    },
    // 인증 오류에는 세션 정보가 담길 수 있다. 기록하지 않고 마지막 상태를 유지한다.
    onError: (Object _, StackTrace _) {},
  );
  ref.onDispose(() {
    tracker.disposed = true;
    tracker.waiting.clear();
    events.cancel();
  });
  return tracker;
}, name: 'withdrawnUserGuardAuthTransitions');

/// 한 번의 확인을 요청한 계정, 그때의 세션 인스턴스, 그때까지의 계정 전환 횟수.
final class AuthOwner {
  AuthOwner._(this._tracker, this._session, this._count)
    : userId = _session?.user.id,
      _sessionId = _sessionIdOf(_session);

  /// [session] 을 주면 그 세션의 소유자다. 이미 다른 세션으로 바뀌었으면 처음부터
  /// [isCurrent] 가 false 다. 주지 않으면 지금 세션의 소유자다.
  factory AuthOwner.capture(ProviderContainer container, {Session? session}) =>
      AuthOwner._captureWith(
        () => container.read(_authTransitionsProvider),
        () => container.invalidate(_authTransitionsProvider),
        session,
      );

  /// provider 안에서 잡는다. [AuthOwner.capture] 와 같은 tracker 를 쓴다.
  factory AuthOwner.captureRef(Ref ref, {Session? session}) =>
      AuthOwner._captureWith(
        () => ref.read(_authTransitionsProvider),
        () => ref.invalidate(_authTransitionsProvider),
        session,
      );

  factory AuthOwner._captureWith(
    _AuthTransitions Function() read,
    void Function() invalidate,
    Session? session,
  ) {
    var tracker = read();
    if (!identical(tracker.client, _authClient())) {
      // 클라이언트가 바뀌었으면 이전 구독을 해제하고 지금 클라이언트를 관측한다.
      invalidate();
      tracker = read();
    }
    // 로그인 직후에는 세션이 이미 바뀌었지만 그 이벤트가 아직 오지 않았다. 지금 반영해
    // 두지 않으면 곧 도착할 자기 로그인의 이벤트가 이 소유자를 무효로 만든다.
    final now = tracker.client?.auth.currentSession;
    tracker.observe(now?.user.id);
    return AuthOwner._(tracker, session ?? now, tracker.count);
  }

  final _AuthTransitions _tracker;

  /// 잡은 시점의 로그인 계정. 로그인하지 않았으면 null.
  final String? userId;

  /// 비교에만 쓴다. 세션 내용은 읽거나 기록하지 않는다.
  final Session? _session;

  /// 로그인마다 다르고 토큰 갱신에는 같은 값. 토큰에 없으면 null.
  final String? _sessionId;
  final int _count;

  /// 이 소유자를 잡은 ProviderScope 가 폐기됐는지. 폐기됐으면 그 컨테이너를 읽지 않는다.
  bool get isScopeDisposed => _tracker.disposed;

  /// 같은 클라이언트에서, 관측된 전환 없이, 같은 사용자가 로그인해 있는지.
  /// tracker 가 폐기됐으면(컨테이너 폐기 포함) 언제나 false.
  bool get isCurrent {
    final client = _authClient();
    return !_tracker.disposed &&
        identical(client, _tracker.client) &&
        _tracker.count == _count &&
        client?.auth.currentUser?.id == userId &&
        _isSameLogin(_sessionIdOf(client?.auth.currentSession));
  }

  /// 이 소유자가 아직 지금 로그인이면 그 세션의 접근 토큰, 아니면 null.
  ///
  /// 계정을 바꿔 쓰면 안 되는 요청에 직접 싣는다. SDK 는 요청을 보내기 직전에
  /// "지금 세션"의 토큰을 고르므로, 토큰 갱신을 기다리는 사이 로그인이 바뀌면 다른
  /// 계정의 토큰이 실린다. 값은 요청 머리에만 쓰고 기록하지 않는다.
  String? get accessToken {
    if (!isCurrent) return null;
    final session = _tracker.client?.auth.currentSession;
    return session?.user.id == userId ? session?.accessToken : null;
  }

  /// 세션 ID 가 없는 토큰은 비교할 수 없다. 그때는 계정과 전환 횟수로만 판단한다.
  bool _isSameLogin(String? sessionId) =>
      sessionId == null || _sessionId == null || sessionId == _sessionId;

  /// 이 소유자가 끝나면(로그아웃, 다른 계정, 같은 계정의 새 로그인) [action] 을 한 번
  /// 부른다. 토큰 갱신은 끝이 아니다. 돌려준 함수를 부르면 기다리지 않는다.
  void Function() whenEnded(void Function() action) {
    final entry = _WhenEnded(this, action);
    _tracker.waiting.add(entry);
    return () => _tracker.waiting.remove(entry);
  }

  /// 확인 이후 세션 인스턴스가 바뀌었는지. 같은 계정의 토큰 갱신도, 이벤트가
  /// 아직 전달되지 않은 계정 전환도 여기서는 같아 보인다.
  bool get sessionChanged =>
      !identical(_tracker.client?.auth.currentSession, _session);

  /// 한 프레임을 기다린다. gotrue 는 세션을 바꾸는 턴에 이벤트를 microtask 로
  /// 예약하므로, 그 사이 예약된 인증 이벤트는 프레임 전에 [_tracker] 에 전달된다.
  /// 기다린 뒤에는 호출 측이 [isCurrent] 와 수명을 다시 확인해야 한다.
  Future<void> letQueuedAuthEventsArrive() =>
      SchedulerBinding.instance.endOfFrame;

  /// await 뒤에 쓰는 [isCurrent]. 세션이 바뀌었으면 큐에 든 인증 이벤트가 전달될
  /// 때까지 한 턴을 기다린 뒤 판단한다(A → B → A). 프레임에 의존하지 않는다.
  Future<bool> stillCurrent() async {
    if (isCurrent && sessionChanged) {
      await Future<void>.delayed(Duration.zero);
    }
    return isCurrent;
  }
}

/// [session] 접근 토큰의 `session_id`. 같은 계정의 새 로그인과 토큰 갱신을 구분한다.
/// 비교에만 쓴다.
String? authSessionIdOf(Session? session) => _sessionIdOf(session);

/// 한 번의 로그인. 계정과, 토큰에서 읽은 세션 ID(토큰에 없으면 null).
///
/// [AuthOwner] 를 잡을 ProviderScope 가 없는 곳(링크 줄, 알림 탭)에서 "그때 그
/// 로그인이 아직 지금 로그인인가"를 비교하는 데 쓴다. 비교에만 쓰고 기록하지 않는다.
typedef AuthLogin = ({String userId, String? sessionId});

/// 지금 로그인. 로그인하지 않았거나 클라이언트가 아직 없으면 null.
AuthLogin? liveAuthLogin() {
  final session = _authClient()?.auth.currentSession;
  if (session == null) return null;
  return (userId: session.user.id, sessionId: _sessionIdOf(session));
}

/// 지금 로그인의 접근 토큰. 로그인하지 않았으면 null.
///
/// [liveAuthLogin] 과 같은 턴에 읽어, 그 로그인의 요청에 직접 싣는 데 쓴다. 값은 요청
/// 머리에만 쓰고 기록하지 않는다.
String? liveAuthAccessToken() =>
    _authClient()?.auth.currentSession?.accessToken;

/// [a] 와 [b] 가 같은 로그인인가. 토큰 갱신은 같은 로그인이다. 로그아웃, 다른 계정,
/// 같은 계정의 새 로그인은 다른 로그인이다. 세션 ID 를 모르는 쪽이 있으면 계정만
/// 비교한다.
bool isSameAuthLogin(AuthLogin? a, AuthLogin? b) {
  if (a == null || b == null) return a == null && b == null;
  return a.userId == b.userId &&
      (a.sessionId == null ||
          b.sessionId == null ||
          a.sessionId == b.sessionId);
}

/// SDK 가 요청을 보내기 직전에 갱신하고 그 갱신을 기다리는 토큰인가.
///
/// SDK 의 기준 그대로다([Session.isExpired]: 기기의 시계로 만료까지 30초가 남지
/// 않았다). 직접 실은 토큰은 SDK 가 기다린 뒤에도 바뀌지 않는다. 그래서 이런 토큰은
/// 싣기 전에 갱신한다([refreshShortLivedAccessToken]).
///
/// 테스트만 바꾼다. 운영에서는 이 판단과 SDK 의 판단이 같은 기준이다. 이 코드가 토큰을
/// 실은 요청에서 SDK 만 갱신을 기다리는 일은 두 경우다. 두 판단 사이에 시각이 30초
/// 경계를 넘은 때, 그리고 갱신으로 받은 토큰이 기기의 시계로는 여전히 만료가 가까운
/// 때다(시계가 서버보다 앞선 기기, [_refreshedTokenHasLife]). 테스트는 이 값을 바꿔
/// 첫 경우를 만든다.
@visibleForTesting
bool Function(Session session) sdkWaitsToRefresh = _sdkWaitsToRefresh;

bool _sdkWaitsToRefresh(Session session) => session.isExpired;

/// [sdkWaitsToRefresh] 를 원래 기준으로 되돌린다.
@visibleForTesting
void resetSdkWaitsToRefresh() => sdkWaitsToRefresh = _sdkWaitsToRefresh;

/// SDK 가 토큰의 만료 앞에 두는 여유([Session.isExpired] 의 기준). SDK 가 이 값을
/// 내보내지 않아 여기에 적는다. 테스트가 SDK 의 값과 같은지 확인한다.
@visibleForTesting
const sdkExpiryMargin = Duration(seconds: 30);

/// 방금 갱신해 받은 토큰에 SDK 의 여유보다 긴 수명이 있는가.
///
/// 서버가 갱신 응답에 적은 수명(`expires_in`)으로 묻는다. 기기의 시계로 묻지 않는다.
/// 시계가 서버보다 토큰의 수명 가까이(수명에서 30초를 뺀 것보다 더) 앞선 기기에서는
/// 새 토큰도 [Session.isExpired] 다. 그 기기에서 SDK 는 요청마다 갱신하고 그 토큰으로
/// 보내며, 서버는 자기 시계로 받아들인다. 기기의 시계로 물으면 그 기기에서는 토큰을
/// 직접 싣는 요청을 하나도 보낼 수 없다. 그 기기에서는 이 코드가 갱신한 뒤에 SDK 도
/// 보내기 직전에 한 번 더 갱신한다(요청 하나에 갱신이 차례로 두 번이다).
///
/// 서버가 수명을 적지 않았으면 알 수 없으므로 true 다.
bool _refreshedTokenHasLife(Session refreshed) {
  final life = refreshed.expiresIn;
  return life == null || life > sdkExpiryMargin.inSeconds;
}

/// 접근 토큰을 요청에 직접 싣기 전에 부른다. 지금 세션의 토큰이 SDK 가 갱신을 기다리는
/// 토큰([sdkWaitsToRefresh])이면 먼저 갱신한다.
///
/// 갱신은 SDK 가 같은 요청에 스스로 시작하는 때에만 시작한다. 그보다 일찍 시작하지
/// 않는다. 이 코드만 시작한 갱신의 응답이 늦게 오면, 그 사이 로그인한 다른 계정의
/// 세션을 SDK 가 그 응답으로 덮어쓰거나 지운다.
///
/// 실을 수 있는 토큰이 있으면 true 다. 갱신하지 못했으면 false 다. 그 토큰이 아직
/// 만료 전이어도 false 다. 갱신으로 받은 토큰의 수명이 SDK 의 여유보다 길지 않아도
/// false 다(SDK 가 보내기 직전에 갱신을 다시 기다리고, 그 사이 만료될 수 있다).
/// 로그인하지 않았으면 true 다. 기다리는 사이 로그인이 바뀔 수 있으므로 호출한 쪽이
/// 로그인을 다시 확인한다. 오류 내용은 기록하지 않는다.
///
/// false 일 때 쓰기는 보내지 않는다. 읽기는 그 토큰이 만료 전이면 보낸다
/// ([liveAccessTokenNotPastEnd]).
Future<bool> refreshShortLivedAccessToken({required Duration timeout}) async {
  final auth = _authClient()?.auth;
  final session = auth?.currentSession;
  if (auth == null || session == null || !sdkWaitsToRefresh(session)) {
    return true;
  }
  try {
    await auth.refreshSession().timeout(timeout);
  } catch (_) {
    return false;
  }
  final refreshed = auth.currentSession;
  return refreshed == null || _refreshedTokenHasLife(refreshed);
}

/// 지금 세션의 접근 토큰이 기기의 시계로 아직 만료 전인가. 여유를 두지 않는다.
///
/// 토큰을 갱신하지 못한 읽기가 묻는다([refreshShortLivedAccessToken] 이 false 인 때).
/// SDK 가 스스로 보내는 요청에 쓰는 기준과 같다: 갱신에 실패하면 만료 전인 토큰으로
/// 보내고, 만료된 토큰으로는 보내지 않는다. 그래서 인증 서버만 잠시 답하지 않는 동안에도
/// 남은 수명으로 읽는다.
///
/// 직접 실은 토큰은 SDK 가 바꾸지 않는다. SDK 는 그 요청을 보내기 직전에 갱신을 한 번
/// 더 기다리므로(이 토큰은 SDK 가 갱신을 기다리는 토큰이다) 요청은 그만큼 늦게
/// 나간다. 그 사이 토큰이 만료되면 SDK 가 보내지 않거나 서버가 거절한다.
///
/// 쓰기는 이 기준을 쓰지 않는다(갱신하지 못하면 보내지 않는다). 만료 시각을 모르면
/// true 다(SDK 와 같다). 로그인하지 않았으면 false 다.
bool liveAccessTokenNotPastEnd() {
  final session = _authClient()?.auth.currentSession;
  if (session == null) return false;
  final expiresAt = session.expiresAt;
  return expiresAt == null ||
      !clock.now().isAfter(
        DateTime.fromMillisecondsSinceEpoch(expiresAt * 1000),
      );
}

/// 접근 토큰의 `session_id`. 같은 계정의 새 로그인과 토큰 갱신을 구분한다.
String? _sessionIdOf(Session? session) {
  final parts = session?.accessToken.split('.');
  if (parts == null || parts.length != 3) return null;
  try {
    final payload = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    );
    return payload is Map ? payload['session_id'] as String? : null;
  } catch (_) {
    return null;
  }
}
