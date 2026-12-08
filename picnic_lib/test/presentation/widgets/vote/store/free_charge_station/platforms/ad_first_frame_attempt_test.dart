import 'dart:ui' show FrameTiming;

import 'package:fake_async/fake_async.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/presentation/widgets/vote/store/free_charge_station/platforms/ad_first_frame_attempt.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// 프레임 요청·FrameTiming 보고를 손으로 진행하는 가짜 소스.
class _FakeFrames implements AdFrameSource {
  final requests = <void Function(AdProbeFrame)>[];
  final listeners = <AdTimingsListener>[];

  @override
  void requestFrame(void Function(AdProbeFrame frame) onFrame) =>
      requests.add(onFrame);

  @override
  void addTimingsListener(AdTimingsListener listener) =>
      listeners.add(listener);

  @override
  void removeTimingsListener(AdTimingsListener listener) =>
      listeners.remove(listener);

  /// 가장 오래된 요청의 프레임을 그린다(그 프레임의 post-frame 단계).
  void draw(AdProbeFrame frame) => requests.removeAt(0)(frame);

  void report(List<AdRasterTiming> timings) {
    for (final l in List.of(listeners)) {
      l(timings);
    }
  }
}

const _ms = Duration(milliseconds: 1);

/// [began] 에 begin 콜백이 돈 프레임 [n]. post-frame 은 4ms 뒤.
AdProbeFrame _frame(int n, Duration began) =>
    AdProbeFrame(frameNumber: n, beganAt: began, postFrameAt: began + _ms * 4);

/// 같은 시계 영역의 정상 단계 순서. 래스터 완료 = began + [raster].
AdRasterTiming _timing(
  int n,
  Duration began, {
  Duration raster = const Duration(milliseconds: 9),
}) => AdRasterTiming(
  frameNumber: n,
  buildStart: began - const Duration(microseconds: 500),
  buildFinish: began + _ms * 3,
  rasterStart: began + _ms * 4,
  rasterFinish: began + raster,
);

void main() {
  late Duration now;
  late List<AdFirstFrameResult> results;
  late bool visible;
  late bool textureInFrame;
  late _FakeFrames frames;

  setUp(() {
    now = const Duration(seconds: 10);
    results = [];
    visible = true;
    textureInFrame = true;
    frames = _FakeFrames();
  });

  void advance(FakeAsync async, int ms) {
    now += Duration(milliseconds: ms);
    async.elapse(Duration(milliseconds: ms));
  }

  AdFirstFrameAttempt start() => AdFirstFrameAttempt(
    now: () => now,
    sink: results.add,
    frameSource: frames,
    observeLifecycle: false,
  );

  AdFirstFrameAttempt attached() {
    final a = start();
    a.attachPlayer(
      7,
      isVisible: () => visible,
      hasTextureInFrame: () => textureInFrame,
    );
    return a;
  }

  group('rendered estimate', () {
    test('ends at the raster finish of the new frame after the signal', () {
      fakeAsync((async) {
        final a = attached();
        advance(async, 300);
        a.onTextureAttached();
        expect(frames.requests, isEmpty, reason: '신호 전에는 측정 프레임이 없다');
        advance(async, 500);
        a.onNativeFirstFrame(7, now);
        expect(frames.requests, hasLength(1), reason: '신호 뒤에 새 프레임 요청');
        advance(async, 10);
        final began = now;
        frames.draw(_frame(41, began));
        expect(results, isEmpty, reason: 'post-frame 만으로는 끝내지 않는다');
        expect(a.isAwaitingRasterTiming, isTrue);

        // 엔진이 묶어서 900ms 늦게 보낸다. 지연은 지표에 들어가지 않는다.
        advance(async, 900);
        frames.report([_timing(41, began)]);
        expect(results.single.outcome, AdFirstFrameOutcome.renderedEstimate);
        expect(
          results.single.elapsed,
          const Duration(milliseconds: 300 + 500 + 10 + 9),
        );
        expect(frames.listeners, isEmpty, reason: '결과 뒤 보고 구독 해제');

        // 중복·늦은 호출은 무시된다.
        frames.report([_timing(41, began)]);
        a.finishOnDispose();
        a.onLifecycle(AppLifecycleState.paused);
        expect(results, hasLength(1));
      });
    });

    test('native signal before the texture waits for the widget', () {
      fakeAsync((async) {
        final a = attached();
        advance(async, 200);
        a.onNativeFirstFrame(7, now); // Android: 표면에 먼저 렌더
        expect(frames.requests, isEmpty, reason: '위젯이 없으면 측정하지 않는다');
        advance(async, 150);
        a.onTextureAttached();
        expect(frames.requests, hasLength(1));
        final began = now + _ms * 5;
        frames.draw(_frame(3, began));
        frames.report([_timing(3, began)]);
        expect(results.single.outcome, AdFirstFrameOutcome.renderedEstimate);
        expect(results.single.elapsed, const Duration(milliseconds: 364));
      });
    });

    test('post-frame and decoder signal alone never finish', () {
      fakeAsync((async) {
        final a = attached();
        a.onTextureAttached();
        a.onNativeFirstFrame(7, now);
        frames.draw(_frame(5, now));
        advance(async, 4999);
        expect(results, isEmpty);
        advance(async, 1);
        expect(results.single.outcome, AdFirstFrameOutcome.timingUnavailable);
        expect(a.isObservingLifecycle, isFalse);
      });
    });

    test('older frames are never paired', () {
      fakeAsync((async) {
        final a = attached();
        a.onTextureAttached();
        a.onNativeFirstFrame(7, now);
        final began = now + _ms * 5;
        frames.draw(_frame(20, began));
        // 신호 전 프레임(19)·더 오래된 프레임의 시각.
        frames.report([_timing(18, began), _timing(19, began)]);
        expect(results, isEmpty);
        expect(frames.requests, isEmpty, reason: '이전 프레임은 재요청 사유가 아니다');
        frames.report([_timing(20, began, raster: _ms * 12)]);
        expect(results.single.outcome, AdFirstFrameOutcome.renderedEstimate);
        expect(results.single.elapsed, const Duration(milliseconds: 17));
        expect(a.isFinished, isTrue);
      });
    });

    test('a skipped frame is not paired; a fresh frame is requested', () {
      fakeAsync((async) {
        final a = attached();
        a.onTextureAttached();
        a.onNativeFirstFrame(7, now);
        final began = now + _ms * 5;
        frames.draw(_frame(30, began));
        // 30 의 시각 없이 뒤 프레임만 보고 → 30 은 건너뛴 것으로 본다.
        frames.report([_timing(31, began + _ms * 16)]);
        expect(results, isEmpty);
        expect(frames.requests, hasLength(1));
        final began2 = began + _ms * 40;
        frames.draw(_frame(33, began2));
        frames.report([_timing(32, began2), _timing(33, began2)]);
        expect(results.single.outcome, AdFirstFrameOutcome.renderedEstimate);
        expect(results.single.elapsed, const Duration(milliseconds: 54));
        expect(a.outcome, AdFirstFrameOutcome.renderedEstimate);
      });
    });

    test('out-of-order timings: early report and reversed batch', () {
      fakeAsync((async) {
        final a = attached();
        a.onTextureAttached();
        a.onNativeFirstFrame(7, now);
        final began = now + _ms * 5;
        // 식별 전에 도착한 보고(뒤바뀐 순서)는 잠시 보관된다.
        frames.report([_timing(51, began + _ms * 16), _timing(50, began)]);
        expect(results, isEmpty);
        frames.draw(_frame(50, began));
        expect(results.single.outcome, AdFirstFrameOutcome.renderedEstimate);
        expect(results.single.elapsed, const Duration(milliseconds: 14));
        expect(a.isFinished, isTrue);
      });
    });

    test('mismatched clock domain or phase order -> timing_unavailable', () {
      fakeAsync((async) {
        final a = attached();
        a.onTextureAttached();
        a.onNativeFirstFrame(7, now);
        final began = now + _ms * 5;
        frames.draw(_frame(60, began));
        const shift = Duration(hours: 1); // 다른 시계 영역
        final t = _timing(60, began);
        frames.report([
          AdRasterTiming(
            frameNumber: 60,
            buildStart: t.buildStart + shift,
            buildFinish: t.buildFinish + shift,
            rasterStart: t.rasterStart + shift,
            rasterFinish: t.rasterFinish + shift,
          ),
        ]);
        expect(results.single.outcome, AdFirstFrameOutcome.timingUnavailable);
        expect(a.isFinished, isTrue);
      });
    });

    test('engine without frame numbers -> timing_unavailable', () {
      fakeAsync((async) {
        final a = attached();
        a.onTextureAttached();
        a.onNativeFirstFrame(7, now);
        frames.draw(_frame(-1, now));
        expect(results.single.outcome, AdFirstFrameOutcome.timingUnavailable);
        expect(a.isFinished, isTrue);
      });
    });

    test('texture missing from the probe frame -> re-probe, then give up', () {
      fakeAsync((async) {
        final a = attached();
        a.onTextureAttached();
        a.onNativeFirstFrame(7, now);
        textureInFrame = false;
        frames.draw(_frame(1, now));
        frames.draw(_frame(2, now));
        expect(results, isEmpty);
        frames.draw(_frame(3, now));
        expect(results.single.outcome, AdFirstFrameOutcome.timingUnavailable);
        expect(frames.requests, isEmpty);
        expect(a.isFinished, isTrue);
      });
    });

    test('frames from another player or before the tap are ignored', () {
      fakeAsync((async) {
        final a = attached();
        a.onTextureAttached();
        a.onNativeFirstFrame(8, now); // 다른(미리 만든) 플레이어
        a.onNativeFirstFrame(7, now - const Duration(seconds: 1)); // 탭 이전
        expect(frames.requests, isEmpty);
        a.onNativeFirstFrame(7, now);
        expect(frames.requests, hasLength(1));
      });
    });

    test('a native frame before attachPlayer is ignored', () {
      fakeAsync((async) {
        final a = start();
        a.onNativeFirstFrame(7, now);
        a.onTextureAttached();
        expect(frames.requests, isEmpty);
        expect(results, isEmpty);
      });
    });
  });

  group('visibility', () {
    test('route covered on the probe frame -> obscured', () {
      fakeAsync((async) {
        final a = attached();
        a.onTextureAttached();
        visible = false; // 다른 라우트가 덮음
        a.onNativeFirstFrame(7, now);
        frames.draw(_frame(9, now));
        expect(results.single.outcome, AdFirstFrameOutcome.obscured);
        expect(a.isFinished, isTrue);
      });
    });

    test('route not visible when the texture attaches -> obscured', () {
      fakeAsync((async) {
        visible = false;
        final a = attached();
        a.onTextureAttached();
        expect(results.single.outcome, AdFirstFrameOutcome.obscured);
        expect(a.isFinished, isTrue);
      });
    });

    test('a throwing visibility check counts as not visible', () {
      fakeAsync((async) {
        final a = start();
        a.attachPlayer(7, isVisible: () => throw StateError('gone'));
        a.onTextureAttached();
        expect(results.single.outcome, AdFirstFrameOutcome.obscured);
        expect(a.isFinished, isTrue);
      });
    });
  });

  group('close, back and watchdog', () {
    test('accepted close after the layer attached -> cancelled', () {
      fakeAsync((async) {
        final a = attached();
        a.onTextureAttached();
        advance(async, 2000);
        a.onCloseAccepted();
        a.finishOnDispose();
        expect(results.map((r) => r.outcome), [AdFirstFrameOutcome.cancelled]);
        advance(async, 30000);
        expect(results, hasLength(1), reason: '워치독이 뒤따르지 않는다');
      });
    });

    test(
      'signal under the own close confirmation, then accept -> cancelled',
      () {
        fakeAsync((async) {
          final a = attached();
          a.onTextureAttached();
          a.onCloseConfirmationShown();
          visible = false; // 확인 다이얼로그가 라우트를 덮는다
          a.onNativeFirstFrame(7, now);
          expect(results, isEmpty);
          expect(frames.requests, isEmpty);
          a.onCloseAccepted();
          expect(results.map((r) => r.outcome), [
            AdFirstFrameOutcome.cancelled,
          ]);
          expect(a.isFinished, isTrue);
        });
      },
    );

    test(
      'probe frame drawn under the own confirmation, accept -> cancelled',
      () {
        fakeAsync((async) {
          final a = attached();
          a.onTextureAttached();
          a.onNativeFirstFrame(7, now);
          a.onCloseConfirmationShown();
          visible = false;
          frames.draw(_frame(4, now));
          expect(results, isEmpty);
          a.onCloseAccepted();
          expect(results.map((r) => r.outcome), [
            AdFirstFrameOutcome.cancelled,
          ]);
          expect(a.isFinished, isTrue);
        });
      },
    );

    test('signal under the own confirmation, then resume -> obscured', () {
      fakeAsync((async) {
        final a = attached();
        a.onTextureAttached();
        a.onCloseConfirmationShown();
        a.onNativeFirstFrame(7, now);
        a.onCloseConfirmationDismissed();
        expect(results.map((r) => r.outcome), [AdFirstFrameOutcome.obscured]);
        expect(a.isFinished, isTrue);
      });
    });

    test('confirmation dismissed without a signal keeps measuring', () {
      fakeAsync((async) {
        final a = attached();
        a.onTextureAttached();
        a.onCloseConfirmationShown();
        a.onCloseConfirmationDismissed();
        expect(results, isEmpty);
        a.onNativeFirstFrame(7, now);
        final began = now + _ms * 2;
        frames.draw(_frame(8, began));
        frames.report([_timing(8, began)]);
        expect(results.single.outcome, AdFirstFrameOutcome.renderedEstimate);
        expect(a.isFinished, isTrue);
      });
    });

    test('true no-signal: watchdog after the texture attached', () {
      fakeAsync((async) {
        final a = attached();
        a.onTextureAttached();
        advance(async, 19999);
        expect(results, isEmpty);
        advance(async, 1);
        expect(results.single.outcome, AdFirstFrameOutcome.noSignal);
        expect(results.single.elapsed, const Duration(seconds: 20));
        expect(a.isFinished, isTrue);
      });
    });

    test(
      'watchdog during the own confirmation: accept wins, resume reports',
      () {
        fakeAsync((async) {
          final accepted = attached();
          accepted.onTextureAttached();
          accepted.onCloseConfirmationShown();
          advance(async, 25000);
          expect(results, isEmpty);
          accepted.onCloseAccepted();
          expect(results.map((r) => r.outcome), [
            AdFirstFrameOutcome.cancelled,
          ]);

          results.clear();
          final resumed = attached();
          resumed.onTextureAttached();
          resumed.onCloseConfirmationShown();
          advance(async, 25000);
          resumed.onCloseConfirmationDismissed();
          expect(results.map((r) => r.outcome), [AdFirstFrameOutcome.noSignal]);
        });
      },
    );

    test('prompt opened before the texture attached, then confirm -> '
        'cancelled', () {
      fakeAsync((async) {
        final a = attached();
        a.onCloseConfirmationShown();
        visible = false;
        a.onTextureAttached(); // 확인 창 아래에서 붙음
        expect(results, isEmpty, reason: 'obscured 로 끝내지 않는다');
        a.onNativeFirstFrame(7, now);
        expect(frames.requests, isEmpty);
        a.onCloseAccepted();
        expect(results.map((r) => r.outcome), [AdFirstFrameOutcome.cancelled]);
      });
    });

    test('signal before, texture attached under the prompt, resume -> '
        'obscured', () {
      fakeAsync((async) {
        final a = attached();
        a.onNativeFirstFrame(7, now);
        a.onCloseConfirmationShown();
        a.onTextureAttached();
        expect(frames.requests, isEmpty);
        a.onCloseConfirmationDismissed();
        expect(results.map((r) => r.outcome), [AdFirstFrameOutcome.obscured]);
      });
    });

    test('prompt before attach, dismissed with nothing under it -> normal '
        'measurement resumes', () {
      fakeAsync((async) {
        final a = attached();
        a.onCloseConfirmationShown();
        a.onTextureAttached();
        advance(async, 400); // 역방향 애니메이션 끝(completed)까지
        a.onCloseConfirmationDismissed();
        expect(results, isEmpty);
        advance(async, 100);
        a.onNativeFirstFrame(7, now);
        expect(frames.requests, hasLength(1));
        final began = now + _ms * 3;
        frames.draw(_frame(12, began));
        frames.report([_timing(12, began)]);
        expect(results.single.outcome, AdFirstFrameOutcome.renderedEstimate);
        expect(results.single.elapsed, const Duration(milliseconds: 512));
      });
    });

    test('raster finished inside the prompt window is never an estimate', () {
      fakeAsync((async) {
        // 확인 창이 열린 뒤 래스터가 끝났고, 시각 보고는 창이 열려 있을 때 온다.
        final accepted = attached();
        accepted.onTextureAttached();
        accepted.onNativeFirstFrame(7, now);
        final began = now;
        frames.draw(_frame(50, began));
        advance(async, 2); // 래스터(began+9ms) 전에 X
        accepted.onCloseConfirmationShown();
        advance(async, 500);
        frames.report([_timing(50, began)]);
        expect(results, isEmpty);
        accepted.onCloseAccepted();
        expect(results.map((r) => r.outcome), [AdFirstFrameOutcome.cancelled]);

        // 같은 경우에 이어보기를 고르면 obscured.
        results.clear();
        final resumed = attached();
        resumed.onTextureAttached();
        resumed.onNativeFirstFrame(7, now);
        final began2 = now;
        frames.draw(_frame(60, began2));
        advance(async, 2);
        resumed.onCloseConfirmationShown();
        advance(async, 500);
        frames.report([_timing(60, began2)]);
        resumed.onCloseConfirmationDismissed();
        expect(results.map((r) => r.outcome), [AdFirstFrameOutcome.obscured]);

        // 창이 닫힌(completed) 뒤에 늦게 온 보고도 같다.
        results.clear();
        final afterClose = attached();
        afterClose.onTextureAttached();
        afterClose.onNativeFirstFrame(7, now);
        final began3 = now;
        frames.draw(_frame(70, began3));
        advance(async, 2);
        afterClose.onCloseConfirmationShown();
        advance(async, 400);
        afterClose.onCloseConfirmationDismissed();
        expect(results, isEmpty, reason: '후보가 남아 있어 아직 판단하지 않는다');
        frames.report([_timing(70, began3)]);
        expect(results.map((r) => r.outcome), [AdFirstFrameOutcome.obscured]);
      });
    });

    test('raster finished before the prompt opened keeps the estimate', () {
      fakeAsync((async) {
        final a = attached();
        a.onTextureAttached();
        a.onNativeFirstFrame(7, now);
        final began = now;
        frames.draw(_frame(80, began));
        advance(async, 20); // 래스터(began+9ms) 뒤에 X
        a.onCloseConfirmationShown();
        advance(async, 700);
        frames.report([_timing(80, began)]); // 묶음 보고가 창 열린 뒤 도착
        expect(results.single.outcome, AdFirstFrameOutcome.renderedEstimate);
        expect(results.single.elapsed, const Duration(milliseconds: 9));
      });
    });

    test('pop the page did not start -> back_navigation', () {
      fakeAsync((async) {
        final a = attached();
        a.onTextureAttached();
        a.onBackNavigation();
        a.finishOnDispose();
        expect(results.map((r) => r.outcome), [
          AdFirstFrameOutcome.backNavigation,
        ]);
        expect(a.isFinished, isTrue);
      });
    });

    test('disposed without any reason -> route_removed', () {
      fakeAsync((async) {
        final a = start();
        a.finishOnDispose();
        expect(results.single.outcome, AdFirstFrameOutcome.routeRemoved);
        expect(a.isFinished, isTrue);
      });
    });
  });

  group('viewport size changes', () {
    late Size size;

    AdFirstFrameAttempt sized() {
      final a = AdFirstFrameAttempt(
        now: () => now,
        sink: results.add,
        frameSource: frames,
        viewSize: () => size,
        observeLifecycle: false,
      );
      a.attachPlayer(
        7,
        isVisible: () => visible,
        hasTextureInFrame: () => textureInFrame,
      );
      return a;
    }

    setUp(() => size = const Size(1080, 1920));

    test('late timing of a frame from before the resize is not paired; a '
        'new frame at the stable size is', () {
      fakeAsync((async) {
        final a = sized();
        a.onTextureAttached();
        a.onNativeFirstFrame(7, now);
        final old = now;
        frames.draw(_frame(20, old));
        expect(a.isAwaitingRasterTiming, isTrue);

        size = const Size(1920, 1080); // 회전
        a.onViewMetricsChanged();
        expect(a.isAwaitingRasterTiming, isFalse, reason: '후보를 버린다');
        expect(a.isWaitingForStableViewport, isTrue);
        expect(frames.requests, isEmpty);

        advance(async, 50);
        frames.report([_timing(20, old)]); // 버려졌을 수 있는 장면의 늦은 보고
        expect(results, isEmpty);

        advance(async, 300); // 크기 안정
        expect(frames.requests, hasLength(1), reason: '새 측정 프레임');
        final began = now;
        frames.draw(_frame(23, began));
        frames.report([_timing(22, began), _timing(23, began)]);
        expect(results.single.outcome, AdFirstFrameOutcome.renderedEstimate);
        expect(results.single.elapsed, const Duration(milliseconds: 359));
      });
    });

    test('probe requested before the resize and early timings are dropped', () {
      fakeAsync((async) {
        final a = sized();
        a.onTextureAttached();
        a.onNativeFirstFrame(7, now);
        expect(frames.requests, hasLength(1));
        final old = now;
        frames.report([_timing(40, old)]); // 식별 전에 먼저 온 보고(보관)
        size = const Size(1080, 2000);
        a.onViewMetricsChanged();
        frames.draw(_frame(40, old)); // 크기 변경 전 요청의 프레임
        expect(a.isAwaitingRasterTiming, isFalse, reason: '옛 요청은 무시');
        expect(results, isEmpty);

        advance(async, 300);
        expect(frames.requests, hasLength(1));
        final began = now;
        frames.draw(_frame(41, began));
        frames.report([_timing(41, began)]);
        expect(results.single.outcome, AdFirstFrameOutcome.renderedEstimate);
        expect(results.single.elapsed, const Duration(milliseconds: 309));
      });
    });

    test('metrics change with the same size (insets only) is ignored', () {
      fakeAsync((async) {
        final a = sized();
        a.onTextureAttached();
        a.onNativeFirstFrame(7, now);
        final began = now;
        frames.draw(_frame(9, began));
        a.onViewMetricsChanged();
        expect(a.isAwaitingRasterTiming, isTrue);
        expect(a.isWaitingForStableViewport, isFalse);
        frames.report([_timing(9, began)]);
        expect(results.single.outcome, AdFirstFrameOutcome.renderedEstimate);
      });
    });

    test('a signal while the size settles waits for the stable size', () {
      fakeAsync((async) {
        final a = sized();
        a.onTextureAttached();
        size = const Size(1920, 1080);
        a.onViewMetricsChanged();
        advance(async, 100);
        size = const Size(1920, 1000);
        a.onViewMetricsChanged(); // 계속 바뀌는 중: 대기만 다시 시작
        a.onNativeFirstFrame(7, now);
        expect(frames.requests, isEmpty);
        advance(async, 299);
        expect(frames.requests, isEmpty);
        advance(async, 1);
        expect(frames.requests, hasLength(1));
        final began = now;
        frames.draw(_frame(5, began));
        frames.report([_timing(5, began)]);
        expect(results.single.outcome, AdFirstFrameOutcome.renderedEstimate);
      });
    });

    test('too many invalidating resizes -> timing_unavailable', () {
      fakeAsync((async) {
        final a = sized();
        a.onTextureAttached();
        a.onNativeFirstFrame(7, now);
        for (var i = 0; i < 3; i++) {
          frames.draw(_frame(100 + i, now));
          size = Size(1080, 1920.0 + i + 1);
          a.onViewMetricsChanged();
          advance(async, 300);
        }
        expect(results.single.outcome, AdFirstFrameOutcome.timingUnavailable);
        expect(a.isWaitingForStableViewport, isFalse);
      });
    });

    test('resize while a close is pending ends with the close reason', () {
      fakeAsync((async) {
        final a = sized();
        a.onTextureAttached();
        a.onNativeFirstFrame(7, now);
        frames.draw(_frame(30, now));
        advance(async, 3);
        a.onBackNavigation();
        size = const Size(1920, 1080);
        a.onViewMetricsChanged();
        expect(results.single.outcome, AdFirstFrameOutcome.backNavigation);
        expect(results.single.elapsed, const Duration(milliseconds: 3));
      });
    });

    testWidgets('the lifecycle observer forwards didChangeMetrics', (
      tester,
    ) async {
      final a = AdFirstFrameAttempt(
        now: () => now,
        sink: results.add,
        frameSource: frames,
        viewSize: () => size,
      );
      a.attachPlayer(7);
      a.onTextureAttached();
      a.onNativeFirstFrame(7, now);
      frames.draw(_frame(15, now));
      size = const Size(1920, 1080);
      tester.binding.handleMetricsChanged();
      expect(a.isAwaitingRasterTiming, isFalse);
      expect(a.isWaitingForStableViewport, isTrue);
      a.finish(AdFirstFrameOutcome.error);
      expect(a.isWaitingForStableViewport, isFalse);
    });
  });

  group('end while the raster timing is pending', () {
    AdFirstFrameAttempt probed(Duration began) {
      final a = attached();
      a.onTextureAttached();
      a.onNativeFirstFrame(7, now);
      frames.draw(_frame(70, began));
      return a;
    }

    test('close after the raster finish keeps the estimate', () {
      fakeAsync((async) {
        final began = now + _ms * 5;
        final a = probed(began);
        advance(async, 100); // 래스터(began+9ms) 뒤에 닫음
        a.onCloseAccepted();
        expect(results, isEmpty);
        frames.report([_timing(70, began)]);
        expect(results.single.outcome, AdFirstFrameOutcome.renderedEstimate);
        expect(results.single.elapsed, const Duration(milliseconds: 14));
        expect(a.isFinished, isTrue);
      });
    });

    test('background before the raster finish -> background', () {
      fakeAsync((async) {
        final began = now + _ms * 5;
        final a = probed(began);
        advance(async, 6); // began+1ms: 래스터 완료 전
        a.onLifecycle(AppLifecycleState.hidden);
        frames.report([_timing(70, began)]);
        expect(results.single.outcome, AdFirstFrameOutcome.background);
        expect(results.single.elapsed, const Duration(milliseconds: 6));
        expect(a.isFinished, isTrue);
      });
    });

    test('timing never arrives after close -> the close reason', () {
      fakeAsync((async) {
        final a = probed(now);
        advance(async, 50);
        a.onBackNavigation();
        advance(async, 5000);
        expect(results.single.outcome, AdFirstFrameOutcome.backNavigation);
        expect(results.single.elapsed, const Duration(milliseconds: 50));
        expect(a.isFinished, isTrue);
      });
    });
  });

  test('background before the first frame; inactive alone does not end', () {
    fakeAsync((async) {
      final a = attached();
      a.onLifecycle(AppLifecycleState.inactive);
      expect(results, isEmpty);
      advance(async, 70);
      a.onLifecycle(AppLifecycleState.hidden);
      expect(results.single.outcome, AdFirstFrameOutcome.background);
      expect(results.single.elapsed, const Duration(milliseconds: 70));
      a.onTextureAttached();
      a.onNativeFirstFrame(7, now);
      expect(results, hasLength(1));
      expect(frames.requests, isEmpty);
    });
  });

  test('first finish wins', () {
    fakeAsync((async) {
      final a = start();
      a.finish(AdFirstFrameOutcome.blocked);
      a.finish(AdFirstFrameOutcome.loadFailed);
      a.finishOnDispose();
      expect(results.map((r) => r.outcome), [AdFirstFrameOutcome.blocked]);
    });
  });

  test('a throwing sink does not break the ad flow', () {
    final a = AdFirstFrameAttempt(
      now: () => now,
      sink: (_) => throw StateError('sentry down'),
      frameSource: frames,
      observeLifecycle: false,
    );
    expect(() => a.finish(AdFirstFrameOutcome.error), returnsNormally);
    expect(a.outcome, AdFirstFrameOutcome.error);
  });

  group('lifecycle observation from the tap', () {
    testWidgets('observer attaches at creation and detaches on the result', (
      tester,
    ) async {
      final a = AdFirstFrameAttempt(
        now: () => now,
        sink: results.add,
        frameSource: frames,
      );
      expect(a.isObservingLifecycle, isTrue);
      a.finish(AdFirstFrameOutcome.preflightRejected);
      expect(a.isObservingLifecycle, isFalse);
    });

    testWidgets('leave and resume while preflight waits -> one background', (
      tester,
    ) async {
      addTearDown(
        () => tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );
      final a = AdFirstFrameAttempt(
        now: () => now,
        sink: results.add,
        frameSource: frames,
      );
      // 사전 확인(로그인·한도)이 아직 응답하지 않은 상태: 플레이어 없음.
      now += const Duration(milliseconds: 120);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      expect(results, isEmpty);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      expect(results.map((r) => r.outcome), [AdFirstFrameOutcome.background]);
      expect(results.single.elapsed, const Duration(milliseconds: 120));
      expect(a.isObservingLifecycle, isFalse, reason: '결과 즉시 관찰 해제');

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      // 사전 확인이 끝나 광고가 열려도 결과는 그대로다.
      a.attachPlayer(7);
      a.onTextureAttached();
      a.onNativeFirstFrame(7, now);
      expect(results, hasLength(1));
      expect(frames.requests, isEmpty);
    });
  });

  test('outcomes: every op is prefixed and distinct, no bare op', () {
    final ops = AdFirstFrameOutcome.values.map((o) => o.spanOp).toList();
    expect(ops.toSet(), hasLength(ops.length));
    for (final op in ops) {
      expect(op, startsWith('${AdFirstFrameOutcome.opPrefix}.'));
    }
    expect(ops, isNot(contains(AdFirstFrameOutcome.opPrefix)));
    expect(AdFirstFrameOutcome.values.map((o) => o.wireName), [
      'rendered_estimate',
      'preflight_rejected',
      'preflight_failed',
      'blocked',
      'load_failed',
      'cancelled',
      'back_navigation',
      'route_removed',
      'background',
      'obscured',
      'unsupported',
      'no_signal',
      'timing_unavailable',
      'error',
    ]);
    expect(
      AdFirstFrameOutcome.values.map((o) => o.wireName),
      isNot(contains('success')),
      reason: '추정치를 success 로 부르지 않는다',
    );
    expect(
      AdFirstFrameOutcome.renderedEstimate.spanStatus,
      const SpanStatus.ok(),
    );
    expect(adFirstFrameMeasure, 'raster_finish_estimate');
  });

  test('FrameTiming conversion keeps the engine frame number and phases', () {
    final timing = FrameTiming(
      vsyncStart: 1000,
      buildStart: 1100,
      buildFinish: 1400,
      rasterStart: 1500,
      rasterFinish: 1900,
      rasterFinishWallTime: 99999999,
      frameNumber: 42,
    );
    final t = AdRasterTiming.fromFrameTiming(timing);
    expect(t.frameNumber, 42);
    expect(t.buildStart, const Duration(microseconds: 1100));
    expect(t.buildFinish, const Duration(microseconds: 1400));
    expect(t.rasterStart, const Duration(microseconds: 1500));
    expect(t.rasterFinish, const Duration(microseconds: 1900));
  });

  test('telemetry is off unless the app turns it on', () {
    expect(AdFirstFrameTelemetry.enabled, isFalse);
  });

  test('Sentry sink completes without an initialized SDK', () async {
    await expectLater(
      sendAdFirstFrameToSentry(
        const AdFirstFrameResult(
          outcome: AdFirstFrameOutcome.renderedEstimate,
          elapsed: Duration(milliseconds: 1234),
        ),
      ),
      completes,
    );
  });
}
