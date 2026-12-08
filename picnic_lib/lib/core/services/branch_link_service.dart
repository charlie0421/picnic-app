import 'dart:async';
import 'dart:collection';

import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';
import 'package:picnic_lib/core/utils/logger.dart';

typedef BranchDestinationHandler = Future<void> Function(String url);

class BranchLinkService {
  BranchLinkService({
    required Stream<Map<dynamic, dynamic>> Function() sessionEvents,
  }) : _sessionEvents = sessionEvents;

  static final BranchLinkService instance = BranchLinkService(
    sessionEvents: FlutterBranchSdk.listSession,
  );

  final Stream<Map<dynamic, dynamic>> Function() _sessionEvents;

  /// 지금 로그인 계정을 돌려준다. 앱이 정한다. 정하지 않으면 계정을 구분하지 않는다.
  ///
  /// 기다리는 링크는 그때의 로그인의 것이다. 그 계정이 로그아웃하거나 다른 계정으로
  /// 바뀌면 기다리던 링크를 버린다. 로그인 전에 온 링크(콜드 스타트)는 로그인한
  /// 뒤에도 남는다.
  String? Function() accountOf = _noAccount;

  static String? _noAccount() => null;

  /// 지금 로그인을 구분하는 값(세션 ID)을 돌려준다. 앱이 정한다. 로그인마다 다르고
  /// 토큰 갱신에는 같아야 한다.
  ///
  /// 줄은 링크를 세울 때, 준비 상태를 받을 때, 링크를 꺼낼 때만 계정을 본다. 같은
  /// 계정이 그 사이에 로그아웃했다가 다시 로그인하면 계정만으로는 알 수 없다. 이 값이
  /// 다르면 다른 로그인으로 보고 기다리던 링크를 버린다. 값을 모르면(null) 계정만
  /// 본다.
  String? Function() sessionOf = _noAccount;

  /// 마지막으로 본 로그인 계정.
  String? _account;

  /// 마지막으로 본 로그인의 세션 ID. 한 번 알면 같은 계정인 동안 유지한다.
  String? _session;

  final LinkedHashSet<String> _pending = LinkedHashSet<String>();
  final Set<String> _inFlight = <String>{};
  StreamSubscription<Map<dynamic, dynamic>>? _subscription;
  BranchDestinationHandler? _handler;

  /// 지금 링크를 열어도 되는가. 핸들러를 붙인 앱이 정한다.
  ///
  /// 준비 상태([setHandlerReady])는 앱이 프레임 끝에 알리므로 한 프레임 늦다. 그 사이에
  /// 앱이 링크를 받을 수 없게 됐으면 링크를 열지 않고 줄에 둔다. 그래서 링크를 꺼내는
  /// 바로 그때 다시 묻는다. 핸들러가 준비됐다고 알린 뒤에만 묻는다. 무엇을 볼지는 앱이
  /// 정한다(PICNIC 앱은 회원 확인이 열려 있는지만 본다).
  bool Function() _canOpen = _always;

  static bool _always() => true;

  bool _handlerReady = false;
  bool _acceptEvents = true;
  bool _draining = false;
  bool _disposed = false;
  int _handlerGeneration = 0;

  bool get isHandlerReady => _handlerReady && _handler != null;

  Future<void> start() async {
    if (_disposed || _subscription != null) return;
    try {
      _subscription = _sessionEvents().listen(
        _onSession,
        onError: (Object error, StackTrace stackTrace) {
          logger.e(
            'Branch session stream error',
            error: error,
            stackTrace: stackTrace,
          );
        },
      );
    } catch (error, stackTrace) {
      logger.e(
        'Branch session listener start failed',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  int attachHandler(
    BranchDestinationHandler handler, {
    bool Function()? canOpen,
  }) {
    if (_disposed) return -1;
    final owner = ++_handlerGeneration;
    _handler = handler;
    _canOpen = canOpen ?? _always;
    _handlerReady = false;
    _acceptEvents = true;
    _drain();
    return owner;
  }

  void setHandlerReady(int owner, bool ready) {
    if (_disposed || owner != _handlerGeneration) return;
    // 앱은 화면을 다시 그릴 때마다 준비 상태를 알린다. 값이 같아도 계정은 본다.
    _syncAccount();
    _handlerReady = ready;
    // 값이 같아도 줄을 다시 본다. 준비된 채로 [_canOpen] 이 막은 링크가 남아 있을 수
    // 있다. 줄이 비었으면 아무 일도 하지 않는다.
    if (ready) _drain();
  }

  void detachHandler(int owner) {
    if (_disposed || owner != _handlerGeneration) return;
    _handlerGeneration++;
    _handler = null;
    _canOpen = _always;
    _handlerReady = false;
    _acceptEvents = false;
    _pending.clear();
    _inFlight.clear();
  }

  void _onSession(Map<dynamic, dynamic> data) {
    if (_disposed || !_acceptEvents || data['+clicked_branch_link'] != true) {
      return;
    }
    final destination = data[r'$desktop_url'];
    if (destination is! String || destination.trim().isEmpty) return;
    _enqueue(destination.trim());
  }

  /// 앱이 직접 받은 링크(알림 탭 등)를 같은 줄에 세운다. 핸들러가 준비되면 한 번 연다.
  ///
  /// 지금 열 수 없는 링크를 버리지 않고 미루는 데 쓴다. Branch 링크와 같은 중복 제거를
  /// 거치므로 같은 링크를 두 번 세워도 한 번만 열린다.
  void hold(String url) {
    if (_disposed || !_acceptEvents) return;
    final trimmed = url.trim();
    if (trimmed.isEmpty) return;
    _enqueue(trimmed);
  }

  /// 로그인이 바뀌었으면 기다리던 링크를 버린다. 링크를 세우기 전, 준비 상태를 받을 때,
  /// 다음 링크를 꺼내기 전에 부른다. 여는 중인 링크는 핸들러가 스스로 확인한다.
  void _syncAccount() {
    final now = accountOf();
    final session = now == null ? null : sessionOf();
    if (now == _account &&
        (session == null || _session == null || session == _session)) {
      _session ??= session;
      return;
    }
    if (_account != null) _pending.clear();
    _account = now;
    _session = session;
  }

  void _enqueue(String url) {
    _syncAccount();
    if (_pending.contains(url) || _inFlight.contains(url)) return;
    _pending.add(url);
    _drain();
  }

  void _drain() {
    if (_disposed ||
        _draining ||
        !_handlerReady ||
        _handler == null ||
        _pending.isEmpty ||
        !_canOpen()) {
      return;
    }
    _draining = true;
    final generation = _handlerGeneration;
    unawaited(() async {
      try {
        while (!_disposed &&
            generation == _handlerGeneration &&
            _handlerReady &&
            _handler != null) {
          _syncAccount();
          if (_pending.isEmpty || !_canOpen()) break;
          final url = _pending.first;
          _pending.remove(url);
          _inFlight.add(url);
          try {
            await _handler!(url);
          } catch (error, stackTrace) {
            logger.e(
              'Branch destination handling failed',
              error: error,
              stackTrace: stackTrace,
            );
          } finally {
            _inFlight.remove(url);
          }
        }
      } finally {
        _draining = false;
        // The old handler may finish after detach/reattach. Always offer the
        // queue to the current generation; _drain performs all current-owner
        // readiness checks and cannot resurrect the stale handler.
        _drain();
      }
    }());
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _handlerGeneration++;
    _handler = null;
    _pending.clear();
    _inFlight.clear();
    await _subscription?.cancel();
    _subscription = null;
  }
}
