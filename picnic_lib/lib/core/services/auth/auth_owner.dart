import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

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
}

final _authTransitionsProvider = Provider<_AuthTransitions>((ref) {
  final client = _authClient();
  final tracker = _AuthTransitions(client);
  if (client == null) return tracker;
  tracker.current = client.auth.currentUser?.id;
  final events = client.auth.onAuthStateChange.listen(
    (state) {
      tracker.observe(state.session?.user.id);
    },
    // 인증 오류에는 세션 정보가 담길 수 있다. 기록하지 않고 마지막 상태를 유지한다.
    onError: (Object _, StackTrace _) {},
  );
  ref.onDispose(() {
    tracker.disposed = true;
    events.cancel();
  });
  return tracker;
}, name: 'withdrawnUserGuardAuthTransitions');

/// 한 번의 확인을 요청한 계정, 그때의 세션 인스턴스, 그때까지의 계정 전환 횟수.
final class AuthOwner {
  AuthOwner._(this._tracker, this.userId, this._session, this._count);

  factory AuthOwner.capture(ProviderContainer container) {
    var tracker = container.read(_authTransitionsProvider);
    if (!identical(tracker.client, _authClient())) {
      // 클라이언트가 바뀌었으면 이전 구독을 해제하고 지금 클라이언트를 관측한다.
      container.invalidate(_authTransitionsProvider);
      tracker = container.read(_authTransitionsProvider);
    }
    // 로그인 직후에는 세션이 이미 바뀌었지만 그 이벤트가 아직 오지 않았다. 지금 반영해
    // 두지 않으면 곧 도착할 자기 로그인의 이벤트가 이 소유자를 무효로 만든다.
    tracker.observe(tracker.client?.auth.currentUser?.id);
    return AuthOwner._(
      tracker,
      tracker.client?.auth.currentUser?.id,
      tracker.client?.auth.currentSession,
      tracker.count,
    );
  }

  final _AuthTransitions _tracker;

  /// 잡은 시점의 로그인 계정. 로그인하지 않았으면 null.
  final String? userId;

  /// 비교에만 쓴다. 세션 내용은 읽거나 기록하지 않는다.
  final Object? _session;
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
        client?.auth.currentUser?.id == userId;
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
