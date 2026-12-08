import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/core/services/video_first_frame_channel.dart';
import 'package:picnic_lib/data/models/ad/ad_reward_status.dart';
import 'package:picnic_lib/l10n/app_localizations.dart';
import 'package:picnic_lib/presentation/widgets/vote/store/free_charge_station/platforms/ad_first_frame_attempt.dart';
import 'package:picnic_lib/presentation/widgets/vote/store/free_charge_station/platforms/ad_shortform_fullscreen_page.dart';
import 'package:video_player/video_player.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../../../../../../helpers/ignore_image_errors.dart';
import '../../../../../../helpers/test_app.dart';
import '../../../../../../helpers/test_environment.dart';

/// 자체숏폼 전체화면 페이지의 "탭 → 첫 영상 프레임 렌더 추정" 배선.
///
/// 실제 [VideoPlayerController] 와 가짜 플랫폼(playerId 7)을 쓴다. 네이티브
/// 신호는 [VideoFirstFrameChannel.debugDeliver] 로, 측정 프레임은 실제
/// 스케줄러로 그린다. 테스트 바인딩은 엔진 프레임 번호와 FrameTiming 을 주지
/// 않으므로 번호는 주입하고, FrameTiming 은 등록된 콜백에 직접 보낸다.
void main() {
  const methodChannel = MethodChannel('test/ad_first_frame');
  late VideoPlayerPlatform original;
  late Duration now;
  late List<AdFirstFrameResult> results;
  late List<TimingsCallback> timingCallbacks;
  late List<({int frame, Duration drawnAt})> probes;
  var frameSeq = 100;

  setUp(() {
    initTestColors();
    original = VideoPlayerPlatform.instance;
    now = const Duration(seconds: 100);
    results = [];
    timingCallbacks = [];
    probes = [];
  });

  tearDown(() {
    VideoPlayerPlatform.instance = original;
  });

  void mockSupported(WidgetTester tester, {required bool supported}) {
    final messenger = tester.binding.defaultBinaryMessenger;
    // 미패치 바이너리도 핸들러를 둔다: 핸들러가 없으면 응답이 가짜 시간 밖의
    // 실제 이벤트 루프로 와서 pump 로는 끝나지 않는다. 미등록 플러그인의
    // MissingPluginException 은 채널 단위 테스트가 다룬다.
    messenger.setMockMethodCallHandler(
      methodChannel,
      (call) async => supported && call.method == 'isSupported' ? true : null,
    );
    addTearDown(() => messenger.setMockMethodCallHandler(methodChannel, null));
  }

  Future<void> pumpQuiet(WidgetTester tester, [Duration? d]) async {
    final restore = suppressImageErrors();
    try {
      await tester.pump(d);
    } finally {
      restore();
    }
  }

  Future<void> settleQuiet(WidgetTester tester) async {
    final restore = suppressImageErrors();
    try {
      await tester.pumpAndSettle();
    } finally {
      restore();
    }
  }

  ({AdFirstFrameAttempt attempt, VideoFirstFrameChannel channel}) arm() {
    final attempt = AdFirstFrameAttempt(
      now: () => now,
      sink: results.add,
      frameSource: SchedulerAdFrameSource(
        now: () => now,
        currentFrameNumber: () {
          frameSeq++;
          probes.add((frame: frameSeq, drawnAt: now));
          return frameSeq;
        },
        addTimingsCallback: timingCallbacks.add,
        removeTimingsCallback: timingCallbacks.remove,
      ),
    );
    final channel = VideoFirstFrameChannel(
      channel: methodChannel,
      now: () => now,
    );
    return (attempt: attempt, channel: channel);
  }

  /// 엔진이 묶어 보내는 FrameTiming 을 흉내 낸다. 시각은 측정 시계와 같은
  /// 영역(마이크로초)이고, 측정 프레임이 그려진 시각 기준이다.
  void reportRaster(int frame, Duration drawnAt, {Duration? raster}) {
    final b = drawnAt.inMicroseconds;
    final timing = FrameTiming(
      vsyncStart: b - 1000,
      buildStart: b - 500,
      buildFinish: b,
      rasterStart: b + 1000,
      rasterFinish:
          b + (raster ?? const Duration(milliseconds: 8)).inMicroseconds,
      rasterFinishWallTime: 0,
      frameNumber: frame,
    );
    for (final cb in List.of(timingCallbacks)) {
      cb([timing]);
    }
  }

  Future<void> open(
    WidgetTester tester, {
    required AdFirstFrameAttempt? attempt,
    required VideoFirstFrameChannel channel,
    required _FakeVideoPlatform platform,
  }) async {
    VideoPlayerPlatform.instance = platform;
    final page = AdShortformFullscreenPage(
      videoUrl: '',
      onViewComplete: () async => const InternalShortformViewResponse(
        ok: true,
        rewardAdded: 1,
        impressionId: '00000000-0000-4000-8000-000000000001',
        newBonus: 1,
      ),
      loadAd: () async => (
        videoUrl: 'https://cdn.example.com/a/master.m3u8',
        ctaUrl: null,
        blocked: false,
      ),
      onLoadFailure: (_) {},
      firstFrameAttempt: attempt,
      firstFrameChannel: channel,
    );
    await tester.pumpWidget(
      buildTestAppPage(
        Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute<void>(builder: (_) => page)),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await pumpQuiet(tester);
    await tester.tap(find.text('open'));
    await pumpQuiet(tester);
    await pumpQuiet(tester, const Duration(milliseconds: 300));
    // Texture 가 붙은 프레임의 post-frame 콜백까지.
    await pumpQuiet(tester);
  }

  /// 페이지가 시작하지 않은 pop(뒤로 가기와 같다).
  Future<void> popFromOutside(WidgetTester tester) async {
    Navigator.of(tester.element(find.byType(AdShortformFullscreenPage))).pop();
    await settleQuiet(tester);
    expect(find.byType(AdShortformFullscreenPage), findsNothing);
  }

  AppLocalizations l10n(WidgetTester tester) => AppLocalizations.of(
    tester.element(find.byType(AdShortformFullscreenPage)),
  );

  Future<void> tapClose(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('ad-shortform-close')));
    await pumpQuiet(tester);
    await pumpQuiet(tester, const Duration(milliseconds: 400));
  }

  /// 다이얼로그 버튼. 이어보기 뒤에는 재생·로더가 프레임을 계속 요청하므로
  /// 정착(pumpAndSettle) 대신 전환 시간만큼만 진행한다.
  Future<void> tapDialogButton(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).last);
    await pumpQuiet(tester);
    for (var i = 0; i < 6; i++) {
      await pumpQuiet(tester, const Duration(milliseconds: 100));
    }
  }

  testWidgets(
    'new frame after the exact player signal -> raster-finish estimate',
    (tester) async {
      mockSupported(tester, supported: true);
      final (:attempt, :channel) = arm();
      final platform = _FakeVideoPlatform();
      await open(
        tester,
        attempt: attempt,
        channel: channel,
        platform: platform,
      );

      expect(find.byType(VideoPlayer), findsOneWidget);
      expect(platform.playCalls, 1, reason: '재생 흐름은 그대로다');
      expect(attempt.playerId, _FakeVideoPlatform.playerId);
      expect(probes, isEmpty, reason: '신호 전에는 측정 프레임을 요청하지 않는다');

      now += const Duration(milliseconds: 900);
      await channel.debugDeliver(42); // 다른 플레이어
      await pumpQuiet(tester);
      expect(probes, isEmpty);

      now += const Duration(milliseconds: 300);
      await channel.debugDeliver(_FakeVideoPlatform.playerId);
      await channel.debugDeliver(_FakeVideoPlatform.playerId); // 중복
      await pumpQuiet(tester);
      expect(probes, hasLength(1), reason: '신호 뒤 새 프레임 하나');
      expect(results, isEmpty, reason: 'post-frame·디코더 신호만으로 끝내지 않는다');
      expect(timingCallbacks, hasLength(1));

      final probe = probes.single;
      // 엔진 보고가 1초 늦게, 이전 프레임과 함께 온다.
      now += const Duration(seconds: 1);
      reportRaster(probe.frame - 1, probe.drawnAt);
      expect(results, isEmpty, reason: '이전 프레임과 짝짓지 않는다');
      reportRaster(probe.frame, probe.drawnAt);

      expect(results, hasLength(1));
      expect(results.single.outcome, AdFirstFrameOutcome.renderedEstimate);
      expect(results.single.elapsed, const Duration(milliseconds: 1208));
      expect(timingCallbacks, isEmpty, reason: '결과 뒤 FrameTiming 구독 해제');
      expect(attempt.isObservingLifecycle, isFalse);

      await popFromOutside(tester);
      expect(results, hasLength(1), reason: '닫기는 이미 끝난 측정을 바꾸지 않는다');
    },
  );

  testWidgets('raster timing never reported -> timing_unavailable', (
    tester,
  ) async {
    mockSupported(tester, supported: true);
    final (:attempt, :channel) = arm();
    await open(
      tester,
      attempt: attempt,
      channel: channel,
      platform: _FakeVideoPlatform(),
    );
    await channel.debugDeliver(_FakeVideoPlatform.playerId);
    await pumpQuiet(tester);
    expect(attempt.isAwaitingRasterTiming, isTrue);
    await pumpQuiet(tester, attempt.rasterTimingTimeout);
    expect(results.map((r) => r.outcome), [
      AdFirstFrameOutcome.timingUnavailable,
    ]);
  });

  testWidgets('signal after an opaque route covers the ad -> obscured', (
    tester,
  ) async {
    mockSupported(tester, supported: true);
    final (:attempt, :channel) = arm();
    await open(
      tester,
      attempt: attempt,
      channel: channel,
      platform: _FakeVideoPlatform(),
    );

    Navigator.of(tester.element(find.byType(AdShortformFullscreenPage))).push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('cover')),
      ),
    );
    await settleQuiet(tester);
    expect(find.text('cover'), findsOneWidget);

    now += const Duration(milliseconds: 500);
    await channel.debugDeliver(_FakeVideoPlatform.playerId);
    await pumpQuiet(tester);

    expect(results.map((r) => r.outcome), [AdFirstFrameOutcome.obscured]);
  });

  testWidgets('background before the first frame -> background', (
    tester,
  ) async {
    mockSupported(tester, supported: true);
    final (:attempt, :channel) = arm();
    await open(
      tester,
      attempt: attempt,
      channel: channel,
      platform: _FakeVideoPlatform(),
    );
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await pumpQuiet(tester);
    expect(results.map((r) => r.outcome), [AdFirstFrameOutcome.background]);
    expect(attempt.isObservingLifecycle, isFalse);

    // 돌아온 뒤 렌더된 첫 프레임은 세지 않는다.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await channel.debugDeliver(_FakeVideoPlatform.playerId);
    await pumpQuiet(tester);
    expect(results, hasLength(1));
    expect(probes, isEmpty);
  });

  testWidgets('close (X) while loading -> cancelled', (tester) async {
    mockSupported(tester, supported: true);
    final (:attempt, :channel) = arm();
    final platform = _FakeVideoPlatform(autoInitialize: false);
    await open(tester, attempt: attempt, channel: channel, platform: platform);
    expect(find.byType(VideoPlayer), findsNothing);

    await tapClose(tester);
    await settleQuiet(tester);
    expect(find.byType(AdShortformFullscreenPage), findsNothing);
    expect(results.map((r) => r.outcome), [AdFirstFrameOutcome.cancelled]);
    // 남은 initialize 타임아웃 타이머를 흘려보낸다(닫힌 페이지라 보고 없음).
    await pumpQuiet(tester, AdShortformFullscreenPage.initializeTimeout);
    expect(results, hasLength(1));
  });

  testWidgets('video attached, close confirmed before any signal -> cancelled, '
      'not no_signal', (tester) async {
    mockSupported(tester, supported: true);
    final (:attempt, :channel) = arm();
    await open(
      tester,
      attempt: attempt,
      channel: channel,
      platform: _FakeVideoPlatform(),
    );
    await tapClose(tester);
    await tapDialogButton(tester, l10n(tester).dialog_button_ok);
    expect(find.byType(AdShortformFullscreenPage), findsNothing);
    expect(results.map((r) => r.outcome), [AdFirstFrameOutcome.cancelled]);
  });

  testWidgets('X before the texture attaches, then confirm -> cancelled, '
      'not obscured', (tester) async {
    mockSupported(tester, supported: true);
    final (:attempt, :channel) = arm();
    final platform = _FakeVideoPlatform(autoInitialize: false);
    await open(tester, attempt: attempt, channel: channel, platform: platform);
    expect(attempt.playerId, isNull);

    // 컨트롤러가 준비돼 setState 됐지만, Texture 가 붙은 프레임은 아직이다.
    platform.emitInitialized();
    for (var i = 0; i < 50 && attempt.playerId == null; i++) {
      await Future<void>.microtask(() {});
    }
    expect(attempt.playerId, _FakeVideoPlatform.playerId);

    // 그 사이에 X: 확인 구간이 먼저 시작되고, 이어서 Texture 가 붙는다.
    await tester.tap(find.byKey(const Key('ad-shortform-close')));
    await pumpQuiet(tester);
    await pumpQuiet(tester, const Duration(milliseconds: 400));
    expect(results, isEmpty, reason: '확인 창 아래 부착은 obscured 가 아니다');
    await channel.debugDeliver(_FakeVideoPlatform.playerId);
    await pumpQuiet(tester);
    expect(probes, isEmpty);

    await tapDialogButton(tester, l10n(tester).dialog_button_ok);
    expect(find.byType(AdShortformFullscreenPage), findsNothing);
    expect(results.map((r) => r.outcome), [AdFirstFrameOutcome.cancelled]);
  });

  testWidgets('signal during the dialog reverse animation -> obscured, '
      'never an estimate', (tester) async {
    mockSupported(tester, supported: true);
    final (:attempt, :channel) = arm();
    await open(
      tester,
      attempt: attempt,
      channel: channel,
      platform: _FakeVideoPlatform(),
    );
    await tapClose(tester);
    final cancel = l10n(tester).dialog_button_cancel;
    await tester.tap(find.text(cancel).last);
    await pumpQuiet(tester);
    await pumpQuiet(tester, const Duration(milliseconds: 100));
    // pop 은 시작됐고(광고 라우트가 다시 최상단) 창은 아직 역방향으로 그려진다.
    expect(find.text(cancel), findsOneWidget);
    now += const Duration(milliseconds: 100);
    await channel.debugDeliver(_FakeVideoPlatform.playerId);
    await pumpQuiet(tester);
    expect(probes, isEmpty, reason: '역방향 애니메이션 중에는 측정 프레임 없음');
    expect(results, isEmpty);

    for (var i = 0; i < 4; i++) {
      await pumpQuiet(tester, const Duration(milliseconds: 100));
    }
    expect(find.text(cancel), findsNothing, reason: '라우트 completed');
    expect(results.map((r) => r.outcome), [AdFirstFrameOutcome.obscured]);
    expect(probes, isEmpty);
  });

  testWidgets('resume after the dialog fully closes, then the first frame -> '
      'normal estimate', (tester) async {
    mockSupported(tester, supported: true);
    final (:attempt, :channel) = arm();
    final platform = _FakeVideoPlatform();
    await open(tester, attempt: attempt, channel: channel, platform: platform);
    await tapClose(tester);
    await tapDialogButton(tester, l10n(tester).dialog_button_cancel);
    expect(find.text(l10n(tester).dialog_button_cancel), findsNothing);
    expect(platform.playCalls, 2, reason: '이어보기 재생은 그대로다');
    expect(results, isEmpty);

    now += const Duration(milliseconds: 700);
    await channel.debugDeliver(_FakeVideoPlatform.playerId);
    await pumpQuiet(tester);
    expect(probes, hasLength(1));
    reportRaster(probes.single.frame, probes.single.drawnAt);
    expect(results.single.outcome, AdFirstFrameOutcome.renderedEstimate);
    expect(results.single.elapsed, const Duration(milliseconds: 708));
  });

  testWidgets(
    'signal under the own close confirmation, then confirm -> cancelled, '
    'not obscured',
    (tester) async {
      mockSupported(tester, supported: true);
      final (:attempt, :channel) = arm();
      await open(
        tester,
        attempt: attempt,
        channel: channel,
        platform: _FakeVideoPlatform(),
      );
      await tapClose(tester);
      final ok = l10n(tester).dialog_button_ok;
      await channel.debugDeliver(_FakeVideoPlatform.playerId);
      await pumpQuiet(tester);
      expect(results, isEmpty);
      await tapDialogButton(tester, ok);
      expect(results.map((r) => r.outcome), [AdFirstFrameOutcome.cancelled]);
    },
  );

  testWidgets(
    'signal under the own close confirmation, then resume -> obscured',
    (tester) async {
      mockSupported(tester, supported: true);
      final (:attempt, :channel) = arm();
      final platform = _FakeVideoPlatform();
      await open(
        tester,
        attempt: attempt,
        channel: channel,
        platform: platform,
      );
      await tapClose(tester);
      final cancel = l10n(tester).dialog_button_cancel;
      await channel.debugDeliver(_FakeVideoPlatform.playerId);
      await pumpQuiet(tester);
      await tapDialogButton(tester, cancel);
      expect(find.byType(AdShortformFullscreenPage), findsOneWidget);
      expect(platform.playCalls, 2, reason: '이어보기 재생은 그대로다');
      expect(results.map((r) => r.outcome), [AdFirstFrameOutcome.obscured]);
    },
  );

  testWidgets('system back before the first frame -> back_navigation', (
    tester,
  ) async {
    mockSupported(tester, supported: true);
    final (:attempt, :channel) = arm();
    await open(
      tester,
      attempt: attempt,
      channel: channel,
      platform: _FakeVideoPlatform(),
    );
    await tester.binding.handlePopRoute();
    await settleQuiet(tester);
    expect(find.byType(AdShortformFullscreenPage), findsNothing);
    expect(results.map((r) => r.outcome), [AdFirstFrameOutcome.backNavigation]);
  });

  testWidgets('texture attached, no signal for the watchdog -> no_signal', (
    tester,
  ) async {
    mockSupported(tester, supported: true);
    final (:attempt, :channel) = arm();
    await open(
      tester,
      attempt: attempt,
      channel: channel,
      platform: _FakeVideoPlatform(),
    );
    await pumpQuiet(tester, attempt.noSignalTimeout);
    expect(results.map((r) => r.outcome), [AdFirstFrameOutcome.noSignal]);
    await popFromOutside(tester);
    expect(results, hasLength(1));
  });

  testWidgets('binary without the native patch -> unsupported, playback kept', (
    tester,
  ) async {
    mockSupported(tester, supported: false);
    final (:attempt, :channel) = arm();
    final platform = _FakeVideoPlatform();
    await open(tester, attempt: attempt, channel: channel, platform: platform);

    expect(results.map((r) => r.outcome), [AdFirstFrameOutcome.unsupported]);
    expect(find.byType(VideoPlayer), findsOneWidget);
    expect(platform.playCalls, 1);
    await popFromOutside(tester);
    expect(results, hasLength(1));
  });

  testWidgets('load failure -> load_failed, dialog unchanged', (tester) async {
    mockSupported(tester, supported: true);
    final (:attempt, :channel) = arm();
    final platform = _FakeVideoPlatform(autoInitialize: false);
    await open(tester, attempt: attempt, channel: channel, platform: platform);

    platform.emitError();
    await pumpQuiet(tester);
    await pumpQuiet(tester, const Duration(milliseconds: 300));
    expect(find.text('광고 로드에 실패했습니다. 다시 시도해주세요.'), findsOneWidget);
    expect(results.map((r) => r.outcome), [AdFirstFrameOutcome.loadFailed]);
  });

  testWidgets('no attempt (ttja / telemetry off) keeps the baseline page', (
    tester,
  ) async {
    final (attempt: unused, :channel) = arm();
    unused.finish(AdFirstFrameOutcome.error); // 이 테스트의 측정은 쓰지 않는다
    results.clear();
    final platform = _FakeVideoPlatform();
    await open(tester, attempt: null, channel: channel, platform: platform);
    expect(find.byType(VideoPlayer), findsOneWidget);
    expect(find.byKey(const Key('ad-shortform-close')), findsOneWidget);
    expect(platform.playCalls, 1);
    await channel.debugDeliver(_FakeVideoPlatform.playerId);
    await popFromOutside(tester);
    expect(results, isEmpty);
    expect(probes, isEmpty);
  });
}

/// initialized(자동/수동)·오류 이벤트만 다루는 최소 가짜 플랫폼.
class _FakeVideoPlatform extends VideoPlayerPlatform {
  _FakeVideoPlatform({this.autoInitialize = true});

  static const int playerId = 7;
  final bool autoInitialize;

  // 단일 구독 + async onCancel: 컨트롤러 dispose 가 가짜 시간 안에서 끝나게 한다.
  late final _events = StreamController<VideoEvent>(
    onListen: () {
      if (autoInitialize) scheduleMicrotask(emitInitialized);
    },
    onCancel: () async {},
  );

  int playCalls = 0;

  void emitInitialized() {
    _events.add(
      VideoEvent(
        eventType: VideoEventType.initialized,
        duration: const Duration(seconds: 19),
        size: const Size(1080, 1920),
        rotationCorrection: 0,
      ),
    );
  }

  void emitError() {
    _events.addError(
      PlatformException(code: 'VideoError', message: 'decoder failed'),
    );
  }

  @override
  Future<void> init() async {}

  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}

  @override
  Future<int?> create(DataSource dataSource) async => playerId;

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async =>
      playerId;

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => _events.stream;

  @override
  Future<void> setLooping(int playerId, bool looping) async {}

  @override
  Future<void> setVolume(int playerId, double volume) async {}

  @override
  Future<void> play(int playerId) async {
    playCalls += 1;
  }

  @override
  Future<void> pause(int playerId) async {}

  @override
  Future<void> seekTo(int playerId, Duration position) async {}

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}

  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;

  @override
  Future<void> dispose(int playerId) async {}

  @override
  Widget buildView(int playerId) => const SizedBox.shrink();

  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      const SizedBox.shrink();
}
