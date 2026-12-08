import 'dart:async';
import 'dart:ui' show FramePhase, FrameTiming, PlatformDispatcher;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:picnic_lib/core/services/video_first_frame_channel.dart';
import 'package:picnic_lib/presentation/widgets/vote/store/free_charge_station/platforms/ad_first_frame_sentry.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// 자체숏폼 광고 "탭 → 첫 영상 프레임 렌더 추정" 측정의 종료 사유.
///
/// [renderedEstimate] 만 소요 시간이 지표다. 나머지는 각자 따로 세고, 그 분포에
/// 섞지 않는다. 값은 Sentry 쿼리의 `span.op` 접미사로 쓰이므로 바꾸면 운영 쿼리
/// (`docs/analytics/ad-shortform-first-frame-query.md`)도 함께 바꾼다.
///
/// [renderedEstimate] 의 끝 시각은 측정 프레임의 **래스터 스레드 단계가 끝난
/// 시각**(`FramePhase.rasterFinish`)이다. 이 값을 화면 표시 시각의 명시적
/// 추정치로 쓴다. 디스플레이가 그 픽셀을 실제로 보여 준 시각(strict
/// presentation)이 아니다. 공개 `FrameTiming` 에는 그 프레임이 실제로 제출됐는지
/// 알려 주는 값이 없다. 엔진이 장면을 버리는 모든 경우(예: 뷰포트 크기 변경
/// 중 `ShouldDiscardLayerTree`)에 픽셀 제출을 보장하지 않는다. 이 텍스처
/// 렌더러에서는 공개 API 로 실제 표시 시각을 얻을 수 없다(쿼리 문서의
/// "Strict presentation" 참고).
enum AdFirstFrameOutcome {
  /// 정확한 플레이어의 네이티브 첫 프레임 신호 **뒤에** 새로 요청한 Flutter
  /// 엔진 프레임(그 플레이어의 텍스처가 보이는 상태로 포함됨)의 래스터 스레드
  /// 단계 끝. 화면 표시 시각의 추정치다.
  renderedEstimate('rendered_estimate'),

  /// 사전 확인이 광고를 거절했다: 로그인 안 함, 서버 비활성, 시간·일일 한도.
  preflightRejected('preflight_rejected'),

  /// 사전 확인을 끝내지 못해 광고가 열리지 않았다: 한도 확인 요청 실패
  /// (전송·서버 오류), 화면이 사라지거나 밀려 판정하지 않음. 거절이 아니다.
  preflightFailed('preflight_failed'),

  /// 발급 단계에서 anti-abuse 가 막았다.
  blocked('blocked'),

  /// 발급·initialize·play 실패로 "광고 로드 실패" 다이얼로그가 떴다.
  loadFailed('load_failed'),

  /// 결과 전에 사용자가 광고의 닫기(X)를 확정했다(확인 다이얼로그의 확인 포함).
  cancelled('cancelled'),

  /// 결과 전에 화면이 시작하지 않은 뒤로 가기(Android 뒤로 버튼·제스처 등)로
  /// 광고 라우트가 pop 됐다.
  backNavigation('back_navigation'),

  /// 결과 전에 광고 라우트가 pop 없이 사라졌다(다른 내비게이션이 교체·제거).
  routeRemoved('route_removed'),

  /// 결과 전에 앱이 백그라운드로 갔다(`hidden`/`paused`/`detached`).
  background('background'),

  /// 측정 프레임 시점에 광고 라우트가 최상단·전경이 아니었다(다른 라우트·
  /// 다이얼로그·전체 로딩 오버레이가 덮음, 앱 비활성). 광고 자체의 닫기 확인
  /// 다이얼로그 아래에서 첫 프레임이 온 뒤 사용자가 재생을 이어간 경우도 포함.
  obscured('obscured'),

  /// 네이티브 첫 프레임 신호가 없는 빌드(패치 미적용 바이너리 등).
  unsupported('unsupported'),

  /// 신호는 지원되는데, 영상이 화면에 붙은 뒤 [AdFirstFrameAttempt.noSignalTimeout]
  /// 동안 신호가 오지 않았다(워치독).
  noSignal('no_signal'),

  /// 측정 프레임은 찾았지만 그 프레임 번호의 래스터 시각을 받지 못했거나,
  /// 시각 검증(같은 시계 영역·단계 순서)에 실패했다. 프레임 번호를 주지 않는
  /// 엔진, 그리고 뷰포트 크기 변경이 측정 프레임을 정해진 횟수보다 많이
  /// 무효로 만든 경우도 여기로 온다.
  timingUnavailable('timing_unavailable'),

  /// 광고 세션이 예외로 끝났다.
  error('error');

  const AdFirstFrameOutcome(this.wireName);

  final String wireName;

  /// 모든 결과의 op 는 `ui.ad.shortform.first_frame.<wireName>` 이다.
  /// 접미사 없는 op 는 쓰지 않는다(예전 "success" 의미와 섞이지 않도록).
  static const String opPrefix = 'ui.ad.shortform.first_frame';

  String get spanOp => '$opPrefix.$wireName';

  /// `ok` 는 "추정 측정이 끝났다"는 뜻이다. 화면 표시가 관측됐다는 뜻이 아니다.
  SpanStatus get spanStatus => switch (this) {
    AdFirstFrameOutcome.renderedEstimate => const SpanStatus.ok(),
    AdFirstFrameOutcome.preflightRejected =>
      const SpanStatus.failedPrecondition(),
    AdFirstFrameOutcome.preflightFailed => const SpanStatus.unavailable(),
    AdFirstFrameOutcome.blocked => const SpanStatus.resourceExhausted(),
    AdFirstFrameOutcome.loadFailed => const SpanStatus.unavailable(),
    AdFirstFrameOutcome.cancelled => const SpanStatus.cancelled(),
    AdFirstFrameOutcome.backNavigation => const SpanStatus.cancelled(),
    AdFirstFrameOutcome.routeRemoved => const SpanStatus.aborted(),
    AdFirstFrameOutcome.background => const SpanStatus.aborted(),
    AdFirstFrameOutcome.obscured => const SpanStatus.aborted(),
    AdFirstFrameOutcome.unsupported => const SpanStatus.unimplemented(),
    AdFirstFrameOutcome.noSignal => const SpanStatus.deadlineExceeded(),
    AdFirstFrameOutcome.timingUnavailable => const SpanStatus.unknown(),
    AdFirstFrameOutcome.error => const SpanStatus.internalError(),
  };
}

/// 측정 방법 표지. Sentry 태그 `ad_first_frame.measure` 값.
/// 래스터 스레드 단계 끝을 화면 표시 시각의 **추정치**로 썼음을 모든 결과에
/// 남긴다.
const String adFirstFrameMeasure = 'raster_finish_estimate';

@immutable
class AdFirstFrameResult {
  const AdFirstFrameResult({required this.outcome, required this.elapsed});

  final AdFirstFrameOutcome outcome;

  /// 탭부터 결과 시각까지의 단조 시간. [AdFirstFrameOutcome.renderedEstimate]
  /// 면 측정 프레임의 래스터 완료까지.
  final Duration elapsed;
}

typedef AdFirstFrameSink = void Function(AdFirstFrameResult result);

/// 엔진이 보고한 한 프레임의 단계 시각. [FrameTiming] 에서 필요한 값만 뽑는다.
///
/// 시각은 [VideoFirstFrameChannel.monotonicNow] 와 같은 단조 시계 영역이다
/// (`FrameTiming.timestampInMicroseconds`, `Timeline.now`).
@immutable
class AdRasterTiming {
  const AdRasterTiming({
    required this.frameNumber,
    required this.buildStart,
    required this.buildFinish,
    required this.rasterStart,
    required this.rasterFinish,
  });

  factory AdRasterTiming.fromFrameTiming(FrameTiming timing) {
    Duration at(FramePhase phase) =>
        Duration(microseconds: timing.timestampInMicroseconds(phase));
    return AdRasterTiming(
      frameNumber: timing.frameNumber,
      buildStart: at(FramePhase.buildStart),
      buildFinish: at(FramePhase.buildFinish),
      rasterStart: at(FramePhase.rasterStart),
      rasterFinish: at(FramePhase.rasterFinish),
    );
  }

  final int frameNumber;
  final Duration buildStart;
  final Duration buildFinish;
  final Duration rasterStart;
  final Duration rasterFinish;
}

/// 측정용으로 새로 요청한 프레임 하나.
@immutable
class AdProbeFrame {
  const AdProbeFrame({
    required this.frameNumber,
    required this.beganAt,
    required this.postFrameAt,
  });

  /// 이 프레임의 엔진 프레임 번호(`PlatformDispatcher.frameData.frameNumber`).
  /// [AdRasterTiming.frameNumber] 와 같은 식별자다. 엔진이 주지 않으면 음수.
  final int frameNumber;

  /// 이 프레임의 transient 콜백(begin frame) 안에서 읽은 시각.
  final Duration beganAt;

  /// 같은 프레임의 post-frame 콜백 안에서 읽은 시각.
  final Duration postFrameAt;
}

typedef AdTimingsListener = void Function(List<AdRasterTiming> timings);

/// 측정이 쓰는 Flutter 프레임 스케줄러·`FrameTiming` 보고의 경계(테스트 seam).
abstract interface class AdFrameSource {
  /// 새 프레임을 요청한다. [onFrame] 은 **그** 프레임의 post-frame 단계에서
  /// 한 번 불린다. 요청 이전에 시작된 프레임에는 불리지 않는다.
  void requestFrame(void Function(AdProbeFrame frame) onFrame);

  void addTimingsListener(AdTimingsListener listener);

  void removeTimingsListener(AdTimingsListener listener);
}

/// [SchedulerBinding] 기반 [AdFrameSource].
///
/// - 프레임 요청은 `scheduleFrameCallback` 이다. 그 transient 콜백은 요청 뒤에
///   시작하는 다음 프레임에서 돈다. post-frame 콜백은 그 transient 콜백 **안**
///   에서 등록하므로 반드시 같은 프레임에 붙는다(요청이 프레임 도중에 와도
///   이전 프레임과 짝지어지지 않는다).
/// - 프레임 번호는 post-frame 단계에서 `PlatformDispatcher.frameData` 로 읽는다.
///   엔진이 `FrameTiming.frameNumber` 와 같은 값을 준다.
/// - `FrameTiming` 은 엔진이 묶어서 늦게 보낸다(릴리스는 약 1초 간격). 측정은
///   보고가 도착한 시각이 아니라 보고 안의 단계 시각만 쓴다.
class SchedulerAdFrameSource implements AdFrameSource {
  SchedulerAdFrameSource({
    Duration Function()? now,
    int Function()? currentFrameNumber,
    void Function(TimingsCallback callback)? addTimingsCallback,
    void Function(TimingsCallback callback)? removeTimingsCallback,
  }) : _now = now ?? VideoFirstFrameChannel.monotonicNow,
       _frameNumber = currentFrameNumber ?? _engineFrameNumber,
       _addTimings =
           addTimingsCallback ?? SchedulerBinding.instance.addTimingsCallback,
       _removeTimings =
           removeTimingsCallback ??
           SchedulerBinding.instance.removeTimingsCallback;

  static int _engineFrameNumber() =>
      PlatformDispatcher.instance.frameData.frameNumber;

  final Duration Function() _now;
  final int Function() _frameNumber;
  final void Function(TimingsCallback) _addTimings;
  final void Function(TimingsCallback) _removeTimings;
  final Map<AdTimingsListener, TimingsCallback> _adapters = {};

  @override
  void requestFrame(void Function(AdProbeFrame frame) onFrame) {
    final binding = SchedulerBinding.instance;
    binding.scheduleFrameCallback((_) {
      final beganAt = _now();
      binding.addPostFrameCallback((_) {
        onFrame(
          AdProbeFrame(
            frameNumber: _frameNumber(),
            beganAt: beganAt,
            postFrameAt: _now(),
          ),
        );
      });
    });
  }

  @override
  void addTimingsListener(AdTimingsListener listener) {
    if (_adapters.containsKey(listener)) return;
    void adapter(List<FrameTiming> timings) =>
        listener(timings.map(AdRasterTiming.fromFrameTiming).toList());
    _adapters[listener] = adapter;
    _addTimings(adapter);
  }

  @override
  void removeTimingsListener(AdTimingsListener listener) {
    final adapter = _adapters.remove(listener);
    if (adapter != null) _removeTimings(adapter);
  }
}

/// 탭 1회(가드를 통과한 시도 1회)의 첫 프레임 렌더 추정 측정.
///
/// 결과는 정확히 한 번만 [sink] 로 나간다. 이후의 모든 호출(중복 신호, 늦은
/// dispose, 늦은 실패, 늦게 도착한 프레임 시각)은 무시된다.
///
/// ## 렌더 추정 조건
///
/// 1. 이 시도가 붙인 **그 플레이어**([attachPlayer])의 네이티브 첫 프레임
///    신호([onNativeFirstFrame]). 다른 플레이어·탭 이전 신호는 버린다.
/// 2. 그 플레이어의 텍스처 위젯이 이 라우트에 붙었다([onTextureAttached]).
/// 3. 1·2 뒤에 **새로 요청한** Flutter 프레임 하나를 엔진 프레임 번호로
///    식별한다. 그 프레임의 post-frame 단계에서 라우트가 보이고(최상단·전경·
///    오버레이 없음) 텍스처가 그 프레임 레이어 트리에 있어야 한다.
/// 4. 같은 프레임 번호의 `FrameTiming.rasterFinish` 가 끝 시각이다. 다른
///    번호(이전 프레임, 건너뛴 프레임)의 시각과는 짝짓지 않는다. 시각은
///    begin/post-frame 시각과 단계 순서로 같은 시계인지 다시 확인한다.
///
/// post-frame 콜백이나 디코더 신호만으로는 끝내지 않는다. 그 둘은 합성이
/// 끝났다는 증거가 아니다.
///
/// ## 뷰포트 크기 변경
///
/// 엔진은 레이어 트리의 크기가 지금 표면 크기와 다르면 그 장면을 버리면서도
/// (`ShouldDiscardLayerTree`) 래스터 시각을 보고할 수 있다. 보고에는 성공
/// 여부가 없다. 그래서 뷰의 물리 크기가 바뀌면([onViewMetricsChanged]) 측정
/// 프레임 후보, 식별 중인 요청, 아직 짝짓지 않은 이른 시각을 모두 버린다.
/// 네이티브 신호와 텍스처 부착은 그대로 둔다. 크기가
/// [viewportSettle] 동안 바뀌지 않으면 새 측정 프레임을 요청한다. 무효가
/// [maxViewportInvalidations] 번을 넘으면 `timing_unavailable` 이다. 크기가
/// 같은 지표 변경(인셋만 바뀜)은 무시한다. 이 처리는 버려진 장면과 짝지을
/// 위험을 줄일 뿐, 모든 경우의 픽셀 제출을 보장하지 않는다.
///
/// ## 광고 자체의 닫기 확인
///
/// 확인 창은 텍스처가 붙기 전에도 열릴 수 있고, 닫힌 뒤에도 역방향 애니메이션
/// 동안 그려진다. 그래서 창이 열린 때부터 그 라우트의 `completed`(애니메이션
/// 끝)까지를 확인 구간으로 본다([onCloseConfirmationShown],
/// [onCloseConfirmationDismissed]). 이 구간 안에 온 신호·텍스처 부착·측정
/// 프레임, 그리고 이 구간 안에 래스터가 끝난 프레임은 렌더 추정이 되지 않는다.
/// 닫기를 확정하면 `cancelled`, 이어보면 `obscured` 다. 구간 안에 아무것도
/// 오지 않았으면 이어본 뒤 측정을 계속한다.
///
/// ## 수명
///
/// 탭 시점(사전 확인 전)부터 앱 생명주기를 직접 관찰하고, 결과를 내는 즉시
/// 관찰을 뗀다. 측정 프레임을 찾은 뒤 래스터 시각을 기다리는 동안 닫기·
/// 백그라운드가 오면 그 시각을 기억했다가, 래스터 완료가 그보다 앞서면 렌더
/// 추정으로, 아니면 그 종료 사유로 끝낸다.
class AdFirstFrameAttempt {
  AdFirstFrameAttempt({
    Duration Function()? now,
    AdFirstFrameSink? sink,
    AdFrameSource? frameSource,
    Size? Function()? viewSize,
    bool observeLifecycle = true,
    this.noSignalTimeout = const Duration(seconds: 20),
    this.rasterTimingTimeout = const Duration(seconds: 5),
    this.maxProbes = 3,
    this.viewportSettle = const Duration(milliseconds: 300),
    this.maxViewportInvalidations = 2,
  }) : _now = now ?? VideoFirstFrameChannel.monotonicNow,
       _sink = sink ?? sendAdFirstFrameToSentry,
       _frameSourceOverride = frameSource,
       _viewSize = viewSize ?? _implicitViewSize {
    startedAt = _now();
    _lastViewSize = _readViewSize();
    if (observeLifecycle) _observeLifecycle();
  }

  static Size? _implicitViewSize() =>
      PlatformDispatcher.instance.implicitView?.physicalSize;

  /// 시계 읽기 차이를 허용하는 폭. 같은 시계 영역이면 단계 순서는 이 폭
  /// 안에서 지켜진다.
  static const Duration clockTolerance = Duration(milliseconds: 2);

  /// 측정 프레임 시작부터 래스터 완료까지 허용하는 최대 간격. 넘으면 시각
  /// 영역이 다른 것으로 보고 버린다.
  static const Duration maxRasterAfterBegin = Duration(seconds: 10);

  /// 텍스처가 붙은 뒤 네이티브 신호를 기다리는 시간. 넘으면 `no_signal`.
  final Duration noSignalTimeout;

  /// 측정 프레임을 찾은 뒤 그 래스터 시각을 기다리는 시간. 엔진은 시각을
  /// 묶어서(릴리스 약 1초 간격) 보낸다. 넘으면 `timing_unavailable`.
  final Duration rasterTimingTimeout;

  /// 측정 프레임 요청 최대 횟수(텍스처가 아직 프레임에 없거나, 엔진이
  /// 그 프레임을 건너뛴 경우 다시 요청한다).
  final int maxProbes;

  /// 뷰 크기가 바뀐 뒤 이만큼 더 바뀌지 않아야 새 측정 프레임을 요청한다.
  final Duration viewportSettle;

  /// 크기 변경으로 측정 프레임을 버릴 수 있는 최대 횟수. 넘으면
  /// `timing_unavailable`.
  final int maxViewportInvalidations;

  final Duration Function() _now;
  final AdFirstFrameSink _sink;
  final AdFrameSource? _frameSourceOverride;
  final Size? Function() _viewSize;
  AdFrameSource? _frameSourceDefault;

  AdFrameSource get _frames =>
      _frameSourceOverride ??
      (_frameSourceDefault ??= SchedulerAdFrameSource(now: _now));

  /// 탭 시각(단조). 사전 확인·발급 요청보다 먼저 잡는다.
  late final Duration startedAt;

  int? _playerId;
  bool Function() _isVisible = _always;
  bool Function() _hasTextureInFrame = _always;
  Duration? _nativeAt;
  bool _textureAttached = false;

  bool _probeInFlight = false;
  int _probes = 0;
  final Map<int, AdProbeFrame> _candidates = {};
  final Map<int, AdRasterTiming> _unmatchedTimings = {};
  bool _listeningTimings = false;

  Size? _lastViewSize;
  int _viewEpoch = 0;
  int _viewportInvalidations = 0;
  bool _probeDeferred = false;

  bool _closeConfirming = false;
  bool _signalDuringOwnClose = false;
  bool _noSignalDue = false;

  /// 닫기 확인 구간들(열린 시각 ~ 라우트 completed 시각, 열려 있으면 null).
  final List<({Duration start, Duration? end})> _closePrompts = [];
  ({AdFirstFrameOutcome outcome, Duration at})? _pendingEnd;

  Timer? _noSignalTimer;
  Timer? _rasterTimer;
  Timer? _viewportSettleTimer;
  _AttemptLifecycleObserver? _lifecycle;
  AdFirstFrameOutcome? _outcome;

  static bool _always() => true;

  bool get isFinished => _outcome != null;
  AdFirstFrameOutcome? get outcome => _outcome;
  int? get playerId => _playerId;

  /// 앱 생명주기 관찰자가 붙어 있는가(결과를 내면 즉시 떨어진다).
  @visibleForTesting
  bool get isObservingLifecycle => _lifecycle != null;

  /// 측정 프레임을 찾고 그 래스터 시각을 기다리는 중인가.
  @visibleForTesting
  bool get isAwaitingRasterTiming => !isFinished && _candidates.isNotEmpty;

  /// 크기 변경 뒤 안정을 기다리는 중인가.
  @visibleForTesting
  bool get isWaitingForStableViewport => _viewportSettleTimer != null;

  /// 이 시도의 플레이어. 처음 한 번만 받는다.
  ///
  /// [isVisible] 은 "광고 라우트가 최상단이고 앱이 전경이며 화면을 덮는 것이
  /// 없다"를 지금 답한다. [hasTextureInFrame] 은 "이 플레이어의 텍스처 위젯이
  /// 지금 레이어 트리에 크기를 갖고 붙어 있다"를 답한다. 둘 다 측정 프레임의
  /// post-frame 단계에서 묻는다.
  void attachPlayer(
    int playerId, {
    bool Function()? isVisible,
    bool Function()? hasTextureInFrame,
  }) {
    if (isFinished || _playerId != null) return;
    _playerId = playerId;
    if (isVisible != null) _isVisible = isVisible;
    if (hasTextureInFrame != null) _hasTextureInFrame = hasTextureInFrame;
  }

  /// 텍스처 위젯이 이 라우트에 붙은 첫 프레임(그 프레임의 post-frame 단계).
  void onTextureAttached() {
    if (isFinished || _textureAttached || _playerId == null) return;
    if (_closeConfirming) {
      // 광고 자체의 닫기 확인 아래에서 붙었다. 신호가 이미 왔다면 첫 표시는
      // 확인 창 아래다(확정 → 취소, 이어보기 → obscured). 아니면 기다린다.
      _textureAttached = true;
      if (_nativeAt != null) {
        _signalDuringOwnClose = true;
      } else {
        _noSignalTimer ??= Timer(noSignalTimeout, _onNoSignalTimeout);
      }
      return;
    }
    if (!_check(_isVisible)) {
      finish(AdFirstFrameOutcome.obscured);
      return;
    }
    _textureAttached = true;
    if (_nativeAt != null) {
      _requestProbe();
    } else {
      _noSignalTimer ??= Timer(noSignalTimeout, _onNoSignalTimeout);
    }
  }

  /// 네이티브 첫 프레임 신호. [receivedAt] 은 [startedAt] 과 같은 시계다.
  void onNativeFirstFrame(int playerId, Duration receivedAt) {
    if (isFinished || _nativeAt != null) return;
    if (playerId != _playerId) return; // 다른 플레이어 — 섞지 않는다
    // 탭 이전에 받은 신호는 이 시도의 것이 아니다(엔진 재시작 뒤 id 재사용 등).
    if (receivedAt < startedAt) return;
    _nativeAt = receivedAt;
    _noSignalTimer?.cancel();
    _noSignalTimer = null;
    _noSignalDue = false;
    if (_closeConfirming) {
      // 광고 자체의 닫기 확인 아래에서 왔다. 확정하면 취소, 이어보면 obscured.
      if (_textureAttached) _signalDuringOwnClose = true;
      return;
    }
    if (_textureAttached) _requestProbe();
  }

  /// 광고의 닫기 확인 구간이 시작됐다(X 를 눌러 확인 창을 띄우기로 한 때).
  /// 구간이 끝날 때까지 신호·텍스처 부착·워치독은 보류한다.
  void onCloseConfirmationShown() {
    if (isFinished || _closeConfirming) return;
    _closeConfirming = true;
    _closePrompts.add((start: _now(), end: null));
  }

  /// 사용자가 닫기 확인에서 재생을 이어갔고, 확인 창 라우트가 끝났다
  /// (역방향 애니메이션까지 끝난 `completed`).
  void onCloseConfirmationDismissed() {
    if (!_closeConfirming) return;
    _closeConfirming = false;
    final last = _closePrompts.removeLast();
    _closePrompts.add((start: last.start, end: _now()));
    if (isFinished) return;
    if (_signalDuringOwnClose) {
      finish(AdFirstFrameOutcome.obscured);
    } else if (_noSignalDue) {
      finish(AdFirstFrameOutcome.noSignal);
    } else if (_textureAttached && _nativeAt != null && !_hasProbeWork) {
      // 확인 구간 앞에서 신호·부착이 끝났지만 측정 프레임이 아직 없었다.
      _requestProbe();
    }
  }

  /// 사용자가 광고 닫기(X)를 확정했다. 확인 다이얼로그 없이 바로 닫히는
  /// 경우(로딩 중·재생 종료 후)도 같다. 확인 구간 어디서든 이것이 우선한다.
  void onCloseAccepted() {
    finish(AdFirstFrameOutcome.cancelled);
    _closeConfirming = false;
  }

  /// 뷰 지표가 바뀌었다(앱 생명주기 관찰자가 `didChangeMetrics` 로 부른다).
  ///
  /// 물리 크기가 바뀌었으면 측정 프레임 후보·식별 중인 요청·이른 시각을 버리고,
  /// 크기가 [viewportSettle] 동안 안정되면 새 측정 프레임을 요청한다.
  void onViewMetricsChanged() {
    if (isFinished) return;
    final size = _readViewSize();
    final previous = _lastViewSize;
    _lastViewSize = size;
    if (size != null && previous != null && size == previous) return;
    // 실제로 요청·식별한 프레임을 버릴 때만 무효 횟수로 센다. 크기가 연달아
    // 바뀌는 동안(안정 대기 중)의 변경은 대기만 다시 시작한다.
    final hadProbeWork = _probeInFlight || _candidates.isNotEmpty;
    _viewEpoch++;
    _probeInFlight = false;
    _candidates.clear();
    _unmatchedTimings.clear();
    _rasterTimer?.cancel();
    _rasterTimer = null;
    if (hadProbeWork) {
      _probeDeferred = true;
      _viewportInvalidations++;
      _probes = 0;
    }
    final pending = _pendingEnd;
    if (pending != null) {
      // 측정 프레임이 버려졌으니 앞서 기록한 종료 사유로 끝낸다.
      _complete(pending.outcome, pending.at);
      return;
    }
    if (_viewportInvalidations > maxViewportInvalidations) {
      finish(AdFirstFrameOutcome.timingUnavailable);
      return;
    }
    _viewportSettleTimer?.cancel();
    _viewportSettleTimer = Timer(viewportSettle, _onViewportSettled);
  }

  bool get _hasProbeWork =>
      _probeInFlight || _candidates.isNotEmpty || _probeDeferred;

  void _onViewportSettled() {
    _viewportSettleTimer = null;
    if (isFinished || !_probeDeferred) return;
    _probeDeferred = false;
    _requestProbe();
  }

  Size? _readViewSize() {
    try {
      return _viewSize();
    } catch (_) {
      return null;
    }
  }

  /// 화면이 시작하지 않은 pop(뒤로 가기 등)으로 광고 라우트가 닫혔다.
  void onBackNavigation() => finish(AdFirstFrameOutcome.backNavigation);

  /// 앱 생명주기. `hidden`/`paused`/`detached` 면 `background`.
  /// `inactive` 만으로는 끝내지 않는다(제어 센터·시스템 다이얼로그 등).
  void onLifecycle(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      finish(AdFirstFrameOutcome.background);
    }
  }

  /// 화면이 사라질 때. 앞선 사유(닫기·뒤로 가기·실패)가 없으면 `route_removed`.
  void finishOnDispose() => finish(AdFirstFrameOutcome.routeRemoved);

  /// 렌더 추정이 아닌 결과로 끝낸다. 이미 끝났으면 아무것도 하지 않는다.
  ///
  /// 측정 프레임의 래스터 시각을 기다리는 중이면 지금 시각과 사유를 기억만
  /// 하고, 래스터 시각이 오면 둘 중 앞선 쪽으로 끝낸다.
  void finish(AdFirstFrameOutcome outcome) {
    if (isFinished) return;
    if (_candidates.isNotEmpty) {
      _pendingEnd ??= (outcome: outcome, at: _now());
      return;
    }
    _complete(outcome, _now());
  }

  void _onNoSignalTimeout() {
    _noSignalTimer = null;
    if (isFinished || _nativeAt != null) return;
    if (_closeConfirming) {
      // 닫기를 확정하면 취소가 우선한다. 이어보면 그때 no_signal.
      _noSignalDue = true;
      return;
    }
    finish(AdFirstFrameOutcome.noSignal);
  }

  void _requestProbe() {
    if (isFinished || _probeInFlight || _pendingEnd != null) return;
    if (_viewportSettleTimer != null) {
      // 크기가 안정되면 요청한다.
      _probeDeferred = true;
      return;
    }
    if (_probes >= maxProbes) {
      // 기다리는 후보가 있으면 래스터 타임아웃이 결정한다.
      if (_candidates.isEmpty) finish(AdFirstFrameOutcome.timingUnavailable);
      return;
    }
    _probes++;
    _probeInFlight = true;
    try {
      if (!_listeningTimings) {
        _frames.addTimingsListener(_onTimings);
        _listeningTimings = true;
      }
      final epoch = _viewEpoch;
      _frames.requestFrame((frame) => _onProbeFrame(frame, epoch));
    } catch (_) {
      _probeInFlight = false;
      finish(AdFirstFrameOutcome.timingUnavailable);
    }
  }

  void _onProbeFrame(AdProbeFrame frame, int epoch) {
    // 크기 변경 전에 요청한 프레임은 버려졌을 수 있다. 새 요청의 상태를
    // 건드리지 않고 무시한다.
    if (epoch != _viewEpoch) return;
    _probeInFlight = false;
    if (isFinished || _pendingEnd != null) return;
    if (_closeConfirming) {
      _signalDuringOwnClose = true;
      return;
    }
    if (!_check(_isVisible)) {
      finish(AdFirstFrameOutcome.obscured);
      return;
    }
    if (!_check(_hasTextureInFrame)) {
      _requestProbe();
      return;
    }
    if (frame.frameNumber < 0) {
      // 엔진이 프레임 번호를 주지 않는다 — 래스터 시각과 짝지을 수 없다.
      if (_candidates.isEmpty) finish(AdFirstFrameOutcome.timingUnavailable);
      return;
    }
    _candidates[frame.frameNumber] = frame;
    _rasterTimer ??= Timer(rasterTimingTimeout, _onRasterTimeout);
    final early = _unmatchedTimings.remove(frame.frameNumber);
    if (early != null) _onTimings([early]);
  }

  void _onTimings(List<AdRasterTiming> timings) {
    if (isFinished) return;
    var sawLaterFrame = false;
    for (final timing in timings) {
      final candidate = _candidates[timing.frameNumber];
      if (candidate != null) {
        _resolve(candidate, timing);
        if (isFinished) return;
        continue;
      }
      if (timing.frameNumber < 0) continue;
      if (_candidates.isNotEmpty &&
          _candidates.keys.every((n) => n < timing.frameNumber)) {
        sawLaterFrame = true;
      } else if (_probeInFlight) {
        // 순서가 뒤바뀐 보고 대비: 아직 식별 전인 프레임의 시각을 잠시 둔다.
        _unmatchedTimings[timing.frameNumber] = timing;
        while (_unmatchedTimings.length > 32) {
          _unmatchedTimings.remove(_unmatchedTimings.keys.first);
        }
      }
    }
    // 후보보다 뒤 프레임의 시각만 왔다면 엔진이 후보를 건너뛰었을 수 있다.
    // 건너뛴 프레임은 짝짓지 않고, 새 측정 프레임을 요청한다.
    if (sawLaterFrame) _requestProbe();
  }

  void _resolve(AdProbeFrame candidate, AdRasterTiming timing) {
    final pending = _pendingEnd;
    if (!_timingMatches(candidate, timing)) {
      _complete(
        pending?.outcome ?? AdFirstFrameOutcome.timingUnavailable,
        pending?.at ?? _now(),
      );
      return;
    }
    final rasterAt = timing.rasterFinish;
    if (_rasterUnderClosePrompt(candidate, rasterAt)) {
      // 광고 자체의 닫기 확인 구간 안에서 래스터가 끝났다. 렌더 추정이 아니다.
      if (pending != null) {
        _complete(pending.outcome, pending.at);
        return;
      }
      _candidates.clear();
      _rasterTimer?.cancel();
      _rasterTimer = null;
      if (_closeConfirming) {
        _signalDuringOwnClose = true; // 확정 → 취소, 이어보기 → obscured
      } else {
        _complete(AdFirstFrameOutcome.obscured, _now());
      }
      return;
    }
    if (pending != null && pending.at < rasterAt) {
      _complete(pending.outcome, pending.at);
      return;
    }
    _complete(AdFirstFrameOutcome.renderedEstimate, rasterAt);
  }

  /// 측정 프레임의 래스터가 닫기 확인 구간(열린 때 ~ 라우트 completed) 안에서
  /// 끝났는가. 구간이 끝난 뒤 시작한 프레임은 해당하지 않는다.
  bool _rasterUnderClosePrompt(AdProbeFrame candidate, Duration rasterAt) {
    for (final prompt in _closePrompts) {
      final end = prompt.end;
      if (rasterAt >= prompt.start &&
          (end == null || candidate.beganAt < end)) {
        return true;
      }
    }
    return false;
  }

  /// 같은 프레임이고 같은 시계 영역인지 확인한다.
  ///
  /// - buildStart ≤ begin 콜백 ≤ buildFinish: begin 콜백은 엔진이 build 시작을
  ///   기록한 뒤, `render` 로 build 끝을 기록하기 전에 돈다.
  /// - buildFinish ≤ post-frame 콜백: `render` 는 post-frame 단계 전에 불린다.
  /// - buildFinish ≤ rasterStart ≤ rasterFinish, 그리고 래스터 완료는 네이티브
  ///   신호 뒤이고 begin 뒤 [maxRasterAfterBegin] 안이다.
  bool _timingMatches(AdProbeFrame c, AdRasterTiming t) {
    const tol = clockTolerance;
    final native = _nativeAt;
    return t.buildStart <= c.beganAt + tol &&
        c.beganAt <= t.buildFinish + tol &&
        t.buildFinish <= c.postFrameAt + tol &&
        t.buildFinish <= t.rasterStart + tol &&
        t.rasterStart <= t.rasterFinish &&
        t.rasterFinish >= c.beganAt &&
        t.rasterFinish - c.beganAt <= maxRasterAfterBegin &&
        native != null &&
        t.rasterFinish >= native;
  }

  void _onRasterTimeout() {
    _rasterTimer = null;
    if (isFinished) return;
    final pending = _pendingEnd;
    _complete(
      pending?.outcome ?? AdFirstFrameOutcome.timingUnavailable,
      pending?.at ?? _now(),
    );
  }

  bool _check(bool Function() predicate) {
    try {
      return predicate();
    } catch (_) {
      return false;
    }
  }

  void _observeLifecycle() {
    try {
      final observer = _AttemptLifecycleObserver(this);
      WidgetsBinding.instance.addObserver(observer);
      _lifecycle = observer;
    } catch (_) {
      // 바인딩이 없는 환경(순수 단위 테스트)에서는 관찰하지 않는다.
    }
  }

  void _detachLifecycle() {
    final observer = _lifecycle;
    if (observer == null) return;
    _lifecycle = null;
    try {
      WidgetsBinding.instance.removeObserver(observer);
    } catch (_) {}
  }

  void _complete(AdFirstFrameOutcome outcome, Duration at) {
    if (isFinished) return;
    _outcome = outcome;
    _noSignalTimer?.cancel();
    _noSignalTimer = null;
    _rasterTimer?.cancel();
    _rasterTimer = null;
    _viewportSettleTimer?.cancel();
    _viewportSettleTimer = null;
    _detachLifecycle();
    if (_listeningTimings) {
      _listeningTimings = false;
      try {
        _frames.removeTimingsListener(_onTimings);
      } catch (_) {}
    }
    _candidates.clear();
    _unmatchedTimings.clear();
    final elapsed = at - startedAt;
    try {
      _sink(
        AdFirstFrameResult(
          outcome: outcome,
          elapsed: elapsed.isNegative ? Duration.zero : elapsed,
        ),
      );
    } catch (_) {
      // 계측이 광고 흐름을 깨서는 안 된다.
    }
  }
}

class _AttemptLifecycleObserver with WidgetsBindingObserver {
  _AttemptLifecycleObserver(this._attempt);

  final AdFirstFrameAttempt _attempt;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _attempt.onLifecycle(state);
  }

  @override
  void didChangeMetrics() {
    _attempt.onViewMetricsChanged();
  }
}

/// 이 계측을 켤 앱. 기본은 꺼짐이고 `picnic_app` 의 `main` 만 켠다.
///
/// `picnic_lib` 은 ttja 와 공유된다. ttja 바이너리에는 네이티브 패치가 없어
/// 모든 시도가 `unsupported` 로 기록되고 표본을 오염시키므로, 앱이 명시적으로
/// 켜지 않으면 측정 객체 자체를 만들지 않는다.
abstract final class AdFirstFrameTelemetry {
  static bool enabled = false;
}

/// Sentry 트랜잭션 이름. 결과마다 같은 이름을 쓰고 op 로 구분한다.
const String adFirstFrameTransactionName = 'ad.shortform.first_frame';

/// 결과를 Sentry 로 보낸다. 개인정보 경계는 [AdFirstFrameSentry] 가 맡는다.
/// 던지지 않는다.
Future<void> sendAdFirstFrameToSentry(AdFirstFrameResult result) =>
    AdFirstFrameSentry.send(result);
