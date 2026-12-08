import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/presentation/widgets/vote/store/free_charge_station/platforms/ad_first_frame_attempt.dart';
import 'package:picnic_lib/presentation/widgets/vote/store/free_charge_station/platforms/ad_first_frame_sentry.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// 자체숏폼 첫 프레임 지표의 Sentry 개인정보 경계.
///
/// 실제 SDK 파이프라인(Hub → SentryClient → 봉투 → transport)을 돌리고, 최종
/// **직렬화된 봉투 바이트**를 검사한다. 네트워크로는 보내지 않는다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const sentinels = [
    'SENTINEL_USER_ID',
    'sentinel@leak.test',
    '203.0.113.77',
    'SENTINEL_ROUTE',
    'SENTINEL_URL',
    'SENTINEL_TOKEN',
    'SENTINEL_ATTACHMENT',
    'SENTINEL_BREADCRUMB',
    'SENTINEL_CONTEXT',
    'SENTINEL_EXTRA',
    'SENTINEL_PROCESSOR',
    'SENTINEL_SPAN',
    'SENTINEL_DATA',
    '{{auto}}',
  ];

  late _RecordingTransport transport;
  late SentryOptions options;

  setUp(() async {
    AdFirstFrameSentry.debugReset();
    transport = _RecordingTransport();
    await Sentry.init((o) {
      options = o;
      o.dsn = 'https://public@o0.ingest.sentry.io/0';
      o.transport = transport;
      o.tracesSampleRate = 1.0;
      o.sendDefaultPii = true; // 최악의 전역 설정
      o.sendClientReports = false;
      o.release = 'fan.picnic.app@1.3.10+131002';
      o.dist = '131002';
      o.environment = 'prod';
      o.debug = false;
      // 네이티브 보강처럼 전역 이벤트에 식별자를 붙이는 프로세서.
      o.addEventProcessor(_SentinelProcessor());
      // 앱이 원래 갖고 있을 수 있는 전역 콜백. 가드는 그 뒤에 붙는다.
      o.beforeSendTransaction = (transaction, hint) {
        transaction.tags = {...?transaction.tags, 'previous_hook': 'ran'};
        return transaction;
      };
      AdFirstFrameSentry.install(o);
    });
  });

  tearDown(() async {
    await Sentry.close();
    AdFirstFrameSentry.debugReset();
  });

  Future<void> contaminateGlobalScope() async => await Sentry.configureScope((
    scope,
  ) async {
    await scope.setUser(
      SentryUser(
        id: 'SENTINEL_USER_ID',
        email: 'sentinel@leak.test',
        ipAddress: '203.0.113.77',
      ),
    );
    await scope.addBreadcrumb(
      Breadcrumb(
        message: 'SENTINEL_BREADCRUMB GET https://api.leak.test/SENTINEL_URL',
        category: 'http',
        data: {'url': 'https://api.leak.test/SENTINEL_URL?t=SENTINEL_TOKEN'},
      ),
    );
    await scope.setTag('route', '/SENTINEL_ROUTE');
    await scope.setTag('token', 'SENTINEL_TOKEN');
    await scope.setContexts('screen', {'route': 'SENTINEL_CONTEXT'});
    // ignore: deprecated_member_use
    await scope.setExtra('auth', 'Bearer SENTINEL_EXTRA');
    scope.addAttachment(
      SentryAttachment.fromIntList(
        utf8.encode('SENTINEL_ATTACHMENT'),
        'SENTINEL_ATTACHMENT.txt',
        addToTransactions: true,
      ),
    );
    scope.transaction = '/SENTINEL_ROUTE';
  });

  Future<_GlobalSnapshot> snapshot() async {
    late _GlobalSnapshot s;
    await Sentry.configureScope((scope) {
      // 전역 trace 가 그대로인지 보려고 테스트에서만 내부 값을 읽는다.
      // ignore: invalid_use_of_internal_member
      final propagation = scope.propagationContext;
      s = _GlobalSnapshot(
        traceId: propagation.traceId.toString(),
        sampleRand: propagation.sampleRand,
        sampled: propagation.sampled,
        userId: scope.user?.id,
        tags: Map.of(scope.tags),
        breadcrumbs: scope.breadcrumbs.length,
        attachments: scope.attachments.length,
        contexts: scope.contexts.keys.toSet(),
        transaction: scope.transaction,
        span: scope.span,
      );
    });
    return s;
  }

  Future<_Decoded> decode(SentryEnvelope envelope) async {
    final bytes = <int>[];
    await for (final chunk in envelope.envelopeStream(options)) {
      bytes.addAll(chunk);
    }
    final raw = utf8.decode(bytes);
    final lines = raw.split('\n');
    final header = jsonDecode(lines.first) as Map<String, dynamic>;
    final items = <({Map<String, dynamic> header, String payload})>[];
    for (var i = 1; i + 1 < lines.length; i += 2) {
      items.add((
        header: jsonDecode(lines[i]) as Map<String, dynamic>,
        payload: lines[i + 1],
      ));
    }
    return _Decoded(raw: raw, header: header, items: items);
  }

  Future<List<_Decoded>> metricEnvelopes() async {
    final out = <_Decoded>[];
    for (final e in transport.envelopes) {
      final d = await decode(e);
      final tx = d.transactionPayload;
      if (tx != null && tx['transaction'] == adFirstFrameTransactionName) {
        out.add(d);
      }
    }
    return out;
  }

  final end = DateTime.utc(2026, 12, 8, 3);

  test('success and failure envelopes carry only the allowlist', () async {
    await contaminateGlobalScope();
    final route = Sentry.startTransaction(
      'route /SENTINEL_ROUTE',
      'navigation',
      bindToScope: true,
    );
    final before = await snapshot();

    await AdFirstFrameSentry.send(
      const AdFirstFrameResult(
        outcome: AdFirstFrameOutcome.renderedEstimate,
        elapsed: Duration(milliseconds: 1234),
      ),
      platform: TargetPlatform.android,
      wallClock: () => end,
    );
    await AdFirstFrameSentry.send(
      const AdFirstFrameResult(
        outcome: AdFirstFrameOutcome.obscured,
        elapsed: Duration(milliseconds: 456),
      ),
      platform: TargetPlatform.iOS,
      wallClock: () => end,
    );

    final metrics = await metricEnvelopes();
    expect(metrics, hasLength(2));

    final expected = [
      (outcome: 'rendered_estimate', status: 'ok', os: 'Android', ms: 1234),
      (outcome: 'obscured', status: 'aborted', os: 'iOS', ms: 456),
    ];
    final traceIds = <String>{};
    for (var i = 0; i < metrics.length; i++) {
      final m = metrics[i];
      final want = expected[i];
      for (final s in sentinels) {
        expect(m.raw, isNot(contains(s)), reason: 'leaked $s');
      }
      expect(m.raw, isNot(contains('previous_hook')), reason: '격리 경로');

      // 봉투 헤더: 사용자·리플레이 없음, 전역 trace 와 분리.
      expect(
        {
          'event_id',
          'sdk',
          'sent_at',
          'dsn',
          'trace',
        }.containsAll(m.header.keys),
        isTrue,
        reason: '${m.header.keys}',
      );
      final dsc = m.header['trace'] as Map<String, dynamic>;
      expect(
        {
          'trace_id',
          'public_key',
          'release',
          'environment',
          'transaction',
          'sample_rate',
          'sample_rand',
          'sampled',
        }.containsAll(dsc.keys),
        isTrue,
        reason: '${dsc.keys}',
      );
      expect(dsc['trace_id'], isNot(before.traceId));
      expect(dsc['trace_id'], isNot(route.context.traceId.toString()));
      expect(dsc['release'], 'fan.picnic.app@1.3.10+131002');
      expect(dsc['transaction'], adFirstFrameTransactionName);

      // 항목: 트랜잭션 하나뿐(첨부·프로파일 없음).
      expect(m.items.map((it) => it.header['type']), ['transaction']);

      final tx = m.transactionPayload!;
      expect(
        {
          'event_id',
          'timestamp',
          'platform',
          'release',
          'dist',
          'environment',
          'transaction',
          'tags',
          'contexts',
          'sdk',
          'type',
          'start_timestamp',
          'transaction_info',
        }.containsAll(tx.keys),
        isTrue,
        reason: '${tx.keys}',
      );
      for (final banned in [
        'user',
        'request',
        'extra',
        'breadcrumbs',
        'spans',
        'measurements',
        'server_name',
        'modules',
        'fingerprint',
      ]) {
        expect(tx.containsKey(banned), isFalse, reason: banned);
      }
      expect(tx['tags'], {
        'ad_first_frame.outcome': want.outcome,
        'ad_first_frame.path': 'texture',
        'ad_first_frame.measure': 'raster_finish_estimate',
      });
      expect(tx['release'], 'fan.picnic.app@1.3.10+131002');
      expect(tx['dist'], '131002');
      expect(tx['environment'], 'prod');
      final contexts = tx['contexts'] as Map<String, dynamic>;
      expect(contexts.keys.toSet(), {'trace', 'os'});
      expect(contexts['os'], {'name': want.os});
      final trace = contexts['trace'] as Map<String, dynamic>;
      expect(
        {
          'trace_id',
          'span_id',
          'op',
          'status',
          'origin',
        }.containsAll(trace.keys),
        isTrue,
        reason: '${trace.keys}',
      );
      expect(trace['op'], 'ui.ad.shortform.first_frame.${want.outcome}');
      expect(trace['status'], want.status);
      expect(trace['trace_id'], dsc['trace_id'], reason: '헤더와 본문 일치');
      traceIds.add(trace['trace_id'] as String);

      final start = DateTime.parse(tx['start_timestamp'] as String);
      final stop = DateTime.parse(tx['timestamp'] as String);
      expect(stop.difference(start), Duration(milliseconds: want.ms));
    }
    expect(traceIds, hasLength(2), reason: '지표끼리도 trace 로 이어지지 않는다');

    // 전역 Scope 는 그대로다.
    final after = await snapshot();
    expect(after, before);

    // 다른 트랜잭션은 바뀌지 않는다: 전역 사용자·태그·이전 콜백이 그대로.
    await route.finish();
    final others = <_Decoded>[];
    for (final e in transport.envelopes) {
      final d = await decode(e);
      if (d.transactionPayload?['transaction'] == 'route /SENTINEL_ROUTE') {
        others.add(d);
      }
    }
    expect(others, hasLength(1));
    final other = others.single.transactionPayload!;
    expect((other['user'] as Map)['id'], 'SENTINEL_USER_ID');
    expect((other['tags'] as Map)['route'], '/SENTINEL_ROUTE');
    expect((other['tags'] as Map)['previous_hook'], 'ran');
  });

  test(
    'simultaneous sends get distinct traces and keep the allowlist',
    () async {
      await contaminateGlobalScope();
      final before = await snapshot();
      const outcomes = [
        AdFirstFrameOutcome.renderedEstimate,
        AdFirstFrameOutcome.cancelled,
        AdFirstFrameOutcome.obscured,
        AdFirstFrameOutcome.preflightFailed,
      ];
      // sentry 9.19.0 은 봉투 헤더에 sample_rand 를 쓰지 않는다(baggage 에만
      // 쓴다). 그래서 실제 샘플링 결정에 쓰인 난수는 트랜잭션에서 읽는다.
      final sampleRands = <double?>[];
      AdFirstFrameSentry.debugDecorate = (tx) {
        // ignore: invalid_use_of_internal_member
        sampleRands.add(tx.samplingDecision?.sampleRand);
      };
      // 기다리지 않고 한꺼번에 시작한다(첫 await 전에 모두 진입).
      await Future.wait([
        for (var i = 0; i < outcomes.length; i++)
          AdFirstFrameSentry.send(
            AdFirstFrameResult(
              outcome: outcomes[i],
              elapsed: Duration(milliseconds: 100 + i),
            ),
            platform: i.isEven ? TargetPlatform.android : TargetPlatform.iOS,
            wallClock: () => end,
          ),
      ]);

      final metrics = await metricEnvelopes();
      expect(metrics, hasLength(outcomes.length));
      final headerTraces = <String>{};
      final bodyTraces = <String>{};
      final seenOutcomes = <String>{};
      for (final m in metrics) {
        for (final s in sentinels) {
          expect(m.raw, isNot(contains(s)), reason: 'leaked $s');
        }
        final dsc = m.header['trace'] as Map<String, dynamic>;
        headerTraces.add(dsc['trace_id'] as String);
        expect(dsc['trace_id'], isNot(before.traceId));
        final tx = m.transactionPayload!;
        final trace = (tx['contexts'] as Map)['trace'] as Map;
        expect(trace['trace_id'], dsc['trace_id'], reason: '헤더와 본문 일치');
        bodyTraces.add(trace['trace_id'] as String);
        expect((tx['contexts'] as Map).keys.toSet(), {'trace', 'os'});
        expect(tx.containsKey('user'), isFalse);
        final tags = tx['tags'] as Map;
        expect(tags.keys.toSet(), {
          'ad_first_frame.outcome',
          'ad_first_frame.path',
          'ad_first_frame.measure',
        });
        final outcome = tags['ad_first_frame.outcome'] as String;
        seenOutcomes.add(outcome);
        expect(trace['op'], 'ui.ad.shortform.first_frame.$outcome');
      }
      expect(headerTraces, hasLength(outcomes.length), reason: '헤더 trace 중복');
      expect(bodyTraces, hasLength(outcomes.length));
      expect(sampleRands, hasLength(outcomes.length));
      expect(sampleRands, everyElement(isNotNull));
      expect(sampleRands.toSet(), hasLength(outcomes.length), reason: '난수 공유');
      expect(seenOutcomes, outcomes.map((o) => o.wireName).toSet());
      expect(await snapshot(), before, reason: '전역 Scope 는 그대로');
    },
  );

  test('enrichment inside the metric pipeline is rebuilt away', () async {
    AdFirstFrameSentry.debugMetricEventProcessors = [_SentinelProcessor()];
    AdFirstFrameSentry.debugDecorate = (tx) {
      tx.setTag('token', 'SENTINEL_TOKEN');
      tx.setData('url', 'https://leak.test/SENTINEL_DATA');
    };
    await AdFirstFrameSentry.send(
      const AdFirstFrameResult(
        outcome: AdFirstFrameOutcome.renderedEstimate,
        elapsed: Duration(milliseconds: 800),
      ),
      platform: TargetPlatform.android,
      wallClock: () => end,
    );
    final metrics = await metricEnvelopes();
    expect(metrics, hasLength(1));
    for (final s in sentinels) {
      expect(metrics.single.raw, isNot(contains(s)), reason: 'leaked $s');
    }
    final tx = metrics.single.transactionPayload!;
    expect((tx['contexts'] as Map).keys.toSet(), {'trace', 'os'});
    expect((tx['contexts'] as Map)['trace'], isNot(contains('data')));
    expect(tx.containsKey('user'), isFalse);
  });

  test('a nested span fails closed (no metric envelope)', () async {
    AdFirstFrameSentry.debugDecorate = (tx) {
      final child = tx.startChild(
        'http.client',
        description: 'GET https://leak.test/SENTINEL_SPAN',
        startTimestamp: end.subtract(const Duration(milliseconds: 100)),
      );
      unawaited(child.finish(endTimestamp: end));
    };
    await AdFirstFrameSentry.send(
      const AdFirstFrameResult(
        outcome: AdFirstFrameOutcome.cancelled,
        elapsed: Duration(milliseconds: 300),
      ),
      platform: TargetPlatform.android,
      wallClock: () => end,
    );
    expect(await metricEnvelopes(), isEmpty);
    for (final e in transport.envelopes) {
      expect((await decode(e)).raw, isNot(contains('SENTINEL_SPAN')));
    }
  });

  test('a metric marker on the global pipeline is dropped', () async {
    await contaminateGlobalScope();
    final tx = Sentry.startTransaction(
      adFirstFrameTransactionName,
      AdFirstFrameOutcome.renderedEstimate.spanOp,
    );
    await tx.finish(
      hint: AdFirstFrameSentry.debugMarkerHint(
        AdFirstFrameOutcome.renderedEstimate,
      ),
    );
    expect(await metricEnvelopes(), isEmpty);
  });

  test('sampling, platform and SDK state gate the send', () async {
    await AdFirstFrameSentry.send(
      const AdFirstFrameResult(
        outcome: AdFirstFrameOutcome.renderedEstimate,
        elapsed: Duration(milliseconds: 10),
      ),
      platform: TargetPlatform.macOS,
      wallClock: () => end,
    );
    expect(await metricEnvelopes(), isEmpty, reason: 'Android·iOS 만');

    options.tracesSampleRate = 0.0;
    await AdFirstFrameSentry.send(
      const AdFirstFrameResult(
        outcome: AdFirstFrameOutcome.renderedEstimate,
        elapsed: Duration(milliseconds: 10),
      ),
      platform: TargetPlatform.android,
      wallClock: () => end,
    );
    expect(await metricEnvelopes(), isEmpty, reason: '전역 샘플링을 따른다');

    await Sentry.close();
    await expectLater(
      AdFirstFrameSentry.send(
        const AdFirstFrameResult(
          outcome: AdFirstFrameOutcome.renderedEstimate,
          elapsed: Duration(milliseconds: 10),
        ),
        platform: TargetPlatform.android,
      ),
      completes,
    );
  });
}

class _RecordingTransport implements Transport {
  final envelopes = <SentryEnvelope>[];

  @override
  Future<SentryId?> send(SentryEnvelope envelope) async {
    envelopes.add(envelope);
    return envelope.header.eventId ?? SentryId.newId();
  }
}

/// 네이티브 보강·통합이 붙일 수 있는 식별자를 흉내 낸다.
class _SentinelProcessor implements EventProcessor {
  @override
  SentryEvent? apply(SentryEvent event, Hint hint) {
    event
      ..user = SentryUser(
        id: 'SENTINEL_USER_ID',
        email: 'sentinel@leak.test',
        ipAddress: '203.0.113.77',
      )
      ..tags = {...?event.tags, 'route': '/SENTINEL_ROUTE'}
      ..request = SentryRequest(url: 'https://leak.test/SENTINEL_URL')
      ..breadcrumbs = [Breadcrumb(message: 'SENTINEL_BREADCRUMB')]
      ..serverName = 'SENTINEL_PROCESSOR';
    event.contexts['native'] = {'k': 'SENTINEL_PROCESSOR'};
    event.contexts.device = SentryDevice(name: 'SENTINEL_PROCESSOR');
    return event;
  }
}

class _Decoded {
  _Decoded({required this.raw, required this.header, required this.items});

  final String raw;
  final Map<String, dynamic> header;
  final List<({Map<String, dynamic> header, String payload})> items;

  Map<String, dynamic>? get transactionPayload {
    for (final it in items) {
      if (it.header['type'] == 'transaction') {
        return jsonDecode(it.payload) as Map<String, dynamic>;
      }
    }
    return null;
  }
}

@immutable
class _GlobalSnapshot {
  const _GlobalSnapshot({
    required this.traceId,
    required this.sampleRand,
    required this.sampled,
    required this.userId,
    required this.tags,
    required this.breadcrumbs,
    required this.attachments,
    required this.contexts,
    required this.transaction,
    required this.span,
  });

  final String traceId;
  final double? sampleRand;
  final bool? sampled;
  final String? userId;
  final Map<String, String> tags;
  final int breadcrumbs;
  final int attachments;
  final Set<String> contexts;
  final String? transaction;
  final ISentrySpan? span;

  @override
  bool operator ==(Object other) =>
      other is _GlobalSnapshot &&
      other.traceId == traceId &&
      other.sampleRand == sampleRand &&
      other.sampled == sampled &&
      other.userId == userId &&
      mapEquals(other.tags, tags) &&
      other.breadcrumbs == breadcrumbs &&
      other.attachments == attachments &&
      setEquals(other.contexts, contexts) &&
      other.transaction == transaction &&
      identical(other.span, span);

  @override
  int get hashCode => Object.hash(traceId, userId, breadcrumbs, attachments);

  @override
  String toString() =>
      '_GlobalSnapshot($traceId, $sampleRand, $sampled, $userId, $tags, '
      '$breadcrumbs, $attachments, $contexts, $transaction, $span)';
}
