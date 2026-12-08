import 'dart:async';
import 'dart:collection';
import 'dart:developer' show Timeline;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// 네이티브 비디오 플레이어가 **실제 첫 영상 프레임**을 내보낸 시점을 받는다.
///
/// 신호는 PICNIC 앱이 고정해 둔 로컬 패치 플러그인에서만 온다
/// (`picnic_app/third_party/video_player_*`, 각 폴더의 `PICNIC_PATCH.md`).
/// - Android: Media3 `Player.Listener.onRenderedFirstFrame` — 첫 프레임이
///   Flutter `SurfaceProducer` 표면에 렌더됐다.
/// - iOS: `FlutterTexture.copyPixelBuffer` 가 처음으로 실제 픽셀 버퍼를 엔진에
///   넘겼다. 엔진은 `Texture` 위젯이 레이어 트리에 있을 때만 이를 부른다.
///
/// 패치가 없는 앱(ttja)·테스트·웹에서는 [isSupported] 가 false 이고 이벤트도
/// 오지 않는다. 그 경우 재생 동작은 그대로이고 계측만 `unsupported` 로 끝난다.
///
/// 네이티브는 플레이어마다 한 번만 보낸다. 여기서도 같은 플레이어의 중복
/// 이벤트는 버린다.
class VideoFirstFrameChannel {
  VideoFirstFrameChannel({
    MethodChannel? channel,
    Duration Function()? now,
    this.recentCapacity = 16,
  }) : _channel = channel ?? const MethodChannel(channelName),
       _now = now ?? monotonicNow {
    _channel.setMethodCallHandler(_handle);
  }

  /// 네이티브 패치와 공유하는 채널 이름. 바꾸면 양쪽 패치도 함께 바꿔야 한다.
  static const String channelName = 'fan.picnic/video_first_frame';

  static VideoFirstFrameChannel? _instance;

  /// 앱 전역 인스턴스. 처음 접근할 때 채널 핸들러를 등록한다.
  static VideoFirstFrameChannel get instance =>
      _instance ??= VideoFirstFrameChannel();

  @visibleForTesting
  static set debugInstance(VideoFirstFrameChannel? value) => _instance = value;

  /// 측정 전체가 쓰는 단조 시계(마이크로초).
  ///
  /// `Timeline.now` 를 쓴다. 엔진이 보고하는 `FrameTiming` 의 단계 시각
  /// (`FramePhase.rasterFinish` 등)이 같은 단조 시계 영역이라, 탭 시각과 래스터
  /// 완료 시각을 변환 없이 뺄 수 있다. 측정 쪽은 이 가정을 프레임마다 다시
  /// 확인하고(`AdFirstFrameAttempt`), 어긋나면 값을 버린다.
  static Duration monotonicNow() => Duration(microseconds: Timeline.now);

  final MethodChannel _channel;
  final Duration Function() _now;

  /// 구독 전에 도착한 이벤트를 보관하는 개수. Android 는 `initialize()` 가 끝나기
  /// 전에 첫 프레임을 렌더할 수 있고, 그때 Dart 는 아직 playerId 를 모른다.
  final int recentCapacity;

  final LinkedHashMap<int, Duration> _recent = LinkedHashMap<int, Duration>();
  final StreamController<VideoFirstFrameEvent> _events =
      StreamController<VideoFirstFrameEvent>.broadcast(sync: true);
  Future<bool>? _supported;

  Future<dynamic> _handle(MethodCall call) async {
    if (call.method != 'firstFrame') return null;
    final args = call.arguments;
    if (args is! Map) return null;
    final id = args['playerId'];
    if (id is! int) return null;
    if (_recent.containsKey(id)) return null; // 중복 콜백
    final at = _now();
    _recent[id] = at;
    while (_recent.length > recentCapacity) {
      _recent.remove(_recent.keys.first);
    }
    _events.add(VideoFirstFrameEvent(playerId: id, receivedAt: at));
    return null;
  }

  /// 네이티브 패치가 이 엔진에 등록돼 있는가. 결과는 캐시한다.
  /// 플러그인이 없으면(`MissingPluginException`) false. 던지지 않는다.
  Future<bool> isSupported() {
    return _supported ??= () async {
      try {
        return await _channel.invokeMethod<bool>('isSupported') ?? false;
      } catch (_) {
        return false;
      }
    }();
  }

  /// [playerId] 의 첫 프레임 이벤트. 이미 받아 둔 것이 있으면 즉시 낸다.
  /// 다른 플레이어(미리보기·비광고 플레이어)의 이벤트는 걸러진다.
  /// 반환된 스트림은 곧바로 구독한다(캐시 확인과 구독 사이에 틈이 없도록).
  Stream<VideoFirstFrameEvent> watch(int playerId) {
    final cached = _recent[playerId];
    if (cached != null) {
      return Stream.value(
        VideoFirstFrameEvent(playerId: playerId, receivedAt: cached),
      );
    }
    return _events.stream.where((e) => e.playerId == playerId).take(1);
  }

  /// 채널 이벤트를 흉내 낸다(테스트 전용).
  @visibleForTesting
  Future<void> debugDeliver(int playerId) =>
      _handle(MethodCall('firstFrame', {'playerId': playerId}));
}

@immutable
class VideoFirstFrameEvent {
  const VideoFirstFrameEvent({
    required this.playerId,
    required this.receivedAt,
  });

  final int playerId;

  /// 이 채널의 단조 시계 기준 수신 시각.
  final Duration receivedAt;
}
