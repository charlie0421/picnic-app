import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:picnic_lib/presentation/widgets/vote/store/free_charge_station/platforms/ad_first_frame_attempt.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// 자체숏폼 첫 프레임 지표의 Sentry 전송과 개인정보 경계.
///
/// ## 왜 전역 Hub 를 쓰지 않는가
///
/// 고정 버전 sentry 9.19.0 에서 전역 Hub 로 트랜잭션을 보내면:
/// - `Hub.captureTransaction` 이 시작 뒤의 전역 Scope(로그인 사용자, 태그,
///   extra, contexts, breadcrumbs)를 입힌다. 네이티브 보강 프로세서도 돈다.
/// - 봉투 헤더의 trace(동적 샘플링 컨텍스트)는 전역 전파 컨텍스트의
///   `trace_id`·`sample_rand` 를 쓴다. 같은 trace 의 다른 이벤트(사용자 id 가
///   붙은 오류 등)와 지표가 이어진다. 이 헤더·Scope 첨부·프로파일은
///   `beforeSendTransaction` **바깥**(sentry_client.dart 의 envelope 생성)에서
///   만들어져 콜백으로는 지울 수 없다.
/// - `startTransaction` 이 전역 전파 컨텍스트의 `sampleRand`·sampled 를 바꾼다.
///
/// 그래서 지표만 **격리된 Hub** 로 보낸다.
/// - 격리 Hub 는 자기 Scope·옵션을 갖는다. 전역 Scope·이벤트 프로세서·
///   통합·프로파일러·Scope 첨부가 없다. 지표마다 Scope 를 비워 `trace_id`·
///   `sample_rand` 를 새로 만든다(지표끼리도, 다른 이벤트와도 이어지지 않음).
///   비우기와 시작은 동시 전송에서도 하나씩 한다([_startIsolated]).
/// - 전송은 전역 옵션의 transport(모바일은 네이티브 SDK 경유의 일반 업로드)를
///   그대로 쓴다. 국가는 Sentry 가 그 업로드 요청으로 서버에서 추정한다.
/// - 격리 옵션의 **유일하고 마지막** `beforeSendTransaction` 이 [sanitize] 다.
///   허용 목록으로 이벤트를 새로 만든다.
/// - 전역 옵션에는 [install] 이 가드를 붙인다. 지표 표지가 전역 경로에 나타나면
///   (헤더를 지울 수 없으므로) 버린다. 다른 트랜잭션은 그대로 통과시킨다.
///
/// 보내는 값: 트랜잭션 이름, `span.op`, 상태, 시작·끝 시각(소요 시간), 태그
/// 3개(결과·경로·측정 방법), `contexts.os.name`(Android/iOS), 그리고 SDK 가
/// 옵션에서 채우는 release·dist·environment·platform·sdk. 사용자 id·이메일·IP,
/// 라우트, URL, 토큰, request, extra, breadcrumbs, 하위 span, trace data,
/// 기기·앱 contexts 는 보내지 않는다. 로그도 남기지 않는다.
abstract final class AdFirstFrameSentry {
  static const String _hintKey = 'picnic.ad_first_frame_metric';
  static const String _tagOutcome = 'ad_first_frame.outcome';
  static const String _tagPath = 'ad_first_frame.path';
  static const String _tagMeasure = 'ad_first_frame.measure';

  static SentryOptions? _global;
  static SentryOptions? _metricOptions;
  static Hub? _metricHub;

  /// 전역 Sentry 설정 훅. `SentryFlutter.init` 콜백의 **마지막**에 부른다.
  ///
  /// 전역 옵션을 기억하고(격리 Hub 의 transport·release 출처), 전역
  /// `beforeSendTransaction` 끝에 지표 가드를 붙인다. 기존 콜백이 있으면 먼저
  /// 돌리고, 지표 표지가 없는 트랜잭션은 같은 객체를 그대로 돌려준다.
  static void install(SentryOptions options) {
    _global = options;
    _metricOptions = null;
    _metricHub = null;
    final previous = options.beforeSendTransaction;
    if (previous == null) {
      options.beforeSendTransaction = _globalGuard;
      return;
    }
    options.beforeSendTransaction = (transaction, hint) async {
      final result = await previous(transaction, hint);
      if (result == null) return null;
      return _globalGuard(result, hint);
    };
  }

  /// 전역 경로의 가드: 지표 표지가 있으면 버린다(그 봉투 헤더는 전역 trace 에
  /// 이어져 있어 지울 수 없다). 표지가 없으면 그대로.
  static SentryTransaction? _globalGuard(
    SentryTransaction transaction,
    Hint hint,
  ) {
    if (hint.get(_hintKey) is _MetricMarker) return null;
    return transaction;
  }

  /// 결과 하나를 격리 Hub 로 보낸다. 던지지 않는다.
  ///
  /// [platform] 은 테스트용이다. Android·iOS 가 아니면 보내지 않는다.
  static Future<void> send(
    AdFirstFrameResult result, {
    TargetPlatform? platform,
    DateTime Function()? wallClock,
  }) async {
    try {
      final osName = switch (platform ?? defaultTargetPlatform) {
        TargetPlatform.android => 'Android',
        TargetPlatform.iOS => 'iOS',
        _ => null,
      };
      if (osName == null) return;
      final hub = _hubForSend();
      if (hub == null) return;
      final marker = _MetricMarker(result.outcome, osName);
      final end = (wallClock ?? DateTime.now)().toUtc();
      final transaction = await _startIsolated(
        hub,
        SentryTransactionContext(
          adFirstFrameTransactionName,
          marker.op,
          transactionNameSource: SentryTransactionNameSource.custom,
        ),
        // 단조 경과를 벽시계 끝에서 되돌려 시작을 잡는다. span.duration 이
        // 벽시계 변화와 무관하게 측정값과 같다.
        end.subtract(result.elapsed),
      );
      debugDecorate?.call(transaction);
      await transaction.finish(
        status: marker.status,
        endTimestamp: end,
        hint: Hint.withMap({_hintKey: marker}),
      );
    } catch (_) {
      // Sentry 미초기화·전송 실패는 삼킨다. 내용은 로그로 남기지 않는다.
    }
  }

  /// 격리 Scope 비우기와 루트 트랜잭션 생성을 한 번에 하나씩 한다.
  ///
  /// `scope.clear()` 는 비동기다. 두 지표가 동시에 오면 A 가 비우고 기다리는
  /// 사이 B 가 다시 비워, 둘 다 B 의 전파 컨텍스트로 시작한다(같은
  /// `trace_id`·`sample_rand`). 봉투 헤더의 trace 는 시작할 때 루트 span 에
  /// 고정되므로, 비우기부터 시작까지만 줄 세우면 된다. 끝내기·전송은 겹쳐도
  /// 된다.
  static Future<ISentrySpan> _startIsolated(
    Hub hub,
    SentryTransactionContext context,
    DateTime startTimestamp,
  ) async {
    final previous = _startLock;
    final released = Completer<void>();
    _startLock = released.future;
    try {
      await previous;
      await hub.configureScope((scope) => scope.clear());
      return hub.startTransactionWithContext(
        context,
        startTimestamp: startTimestamp,
        bindToScope: false,
      );
    } finally {
      released.complete();
    }
  }

  static Future<void> _startLock = Future<void>.value();

  static Hub? _hubForSend() {
    final global = _global;
    if (global == null || !Sentry.isEnabled) return null;
    if (!global.isTracingEnabled()) return null;
    final dsn = global.dsn;
    if (dsn == null || dsn.isEmpty) return null;
    var options = _metricOptions;
    var hub = _metricHub;
    if (options == null || hub == null) {
      options = SentryOptions(dsn: dsn)
        // 일반 업로드 경로(모바일은 네이티브 SDK). 국가는 이 요청으로 추정된다.
        ..transport = global.transport
        ..sendClientReports = false
        ..sendDefaultPii = false
        ..debug = false
        ..beforeSendTransaction = sanitize;
      for (final processor in debugMetricEventProcessors) {
        options.addEventProcessor(processor);
      }
      // Hub 는 한 번만 만든다. SentryClient 생성이 자기 옵션의 transport 를
      // 감싸므로, 지표마다 만들면 감싸기가 쌓인다(전역 옵션은 건드리지 않는다).
      hub = Hub(options);
      _metricOptions = options;
      _metricHub = hub;
    }
    // 승인된 앱 식별 값은 보낼 때마다 전역 설정에서 다시 읽는다.
    options
      ..release = global.release
      ..dist = global.dist
      ..environment = global.environment
      ..sdk = global.sdk
      ..tracesSampleRate = global.tracesSampleRate
      ..tracesSampler = null;
    return hub;
  }

  /// 격리 경로의 마지막 `beforeSendTransaction`: 허용 목록으로 다시 만든다.
  ///
  /// 지표 표지가 없으면 그대로 돌려준다. 하위 span 이 있거나 trace 가 다른
  /// span 의 자식이면 보내지 않는다(실패 시 닫힘).
  @visibleForTesting
  static SentryTransaction? sanitize(SentryTransaction transaction, Hint hint) {
    final marker = hint.get(_hintKey);
    if (marker is! _MetricMarker) return transaction;
    hint
      ..attachments.clear()
      ..screenshot = null
      ..viewHierarchy = null
      ..response = null;
    final trace = transaction.contexts.trace;
    if (trace == null ||
        trace.parentSpanId != null ||
        transaction.spans.isNotEmpty ||
        transaction.transactionInfo?.source !=
            SentryTransactionNameSource.custom.name) {
      return null;
    }
    final options = _metricOptions;
    transaction
      ..transaction = adFirstFrameTransactionName
      ..tags = marker.tags
      // ignore: deprecated_member_use
      ..extra = null
      ..user = null
      ..breadcrumbs = null
      ..request = null
      ..serverName = null
      ..logger = null
      ..modules = null
      ..message = null
      ..exceptions = null
      ..threads = null
      ..level = null
      ..culprit = null
      ..fingerprint = null
      ..debugMeta = null;
    if (options != null) {
      // 승인된 앱 식별 값만, 옵션에서 다시 채운다(프로세서가 바꿨어도).
      transaction
        ..release = options.release
        ..dist = options.dist
        ..environment = options.environment
        ..sdk = options.sdk;
    }
    if (!const {'other', 'dart'}.contains(transaction.platform)) {
      transaction.platform = 'other';
    }
    transaction.measurements.clear();
    transaction.contexts.clear();
    transaction.contexts.operatingSystem = SentryOperatingSystem(
      name: marker.osName,
    );
    transaction.contexts.trace = SentryTraceContext(
      traceId: trace.traceId,
      spanId: trace.spanId,
      operation: marker.op,
      status: marker.status,
      sampled: true,
      origin: 'manual',
    );
    return transaction;
  }

  /// 격리 옵션에 추가할 이벤트 프로세서(테스트 전용: 보강 흉내).
  @visibleForTesting
  static List<EventProcessor> debugMetricEventProcessors = [];

  /// 트랜잭션을 끝내기 전에 부른다(테스트 전용: 태그·데이터·하위 span 주입).
  @visibleForTesting
  static void Function(ISentrySpan transaction)? debugDecorate;

  /// 지표 표지가 든 hint(테스트 전용: 전역 가드 확인).
  @visibleForTesting
  static Hint debugMarkerHint(AdFirstFrameOutcome outcome) =>
      Hint.withMap({_hintKey: _MetricMarker(outcome, 'Android')});

  @visibleForTesting
  static void debugReset() {
    _global = null;
    _metricOptions = null;
    _metricHub = null;
    _startLock = Future<void>.value();
    debugMetricEventProcessors = [];
    debugDecorate = null;
  }
}

@immutable
class _MetricMarker {
  const _MetricMarker(this.outcome, this.osName);

  final AdFirstFrameOutcome outcome;
  final String osName;

  String get op => outcome.spanOp;
  SpanStatus get status => outcome.spanStatus;

  Map<String, String> get tags => {
    AdFirstFrameSentry._tagOutcome: outcome.wireName,
    AdFirstFrameSentry._tagPath: 'texture',
    AdFirstFrameSentry._tagMeasure: adFirstFrameMeasure,
  };
}
