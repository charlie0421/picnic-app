import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/core/services/notification_inbox_service.dart';
import 'package:picnic_lib/core/services/required_agreement_signal.dart';
import 'package:picnic_lib/data/storage/broadcast_notification_read_store.dart';
import 'package:picnic_lib/data/storage/local_storage.dart';
import 'package:picnic_lib/presentation/pages/my_page/qna/qna_thread_detail_page.dart';
import 'package:picnic_lib/presentation/pages/notifications/notifications_page.dart';
import 'package:picnic_lib/presentation/providers/required_agreement_gate_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/mock_supabase.dart';
import '../../../helpers/test_app.dart';
import '../../../helpers/test_environment.dart';

class _MemoryStorage implements LocalStorage {
  final Map<String, String> values = {};

  @override
  Future<String?> loadData(String key, String? defaultValue) async =>
      values[key] ?? defaultValue;

  @override
  Future<void> saveData(String key, String value) async => values[key] = value;

  @override
  Future<void> removeData(String key) async => values.remove(key);

  @override
  Future<void> clearStorage() async => values.clear();
}

NotificationInboxService _service() => NotificationInboxService(
  readStore: BroadcastNotificationReadStore(storage: _MemoryStorage()),
);

/// PICNIC-3353: 문의 알림을 누르면 문의를 차례로 읽는다(스레드 행, 메시지, 분류).
/// 앞 읽기를 기다리는 사이 회원 확인이 닫히거나 알림 화면이 사라지면 뒤 읽기를 보내지
/// 않는다. 같은 로그인이 살아 있어도 그렇다.
void main() {
  const a = '00000000-0000-4000-8000-00000000000a';

  setUpAll(initTestColors);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await setupMockSupabaseWithAuth({
      'user_notifications': [
        {
          'id': 1,
          'user_id': a,
          'title': {'ko': '문의 답변', 'en': 'Answer'},
          'body': {'ko': '답변이 등록되었습니다', 'en': 'Answered'},
          'type': 'answer_created',
          'is_read': true,
          'created_at': DateTime.now().toIso8601String(),
          'read_at': DateTime.now().toIso8601String(),
          'action_url': null,
          'data': {'question_id': '42'},
        },
      ],
      'broadcast_notifications': <Map<String, dynamic>>[],
      'qna_threads': [
        {
          'id': 42,
          'user_id': a,
          'title': 'question of A',
          'created_at': '2026-12-01T00:00:00.000Z',
          'updated_at': '2026-12-01T00:00:00.000Z',
          'status': 'RECEIVED',
        },
      ],
      'qna_messages': <Map<String, dynamic>>[],
    }, userId: a);
  });

  tearDown(() {
    RequiredAgreementPolicy.enforced = false;
    tearDownMockSupabase();
  });

  Future<void> pumpFrames(WidgetTester tester, [int count = 20]) async {
    for (var i = 0; i < count; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  List<String> qnaReads() => [
    for (final r in capturedMockRequestUsers)
      if (r.table.startsWith('qna_')) r.table,
  ];

  /// 알림 화면을 띄우고 문의 알림을 누른다. 스레드 행의 응답은 [held] 가 끝날 때
  /// 온다.
  Future<void> tapTheAnswer(WidgetTester tester, Completer<int?> held) async {
    await pumpFrames(tester);
    tableGates['qna_threads'] = (_) => held.future;
    capturedMockRequestUsers.clear();
    await tester.tap(find.byType(ListTile).first);
    await tester.pump();
    await tester.pump();
    expect(qnaReads(), [
      'qna_threads',
    ], reason: 'precondition: the thread row is outstanding');
  }

  testWidgets(
    'the member check closes while the thread row is outstanding and the page is still shown: the message read is not sent and nothing opens',
    (tester) async {
      RequiredAgreementPolicy.enforced = true;
      mockRequiredAgreements[a] = {
        'terms': '2026-12-01T00:00:00Z',
        'privacy': '2026-12-01T00:00:00Z',
      };
      await tester.pumpWidget(
        buildTestAppPage(NotificationsPage(service: _service())),
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(NotificationsPage)),
      );
      MemberGateState gate() => container.read(requiredAgreementGateProvider);
      gate();
      for (var i = 0; i < 20 && gate() is! MemberGateMember; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(gate(), isA<MemberGateMember>(), reason: 'precondition');
      final held = Completer<int?>();
      await tapTheAnswer(tester, held);

      // 기다리는 동안 서버가 이 계정의 보호된 요청을 동의 없음으로 거절했다. 다시 물은
      // 상태도 동의 없음이다. 이 테스트의 화면 트리에는 동의 화면이 없어서 알림 화면이
      // 그대로 남는다(앱에서는 다음 프레임에 사라진다).
      mockRequiredAgreements.remove(a);
      RequiredAgreementSignals.report(
        RequiredAgreementRejection(
          userId: a,
          sessionId: null,
          epoch: RequiredAgreementSignals.epoch,
        ),
      );
      await tester.pump();
      expect(
        gate(),
        isNot(isA<MemberGateMember>()),
        reason: 'precondition: the member check is closed',
      );
      expect(find.byType(NotificationsPage), findsOneWidget);
      held.complete(null);
      await pumpFrames(tester);

      expect(qnaReads(), ['qna_threads'], reason: 'no later read is sent');
      expect(find.byType(QnaThreadDetailPage), findsNothing);
    },
  );

  // 회원 확인이 열려 있으면 정책이 켜져 있어도 뒤 읽기가 나간다.
  testWidgets(
    'a confirmed member with the member check enforced: the thread is read and opens',
    (tester) async {
      RequiredAgreementPolicy.enforced = true;
      mockRequiredAgreements[a] = {
        'terms': '2026-12-01T00:00:00Z',
        'privacy': '2026-12-01T00:00:00Z',
      };
      await tester.pumpWidget(
        buildTestAppPage(NotificationsPage(service: _service())),
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(NotificationsPage)),
      );
      MemberGateState gate() => container.read(requiredAgreementGateProvider);
      gate();
      for (var i = 0; i < 20 && gate() is! MemberGateMember; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(gate(), isA<MemberGateMember>(), reason: 'precondition');
      final held = Completer<int?>();
      await tapTheAnswer(tester, held);

      held.complete(null);
      await pumpFrames(tester);

      expect(qnaReads().take(2), ['qna_threads', 'qna_messages']);
      expect(find.byType(QnaThreadDetailPage), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await pumpFrames(tester, 5);
    },
  );

  testWidgets(
    'the page goes away while the thread row is outstanding: the message read is not sent',
    (tester) async {
      await tester.pumpWidget(
        buildTestAppPage(NotificationsPage(service: _service())),
      );
      final held = Completer<int?>();
      await tapTheAnswer(tester, held);

      await tester.pumpWidget(const SizedBox.shrink());
      held.complete(null);
      await pumpFrames(tester);

      expect(qnaReads(), ['qna_threads'], reason: 'no later read is sent');
    },
  );

  testWidgets(
    'the same account, still a member: the thread is read and opens',
    (tester) async {
      await tester.pumpWidget(
        buildTestAppPage(NotificationsPage(service: _service())),
      );
      final held = Completer<int?>();
      await tapTheAnswer(tester, held);

      held.complete(null);
      await pumpFrames(tester);

      expect(qnaReads().take(2), ['qna_threads', 'qna_messages']);
      expect(find.byType(QnaThreadDetailPage), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await pumpFrames(tester, 5);
    },
  );
}
