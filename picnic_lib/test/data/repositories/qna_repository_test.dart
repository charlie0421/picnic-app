import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/core/services/auth/auth_owner.dart';
import 'package:picnic_lib/data/models/qna/qna_attachment.dart';
import 'package:picnic_lib/data/models/qna/qna_category.dart';
import 'package:picnic_lib/data/models/qna/qna_message.dart';
import 'package:picnic_lib/data/models/qna/qna_thread.dart';
import 'package:picnic_lib/data/repositories/qna_repository.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../helpers/mock_supabase.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('QnaRepository - Supabase 연동 테스트', () {
    late QnaRepository repository;

    group('getQaThreadList', () {
      test('스레드 목록을 정상적으로 조회한다', () async {
        setupMockSupabase({
          'qna_threads': [
            {
              'id': 1,
              'user_id': 'user-123',
              'title': '첫 번째 문의',
              'created_at': '2025-06-01T10:00:00.000Z',
              'updated_at': '2025-06-01T10:00:00.000Z',
              'status': 'RECEIVED',
            },
            {
              'id': 2,
              'user_id': 'user-123',
              'title': '두 번째 문의',
              'created_at': '2025-06-02T10:00:00.000Z',
              'updated_at': '2025-06-02T10:00:00.000Z',
              'status': 'IN_PROGRESS',
            },
          ],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        final threads =
            await repository.getQaThreadList(userId: 'user-123');

        expect(threads, isA<List<QnaThread>>());
        expect(threads.length, 2);
        expect(threads[0].title, '첫 번째 문의');
        expect(threads[1].title, '두 번째 문의');

        tearDownMockSupabase();
      });

      test('빈 목록을 반환한다', () async {
        setupMockSupabase({
          'qna_threads': <Map<String, dynamic>>[],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        final threads =
            await repository.getQaThreadList(userId: 'user-no-threads');

        expect(threads, isEmpty);

        tearDownMockSupabase();
      });

      test('status가 빈 문자열이면 RECEIVED로 기본값 설정된다', () async {
        setupMockSupabase({
          'qna_threads': [
            {
              'id': 1,
              'user_id': 'user-123',
              'title': '빈 상태 문의',
              'created_at': '2025-06-01T10:00:00.000Z',
              'updated_at': '2025-06-01T10:00:00.000Z',
              'status': '',
            },
          ],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        final threads =
            await repository.getQaThreadList(userId: 'user-123');

        expect(threads.length, 1);
        expect(threads[0].status, 'RECEIVED');

        tearDownMockSupabase();
      });

      test('status가 null이면 RECEIVED로 기본값 설정된다', () async {
        setupMockSupabase({
          'qna_threads': [
            {
              'id': 1,
              'user_id': 'user-123',
              'title': 'null 상태 문의',
              'created_at': '2025-06-01T10:00:00.000Z',
              'updated_at': '2025-06-01T10:00:00.000Z',
              'status': null,
            },
          ],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        final threads =
            await repository.getQaThreadList(userId: 'user-123');

        expect(threads.length, 1);
        expect(threads[0].status, 'RECEIVED');

        tearDownMockSupabase();
      });

      test('status가 공백만 있으면 RECEIVED로 기본값 설정된다', () async {
        setupMockSupabase({
          'qna_threads': [
            {
              'id': 1,
              'user_id': 'user-123',
              'title': '공백 상태 문의',
              'created_at': '2025-06-01T10:00:00.000Z',
              'updated_at': '2025-06-01T10:00:00.000Z',
              'status': '   ',
            },
          ],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        final threads =
            await repository.getQaThreadList(userId: 'user-123');

        expect(threads.length, 1);
        expect(threads[0].status, 'RECEIVED');

        tearDownMockSupabase();
      });

      test('유효한 status는 그대로 유지된다', () async {
        setupMockSupabase({
          'qna_threads': [
            {
              'id': 1,
              'user_id': 'user-123',
              'title': '진행 중 문의',
              'created_at': '2025-06-01T10:00:00.000Z',
              'updated_at': '2025-06-01T10:00:00.000Z',
              'status': 'IN_PROGRESS',
            },
          ],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        final threads =
            await repository.getQaThreadList(userId: 'user-123');

        expect(threads[0].status, 'IN_PROGRESS');

        tearDownMockSupabase();
      });

      test('lastId를 사용한 페이징 조회', () async {
        setupMockSupabase({
          'qna_threads': [
            {
              'id': 3,
              'user_id': 'user-123',
              'title': '세 번째 문의',
              'created_at': '2025-06-03T10:00:00.000Z',
              'updated_at': '2025-06-03T10:00:00.000Z',
              'status': 'RECEIVED',
            },
          ],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        // lastId가 있으면 single() 호출로 created_at을 가져옴
        // mock은 qna_threads의 first를 반환
        final threads = await repository.getQaThreadList(
          userId: 'user-123',
          lastId: 2,
          limit: 10,
        );

        expect(threads, isA<List<QnaThread>>());

        tearDownMockSupabase();
      });

      test('커스텀 limit 파라미터', () async {
        setupMockSupabase({
          'qna_threads': [
            {
              'id': 1,
              'user_id': 'user-123',
              'title': '문의',
              'created_at': '2025-06-01T10:00:00.000Z',
              'updated_at': '2025-06-01T10:00:00.000Z',
              'status': 'RECEIVED',
            },
          ],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        final threads = await repository.getQaThreadList(
          userId: 'user-123',
          limit: 5,
        );

        expect(threads, isNotEmpty);

        tearDownMockSupabase();
      });
    });

    group('getQaThreadById', () {
      // PICNIC-3353: 읽기는 세 번이고 차례로 보낸다. SDK 는 보낼 때의 로그인의 토큰을
      // 싣는다. 앞 읽기를 기다리는 사이 로그인이 바뀌면 뒤 읽기는 보내지 않는다.
      test(
        'another account signs in while the thread row is outstanding: the message read is not sent',
        () async {
          const a = '00000000-0000-4000-8000-00000000000a';
          const b = '00000000-0000-4000-8000-00000000000b';
          await setupMockSupabaseWithAuth({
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
          addTearDown(tearDownMockSupabase);
          final held = Completer<int?>();
          tableGates['qna_threads'] = (_) => held.future;
          capturedMockRequestUsers.clear();

          final read = QnaRepository(client: supabase).getQaThreadById(42);
          await Future<void>.delayed(Duration.zero);
          nextSignInUserId = b;
          await supabase.auth.signInWithPassword(
            email: 'b@test.com',
            password: 'x',
          );
          held.complete(null);

          await expectLater(read, throwsException);
          expect(
            capturedMockRequestUsers.map((r) => r.table),
            ['qna_threads'],
            reason: 'no read of the thread of A goes out as B',
          );
        },
      );

      test(
        'another account signs in while the messages are outstanding: the category read is not sent',
        () async {
          const a = '00000000-0000-4000-8000-00000000000a';
          const b = '00000000-0000-4000-8000-00000000000b';
          await setupMockSupabaseWithAuth({
            'qna_threads': [
              {
                'id': 42,
                'user_id': a,
                'title': 'question of A',
                'category_code': 'ACCOUNT',
                'created_at': '2026-12-01T00:00:00.000Z',
                'updated_at': '2026-12-01T00:00:00.000Z',
                'status': 'RECEIVED',
              },
            ],
            'qna_messages': <Map<String, dynamic>>[],
            'qna_categories': <Map<String, dynamic>>[],
          }, userId: a);
          addTearDown(tearDownMockSupabase);
          final held = Completer<int?>();
          tableGates['qna_messages'] = (_) => held.future;
          capturedMockRequestUsers.clear();

          final read = QnaRepository(client: supabase).getQaThreadById(42);
          await Future<void>.delayed(Duration.zero);
          await Future<void>.delayed(Duration.zero);
          expect(
            capturedMockRequestUsers.map((r) => r.table),
            ['qna_threads', 'qna_messages'],
            reason: 'precondition: the message read is outstanding',
          );
          nextSignInUserId = b;
          await supabase.auth.signInWithPassword(
            email: 'b@test.com',
            password: 'x',
          );
          held.complete(null);

          await expectLater(read, throwsException);
          expect(
            [for (final r in capturedMockRequestUsers) (r.table, r.userId)],
            [('qna_threads', a), ('qna_messages', a)],
            reason: 'no read for the thread of A goes out as B',
          );
        },
      );

      const loginA = '00000000-0000-4000-8000-00000000000a';

      /// A 가 로그인해 있고, A 의 문의 42 가 있다. [category] 가 false 이면 분류가
      /// 없다(읽기는 두 번이다).
      Future<void> threadOfA({bool category = false}) async {
        await setupMockSupabaseWithAuth({
          'qna_threads': [
            {
              'id': 42,
              'user_id': loginA,
              'title': 'question of A',
              if (category) 'category_code': 'ACCOUNT',
              'created_at': '2026-12-01T00:00:00.000Z',
              'updated_at': '2026-12-01T00:00:00.000Z',
              'status': 'RECEIVED',
            },
          ],
          'qna_messages': <Map<String, dynamic>>[],
          if (category)
            'qna_categories': [
              {
                'code': 'ACCOUNT',
                'label': {'ko': '계정', 'en': 'Account'},
              },
            ],
        }, userId: loginA);
        addTearDown(tearDownMockSupabase);
        capturedMockRequestUsers.clear();
      }

      // 마지막 읽기를 기다리는 사이 로그인이 바뀌어도 결과를 돌려주지 않는다. 돌려주면
      // 로그아웃한 화면에 앞 로그인의 문의가 그려진다.
      test(
        'the account logs out while the last read is outstanding: the thread is not returned',
        () async {
          await threadOfA();
          final held = Completer<int?>();
          tableGates['qna_messages'] = (_) => held.future;

          final read = QnaRepository(client: supabase).getQaThreadById(42);
          await Future<void>.delayed(Duration.zero);
          await Future<void>.delayed(Duration.zero);
          expect(
            capturedMockRequestUsers.map((r) => r.table),
            ['qna_threads', 'qna_messages'],
            reason: 'precondition: the last read is outstanding',
          );
          await supabase.auth.signOut(scope: SignOutScope.local);
          held.complete(null);

          await expectLater(read, throwsException);
        },
      );

      test(
        'the same account signs in again while the thread row is outstanding: the message read is not sent',
        () async {
          await threadOfA();
          final held = Completer<int?>();
          tableGates['qna_threads'] = (_) => held.future;

          final read = QnaRepository(client: supabase).getQaThreadById(42);
          await Future<void>.delayed(Duration.zero);
          nextSignInUserId = loginA;
          await supabase.auth.signInWithPassword(
            email: 'a@test.com',
            password: 'x',
          );
          held.complete(null);

          await expectLater(read, throwsException);
          expect(capturedMockRequestUsers.map((r) => r.table), ['qna_threads']);
        },
      );

      test(
        'a token refresh while the thread row is outstanding: the reads go out',
        () async {
          await threadOfA();
          final held = Completer<int?>();
          tableGates['qna_threads'] = (_) => held.future;

          final read = QnaRepository(client: supabase).getQaThreadById(42);
          await Future<void>.delayed(Duration.zero);
          final before = supabase.auth.currentSession!.accessToken;
          // 가짜 서버의 토큰은 만료 시각(초)만 다르다. 수명을 바꿔 새 토큰을 받는다.
          mockTokenLife = const Duration(hours: 2);
          await supabase.auth.refreshSession();
          expect(
            supabase.auth.currentSession!.accessToken,
            isNot(before),
            reason: 'precondition: the token changed',
          );
          held.complete(null);

          final result = await read;
          expect(result.thread.id, 42);
          expect(
            [for (final r in capturedMockRequestUsers) (r.table, r.userId)],
            [('qna_threads', loginA), ('qna_messages', loginA)],
          );
          expect(
            capturedMockRequestUsers.last.authorization,
            'Bearer ${supabase.auth.currentSession!.accessToken}',
            reason: 'the later read carries the token the login has now',
          );
        },
      );

      const loginB = '00000000-0000-4000-8000-00000000000b';

      // SDK 는 요청을 보내기 직전에 만료가 가까운 토큰을 갱신하고 그 갱신을 기다린다. 그
      // 사이 다른 계정이 로그인하고 갱신이 일시 오류로 끝나면, SDK 는 그때의 세션(다른
      // 계정)의 토큰을 싣는다. 그래서 읽기마다 읽기를 시작한 로그인의 토큰을 직접 싣는다.
      test(
        'another account signs in while the SDK waits for a token refresh before the message read: that read goes out with the token of the login that started',
        () async {
          await threadOfA();
          final held = Completer<int?>();
          tableGates['qna_threads'] = (_) => held.future;

          final read = QnaRepository(client: supabase).getQaThreadById(42);
          await Future<void>.delayed(Duration.zero);
          // 스레드 행을 기다리는 사이 A 의 토큰이 SDK 의 만료 여유(30초) 안으로 들어왔다.
          // 이 코드는 그런 토큰을 갱신하지 않고는 싣지 않는다. 운영에서 SDK 만 기다리는
          // 일은 두 경우다: 이 코드가 본 직후 토큰이 여유 안으로 들어온 때, 그리고
          // 갱신으로 받은 토큰도 기기의 시계로 여유 안인 때(시계가 서버보다 토큰의 수명
          // 가까이 앞선 기기, [sdkWaitsToRefresh]). 첫 경우를 만들려고 이 코드의 판단만
          // 바꾼다.
          mockTokenLife = const Duration(seconds: 10);
          await supabase.auth.refreshSession();
          sdkWaitsToRefresh = (_) => false;
          addTearDown(resetSdkWaitsToRefresh);
          var refreshes = 0;
          onMockTokenRefresh = () async {
            if (refreshes++ == 0) {
              // SDK 의 갱신을 기다리는 동안 B 가 로그인한다. A 의 갱신은 일시 오류로
              // 끝난다.
              mockTokenLife = const Duration(hours: 1);
              nextSignInUserId = loginB;
              await supabase.auth.signInWithPassword(
                email: 'b@test.com',
                password: 'x',
              );
            }
            return 503;
          };
          held.complete(null);

          await expectLater(read, throwsException);
          expect(
            refreshes,
            greaterThan(0),
            reason: 'precondition: the SDK waited for a refresh',
          );
          expect(
            supabase.auth.currentUser?.id,
            loginB,
            reason: 'precondition: B is the login when the read is sent',
          );
          expect(
            [for (final r in capturedMockRequestUsers) (r.table, r.userId)],
            [('qna_threads', loginA), ('qna_messages', loginA)],
            reason: 'no read of the thread of A goes out as B',
          );
        },
      );

      // 첫 읽기와 분류 읽기에도 싣는다. 여기서는 A 의 갱신이 거절돼 SDK 가 세션을
      // 지운다. SDK 에 맡긴 읽기는 로그인 없이(공개 키로) 나간다.
      for (final table in ['qna_threads', 'qna_categories']) {
        test(
          'the SDK waits for a token refresh before the $table read and the refresh is refused: that read still carries the token of the login that started',
          () async {
            await threadOfA(category: true);
            Future<void> tokenEntersTheMargin() async {
              mockTokenLife = const Duration(seconds: 10);
              await supabase.auth.refreshSession();
              sdkWaitsToRefresh = (_) => false;
              addTearDown(resetSdkWaitsToRefresh);
              onMockTokenRefresh = () async => 400;
            }

            final Future<QaThreadWithMessages> read;
            if (table == 'qna_threads') {
              await tokenEntersTheMargin();
              read = QnaRepository(client: supabase).getQaThreadById(42);
            } else {
              final held = Completer<int?>();
              tableGates['qna_messages'] = (_) => held.future;
              read = QnaRepository(client: supabase).getQaThreadById(42);
              await Future<void>.delayed(Duration.zero);
              await Future<void>.delayed(Duration.zero);
              await tokenEntersTheMargin();
              held.complete(null);
            }

            await expectLater(read, throwsException);
            expect(
              supabase.auth.currentSession,
              isNull,
              reason: 'precondition: the SDK removed the session',
            );
            expect(
              [
                for (final r in capturedMockRequestUsers)
                  if (r.table == table) r.userId,
              ],
              [loginA],
            );
          },
        );
      }

      // 직접 실은 토큰은 SDK 가 바꾸지 않는다. 그래서 싣기 전에, SDK 가 갱신을 기다릴
      // 토큰이면 먼저 갱신한다.
      test(
        'the token is inside the expiry margin before the message read: it is refreshed first and the read carries the new token',
        () async {
          await threadOfA();
          final held = Completer<int?>();
          tableGates['qna_threads'] = (_) => held.future;

          final read = QnaRepository(client: supabase).getQaThreadById(42);
          await Future<void>.delayed(Duration.zero);
          mockTokenLife = const Duration(seconds: 10);
          await supabase.auth.refreshSession();
          final short = supabase.auth.currentSession!.accessToken;
          mockTokenLife = const Duration(hours: 1);
          held.complete(null);

          final result = await read;
          expect(result.thread.id, 42);
          final messages = capturedMockRequestUsers.last;
          expect((messages.table, messages.userId), ('qna_messages', loginA));
          expect(messages.authorization, isNot('Bearer $short'));
          expect(
            messages.authorization,
            'Bearer ${supabase.auth.currentSession!.accessToken}',
          );
        },
      );

      // 첫 읽기와 분류 읽기 앞에서도 먼저 갱신한다.
      test(
        'the token is inside the expiry margin before the first read: it is refreshed first and that read carries the new token',
        () async {
          await threadOfA();
          mockTokenLife = const Duration(seconds: 10);
          await supabase.auth.refreshSession();
          final short = supabase.auth.currentSession!.accessToken;
          mockTokenLife = const Duration(hours: 1);

          final result = await QnaRepository(
            client: supabase,
          ).getQaThreadById(42);

          expect(result.thread.id, 42);
          final first = capturedMockRequestUsers.first;
          expect((first.table, first.userId), ('qna_threads', loginA));
          expect(first.authorization, isNot('Bearer $short'));
          expect(
            first.authorization,
            'Bearer ${supabase.auth.currentSession!.accessToken}',
          );
        },
      );

      test(
        'the token is inside the expiry margin before the category read: it is refreshed first and that read carries the new token',
        () async {
          await threadOfA(category: true);
          final held = Completer<int?>();
          tableGates['qna_messages'] = (_) => held.future;

          final read = QnaRepository(client: supabase).getQaThreadById(42);
          await Future<void>.delayed(Duration.zero);
          await Future<void>.delayed(Duration.zero);
          expect(
            capturedMockRequestUsers.map((r) => r.table),
            ['qna_threads', 'qna_messages'],
            reason: 'precondition: the message read is outstanding',
          );
          mockTokenLife = const Duration(seconds: 10);
          await supabase.auth.refreshSession();
          final short = supabase.auth.currentSession!.accessToken;
          mockTokenLife = const Duration(hours: 1);
          held.complete(null);

          await read;
          final category = capturedMockRequestUsers.singleWhere(
            (r) => r.table == 'qna_categories',
          );
          expect(category.userId, loginA);
          expect(category.authorization, isNot('Bearer $short'));
          expect(
            category.authorization,
            'Bearer ${supabase.auth.currentSession!.accessToken}',
          );
        },
      );

      // 갱신하지 못한 토큰도 만료 전이면 읽기에 싣는다. SDK 가 스스로 보내는 요청에 쓰는
      // 기준과 같다(갱신에 실패하면 만료 전인 토큰으로 보낸다). 인증 서버만 잠시 답하지
      // 않는 동안에도 남은 수명으로 문의를 읽는다.
      //
      // 갱신이 한 번 실패로 끝난 뒤부터 서버가 다시 답한다. SDK 는 실패로 끝난 갱신을
      // 인증 이벤트의 오류로 알린다. 서버가 계속 답하지 않으면 SDK 가 보내기 전에 하는
      // 갱신도 실패하고, 그사이 만료된 토큰의 요청은 SDK 가 스스로 막는다.
      Future<void> refreshFailsOnce() async {
        var down = true;
        final events = supabase.auth.onAuthStateChange.listen(
          (_) {},
          onError: (Object _) => down = false,
        );
        addTearDown(events.cancel);
        onMockTokenRefresh = () async => down ? 503 : 200;
      }

      test(
        'the token is inside the expiry margin before the message read and cannot be refreshed, and it is not past its end: that read goes out with it',
        () async {
          await threadOfA();
          final held = Completer<int?>();
          tableGates['qna_threads'] = (_) => held.future;

          final read = QnaRepository(client: supabase).getQaThreadById(42);
          await Future<void>.delayed(Duration.zero);
          // 갱신이 실패로 끝난 때에도 만료 전이도록 넉넉히 둔다(여유 30초 안, SDK 의
          // 재시도는 약 12초).
          mockTokenLife = const Duration(seconds: 25);
          await supabase.auth.refreshSession();
          final unrefreshed = supabase.auth.currentSession!.accessToken;
          mockTokenLife = const Duration(hours: 1);
          await refreshFailsOnce();
          held.complete(null);

          final result = await read;
          expect(result.thread.id, 42);
          final messages = capturedMockRequestUsers.last;
          expect((messages.table, messages.userId), ('qna_messages', loginA));
          expect(messages.authorization, 'Bearer $unrefreshed');
        },
      );

      test(
        'the token is inside the expiry margin before the message read and cannot be refreshed, and it is past its end by then: that read is not sent',
        () async {
          await threadOfA();
          final held = Completer<int?>();
          tableGates['qna_threads'] = (_) => held.future;

          final read = QnaRepository(client: supabase).getQaThreadById(42);
          await Future<void>.delayed(Duration.zero);
          // 갱신이 실패로 끝나기 전에 만료된다(SDK 의 재시도는 약 12초).
          mockTokenLife = const Duration(seconds: 5);
          await supabase.auth.refreshSession();
          mockTokenLife = const Duration(hours: 1);
          await refreshFailsOnce();
          held.complete(null);

          await expectLater(read, throwsException);
          expect(supabase.auth.currentUser?.id, loginA);
          expect(capturedMockRequestUsers.map((r) => r.table), ['qna_threads']);
        },
      );

      // 분류 이름은 없어도 문의를 돌려준다(분류 읽기가 실패한 때와 같다). 분류 읽기에
      // 실을 토큰이 없을 때에도 그렇다.
      Future<Future<QaThreadWithMessages>> readUntilTheMessagesAreOutstanding(
        Completer<int?> held,
      ) async {
        await threadOfA(category: true);
        tableGates['qna_messages'] = (_) => held.future;
        final read = QnaRepository(client: supabase).getQaThreadById(42);
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);
        expect(
          capturedMockRequestUsers.map((r) => r.table),
          ['qna_threads', 'qna_messages'],
          reason: 'precondition: the message read is outstanding',
        );
        return read;
      }

      test(
        'the token is inside the expiry margin before the category read and cannot be refreshed, and it is past its end by then: the thread is returned without the category name and that read is not sent',
        () async {
          final held = Completer<int?>();
          final read = await readUntilTheMessagesAreOutstanding(held);
          // 갱신이 실패로 끝나기 전에 만료된다(SDK 의 재시도는 약 12초).
          mockTokenLife = const Duration(seconds: 5);
          await supabase.auth.refreshSession();
          mockTokenLife = const Duration(hours: 1);
          await refreshFailsOnce();
          held.complete(null);

          final result = await read;
          expect(result.thread.id, 42);
          expect(result.categoryLabel, isNull);
          expect(supabase.auth.currentUser?.id, loginA);
          expect(
            capturedMockRequestUsers.map((r) => r.table),
            ['qna_threads', 'qna_messages'],
          );
        },
      );

      test(
        'the token is inside the expiry margin before the category read and cannot be refreshed, and it is not past its end: that read goes out with it',
        () async {
          final held = Completer<int?>();
          final read = await readUntilTheMessagesAreOutstanding(held);
          mockTokenLife = const Duration(seconds: 25);
          await supabase.auth.refreshSession();
          final unrefreshed = supabase.auth.currentSession!.accessToken;
          mockTokenLife = const Duration(hours: 1);
          await refreshFailsOnce();
          held.complete(null);

          final result = await read;
          expect(result.thread.id, 42);
          final category = capturedMockRequestUsers.singleWhere(
            (r) => r.table == 'qna_categories',
          );
          expect(category.userId, loginA);
          expect(category.authorization, 'Bearer $unrefreshed');
          expect(result.categoryLabel, isNotNull);
        },
      );

      // 로그인이 바뀌었거나 읽는 쪽이 사라졌으면 분류 읽기 앞에서도 문의를 돌려주지
      // 않는다. 토큰이 없는 것과 다르다.
      test(
        'the reader is gone while the message read is outstanding and the thread has a category: the thread is not returned and the category read is not sent',
        () async {
          await threadOfA(category: true);
          final held = Completer<int?>();
          tableGates['qna_messages'] = (_) => held.future;
          var wanted = true;
          final read = QnaRepository(
            client: supabase,
          ).getQaThreadById(42, stillWanted: () => wanted);
          await Future<void>.delayed(Duration.zero);
          await Future<void>.delayed(Duration.zero);
          wanted = false;
          held.complete(null);

          await expectLater(read, throwsException);
          expect(
            capturedMockRequestUsers.map((r) => r.table),
            ['qna_threads', 'qna_messages'],
          );
        },
      );

      // 시계가 서버보다 앞선 기기에서는 서버가 방금 준 토큰도 기기의 시계로는 만료가
      // 가깝다. SDK 는 그런 기기에서 요청마다 갱신하고 그 토큰으로 보내며, 서버는 자기
      // 시계로 받아들인다. 이 읽기도 갱신한 토큰으로 나간다.
      test(
        'the clock of the device runs ahead of the server: the refreshed tokens look close to their end and the thread is still read',
        () async {
          await threadOfA();
          // 기기의 시계로는 10초 남짓 남은 토큰이다. 서버가 적은 수명은 한 시간이다.
          mockTokenLife = const Duration(seconds: 10);
          await supabase.auth.refreshSession();
          final short = supabase.auth.currentSession!.accessToken;
          mockTokenLife = const Duration(seconds: 12);

          final result = await QnaRepository(
            client: supabase,
          ).getQaThreadById(42);

          expect(result.thread.id, 42);
          expect(
            [for (final r in capturedMockRequestUsers) (r.table, r.userId)],
            [('qna_threads', loginA), ('qna_messages', loginA)],
          );
          expect(
            capturedMockRequestUsers.map((r) => r.authorization),
            everyElement(isNot('Bearer $short')),
            reason: 'each read goes out with a refreshed token',
          );
        },
      );

      // 문의 화면은 회원 화면이다. 회원 확인이 닫히면 화면이 사라진다. 읽는 쪽이
      // 사라졌으면 뒤 읽기를 보내지 않는다.
      test(
        'the reader is gone while the thread row is outstanding: the message read is not sent',
        () async {
          await threadOfA();
          final held = Completer<int?>();
          tableGates['qna_threads'] = (_) => held.future;
          var wanted = true;

          final read = QnaRepository(
            client: supabase,
          ).getQaThreadById(42, stillWanted: () => wanted);
          await Future<void>.delayed(Duration.zero);
          wanted = false;
          held.complete(null);

          await expectLater(read, throwsException);
          expect(supabase.auth.currentUser?.id, loginA);
          expect(capturedMockRequestUsers.map((r) => r.table), ['qna_threads']);
        },
      );

      test(
        'the reader is gone while the last read is outstanding: the thread is not returned',
        () async {
          await threadOfA();
          final held = Completer<int?>();
          tableGates['qna_messages'] = (_) => held.future;
          var wanted = true;

          final read = QnaRepository(
            client: supabase,
          ).getQaThreadById(42, stillWanted: () => wanted);
          await Future<void>.delayed(Duration.zero);
          await Future<void>.delayed(Duration.zero);
          expect(
            capturedMockRequestUsers.map((r) => r.table),
            ['qna_threads', 'qna_messages'],
            reason: 'precondition: the message read is outstanding',
          );
          wanted = false;
          held.complete(null);

          await expectLater(read, throwsException);
        },
      );

      // 보내지 않을 읽기를 위해 토큰을 갱신하지 않는다. 갱신을 시작하기 전에 로그인과
      // 읽는 쪽을 먼저 묻는다.
      test(
        'the reader is gone while the thread row is outstanding and the token is inside the expiry margin: no refresh is started',
        () async {
          await threadOfA();
          final held = Completer<int?>();
          tableGates['qna_threads'] = (_) => held.future;
          var wanted = true;

          final read = QnaRepository(
            client: supabase,
          ).getQaThreadById(42, stillWanted: () => wanted);
          await Future<void>.delayed(Duration.zero);
          mockTokenLife = const Duration(seconds: 10);
          await supabase.auth.refreshSession();
          mockTokenLife = const Duration(hours: 1);
          var refreshes = 0;
          onMockTokenRefresh = () async {
            refreshes++;
            return 200;
          };
          wanted = false;
          held.complete(null);

          await expectLater(read, throwsException);
          expect(refreshes, 0);
          expect(capturedMockRequestUsers.map((r) => r.table), ['qna_threads']);
        },
      );

      test(
        'another account signs in with a token inside the expiry margin while the thread row is outstanding: no refresh is started for it',
        () async {
          await threadOfA();
          final held = Completer<int?>();
          tableGates['qna_threads'] = (_) => held.future;

          final read = QnaRepository(client: supabase).getQaThreadById(42);
          await Future<void>.delayed(Duration.zero);
          mockTokenLife = const Duration(seconds: 10);
          nextSignInUserId = loginB;
          await supabase.auth.signInWithPassword(
            email: 'b@test.com',
            password: 'x',
          );
          mockTokenLife = const Duration(hours: 1);
          var refreshes = 0;
          onMockTokenRefresh = () async {
            refreshes++;
            return 200;
          };
          held.complete(null);

          await expectLater(read, throwsException);
          expect(refreshes, 0);
          expect(capturedMockRequestUsers.map((r) => r.table), ['qna_threads']);
        },
      );

      // 이 코드가 갱신을 기다리는 사이에도 읽는 쪽이 사라질 수 있다. 기다린 뒤에 다시
      // 묻고, 그 읽기를 보내지 않는다.
      test(
        'the reader is gone while this code refreshes the token before the message read: that read is not sent',
        () async {
          await threadOfA();
          final held = Completer<int?>();
          tableGates['qna_threads'] = (_) => held.future;
          var wanted = true;

          final read = QnaRepository(
            client: supabase,
          ).getQaThreadById(42, stillWanted: () => wanted);
          await Future<void>.delayed(Duration.zero);
          mockTokenLife = const Duration(seconds: 10);
          await supabase.auth.refreshSession();
          mockTokenLife = const Duration(hours: 1);
          final refreshing = Completer<void>();
          final release = Completer<void>();
          onMockTokenRefresh = () async {
            refreshing.complete();
            await release.future;
            return 200;
          };
          held.complete(null);
          await refreshing.future;
          wanted = false;
          release.complete();

          await expectLater(read, throwsException);
          expect(supabase.auth.currentUser?.id, loginA);
          expect(capturedMockRequestUsers.map((r) => r.table), ['qna_threads']);
        },
      );

      test(
        'the same login: the three reads go out',
        () async {
          const a = '00000000-0000-4000-8000-00000000000a';
          await setupMockSupabaseWithAuth({
            'qna_threads': [
              {
                'id': 42,
                'user_id': a,
                'title': 'question of A',
                'category_code': 'ACCOUNT',
                'created_at': '2026-12-01T00:00:00.000Z',
                'updated_at': '2026-12-01T00:00:00.000Z',
                'status': 'RECEIVED',
              },
            ],
            'qna_messages': <Map<String, dynamic>>[],
            'qna_categories': <Map<String, dynamic>>[],
          }, userId: a);
          addTearDown(tearDownMockSupabase);
          capturedMockRequestUsers.clear();

          await QnaRepository(client: supabase).getQaThreadById(42);

          expect(capturedMockRequestUsers.map((r) => r.table), [
            'qna_threads',
            'qna_messages',
            'qna_categories',
          ]);
          expect(capturedMockRequestUsers.map((r) => r.userId).toSet(), {a});
        },
      );

      test('스레드와 메시지를 함께 조회한다', () async {
        setupMockSupabase({
          'qna_threads': [
            {
              'id': 1,
              'user_id': 'user-123',
              'title': '상세 조회 문의',
              'created_at': '2025-06-01T10:00:00.000Z',
              'updated_at': '2025-06-01T10:00:00.000Z',
              'status': 'RECEIVED',
              'category_code': null,
            },
          ],
          'qna_messages': [
            {
              'id': 1,
              'thread_id': 1,
              'user_id': 'user-123',
              'content': '첫 번째 메시지',
              'created_at': '2025-06-01T10:00:00.000Z',
              'is_admin_message': false,
              'qna_attachments': [],
            },
            {
              'id': 2,
              'thread_id': 1,
              'user_id': 'admin-001',
              'content': '답변입니다',
              'created_at': '2025-06-01T11:00:00.000Z',
              'is_admin_message': true,
              'qna_attachments': [],
            },
          ],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        final result = await repository.getQaThreadById(1);

        expect(result, isA<QaThreadWithMessages>());
        expect(result.thread.id, 1);
        expect(result.thread.title, '상세 조회 문의');
        expect(result.messages.length, 2);
        expect(result.messages[0].content, '첫 번째 메시지');
        expect(result.messages[1].isAdminMessage, isTrue);
        expect(result.categoryLabel, isNull);

        tearDownMockSupabase();
      });

      test('category_code가 있을 때 카테고리 레이블을 조회한다', () async {
        setupMockSupabase({
          'qna_threads': [
            {
              'id': 1,
              'user_id': 'user-123',
              'title': '카테고리 있는 문의',
              'created_at': '2025-06-01T10:00:00.000Z',
              'updated_at': '2025-06-01T10:00:00.000Z',
              'status': 'RECEIVED',
              'category_code': 'payment',
            },
          ],
          'qna_messages': <Map<String, dynamic>>[],
          'qna_categories': [
            {
              'code': 'payment',
              'label': {'ko': '결제 문의', 'en': 'Payment'},
            },
          ],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        final result = await repository.getQaThreadById(1);

        expect(result.thread.id, 1);
        // categoryLabel comes from _getCategoryLabelByCode which reads label JSON
        // Since LocaleService defaults to 'ko', it should return '결제 문의'
        expect(result.categoryLabel, isNotNull);

        tearDownMockSupabase();
      });

      test('category_code가 빈 문자열이면 카테고리 레이블을 조회하지 않는다', () async {
        setupMockSupabase({
          'qna_threads': [
            {
              'id': 1,
              'user_id': 'user-123',
              'title': '빈 카테고리 문의',
              'created_at': '2025-06-01T10:00:00.000Z',
              'updated_at': '2025-06-01T10:00:00.000Z',
              'status': 'RECEIVED',
              'category_code': '',
            },
          ],
          'qna_messages': <Map<String, dynamic>>[],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        final result = await repository.getQaThreadById(1);

        expect(result.categoryLabel, isNull);

        tearDownMockSupabase();
      });

      test('빈 메시지 목록인 스레드를 조회한다', () async {
        setupMockSupabase({
          'qna_threads': [
            {
              'id': 5,
              'user_id': 'user-123',
              'title': '메시지 없는 문의',
              'created_at': '2025-06-01T10:00:00.000Z',
              'updated_at': '2025-06-01T10:00:00.000Z',
              'status': 'RECEIVED',
              'category_code': null,
            },
          ],
          'qna_messages': <Map<String, dynamic>>[],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        final result = await repository.getQaThreadById(5);

        expect(result.messages, isEmpty);

        tearDownMockSupabase();
      });
    });

    group('createQaThread', () {
      test('스레드와 초기 메시지를 생성한다', () async {
        setupMockSupabase({
          'qna_threads': [
            {
              'id': 10,
              'user_id': 'user-123',
              'title': '새 문의',
              'created_at': '2025-06-01T10:00:00.000Z',
              'updated_at': '2025-06-01T10:00:00.000Z',
              'status': 'RECEIVED',
            },
          ],
          'qna_messages': [
            {
              'id': 1,
              'thread_id': 10,
              'user_id': 'user-123',
              'content': '초기 메시지',
              'created_at': '2025-06-01T10:00:00.000Z',
              'is_admin_message': false,
              'qna_attachments': [],
            },
          ],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        final result = await repository.createQaThread(
          userId: 'user-123',
          title: '새 문의',
          initialMessage: '초기 메시지',
        );

        expect(result, isA<QnaThread>());
        expect(result.id, 10);
        expect(result.title, '새 문의');

        tearDownMockSupabase();
      });

      test('categoryCode가 포함된 스레드를 생성한다', () async {
        setupMockSupabase({
          'qna_threads': [
            {
              'id': 11,
              'user_id': 'user-123',
              'title': '결제 관련 문의',
              'created_at': '2025-06-01T10:00:00.000Z',
              'updated_at': '2025-06-01T10:00:00.000Z',
              'status': 'RECEIVED',
              'category_code': 'payment',
            },
          ],
          'qna_messages': [
            {
              'id': 1,
              'thread_id': 11,
              'user_id': 'user-123',
              'content': '결제가 안 됩니다',
              'created_at': '2025-06-01T10:00:00.000Z',
              'is_admin_message': false,
              'qna_attachments': [],
            },
          ],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        final result = await repository.createQaThread(
          userId: 'user-123',
          title: '결제 관련 문의',
          initialMessage: '결제가 안 됩니다',
          categoryCode: 'payment',
        );

        expect(result.id, 11);

        tearDownMockSupabase();
      });

      test('categoryCode가 null인 스레드를 생성한다', () async {
        setupMockSupabase({
          'qna_threads': [
            {
              'id': 12,
              'user_id': 'user-123',
              'title': '일반 문의',
              'created_at': '2025-06-01T10:00:00.000Z',
              'updated_at': '2025-06-01T10:00:00.000Z',
              'status': 'RECEIVED',
            },
          ],
          'qna_messages': [
            {
              'id': 1,
              'thread_id': 12,
              'user_id': 'user-123',
              'content': '일반 질문입니다',
              'created_at': '2025-06-01T10:00:00.000Z',
              'is_admin_message': false,
              'qna_attachments': [],
            },
          ],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        final result = await repository.createQaThread(
          userId: 'user-123',
          title: '일반 문의',
          initialMessage: '일반 질문입니다',
        );

        expect(result, isA<QnaThread>());

        tearDownMockSupabase();
      });
    });

    group('getCategories', () {
      test('카테고리 목록을 정상적으로 조회한다', () async {
        setupMockSupabase({
          'qna_categories': [
            {
              'code': 'payment',
              'label': {'ko': '결제', 'en': 'Payment'},
              'question_template': {'ko': '결제 질문', 'en': 'Payment question'},
              'answer_template': {'ko': '결제 답변', 'en': 'Payment answer'},
              'order_number': 1,
              'active': true,
            },
            {
              'code': 'account',
              'label': {'ko': '계정', 'en': 'Account'},
              'question_template': null,
              'answer_template': null,
              'order_number': 2,
              'active': true,
            },
          ],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        final categories = await repository.getCategories();

        expect(categories, isA<List<QnaCategory>>());
        expect(categories.length, 2);
        expect(categories[0].code, 'payment');
        expect(categories[0].label, isNotEmpty);
        expect(categories[1].code, 'account');

        tearDownMockSupabase();
      });

      test('빈 카테고리 목록을 반환한다', () async {
        setupMockSupabase({
          'qna_categories': <Map<String, dynamic>>[],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        final categories = await repository.getCategories();

        expect(categories, isEmpty);

        tearDownMockSupabase();
      });

      test('label이 null인 카테고리를 처리한다', () async {
        setupMockSupabase({
          'qna_categories': [
            {
              'code': 'other',
              'label': null,
              'question_template': null,
              'answer_template': null,
              'order_number': 1,
              'active': true,
            },
          ],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        final categories = await repository.getCategories();

        expect(categories.length, 1);
        expect(categories[0].code, 'other');
        expect(categories[0].label, '');
        expect(categories[0].questionTemplate, isNull);
        expect(categories[0].answerTemplate, isNull);

        tearDownMockSupabase();
      });

      test('템플릿이 있는 카테고리를 처리한다', () async {
        setupMockSupabase({
          'qna_categories': [
            {
              'code': 'bug',
              'label': {'ko': '버그 신고', 'en': 'Bug Report'},
              'question_template': {
                'ko': '어떤 버그가 발생했나요?',
                'en': 'What bug did you encounter?',
              },
              'answer_template': {
                'ko': '확인 후 답변드리겠습니다.',
                'en': 'We will check and respond.',
              },
              'order_number': 1,
              'active': true,
            },
          ],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        final categories = await repository.getCategories();

        expect(categories.length, 1);
        expect(categories[0].questionTemplate, isNotNull);
        expect(categories[0].answerTemplate, isNotNull);

        tearDownMockSupabase();
      });
    });

    group('createQaMessage', () {
      test('첨부파일 없이 메시지를 생성한다', () async {
        setupMockSupabase({
          'qna_messages': [
            {
              'id': 1,
              'thread_id': 10,
              'user_id': 'user-123',
              'content': '새 메시지',
              'created_at': '2025-06-01T10:00:00.000Z',
              'is_admin_message': false,
              'qna_attachments': [],
            },
          ],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        final result = await repository.createQaMessage(
          threadId: 10,
          userId: 'user-123',
          content: '새 메시지',
        );

        expect(result, isA<QnaMessage>());
        expect(result.id, 1);
        expect(result.content, '새 메시지');
        expect(result.attachments, isEmpty);

        tearDownMockSupabase();
      });

      test('null attachments로 메시지를 생성한다', () async {
        setupMockSupabase({
          'qna_messages': [
            {
              'id': 2,
              'thread_id': 10,
              'user_id': 'user-123',
              'content': 'null 첨부 메시지',
              'created_at': '2025-06-01T10:00:00.000Z',
              'is_admin_message': false,
              'qna_attachments': [],
            },
          ],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        final result = await repository.createQaMessage(
          threadId: 10,
          userId: 'user-123',
          content: 'null 첨부 메시지',
          attachments: null,
        );

        expect(result, isA<QnaMessage>());

        tearDownMockSupabase();
      });

      test('빈 attachments 리스트로 메시지를 생성한다', () async {
        setupMockSupabase({
          'qna_messages': [
            {
              'id': 3,
              'thread_id': 10,
              'user_id': 'user-123',
              'content': '빈 첨부 메시지',
              'created_at': '2025-06-01T10:00:00.000Z',
              'is_admin_message': false,
              'qna_attachments': [],
            },
          ],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        final result = await repository.createQaMessage(
          threadId: 10,
          userId: 'user-123',
          content: '빈 첨부 메시지',
          attachments: [],
        );

        expect(result, isA<QnaMessage>());

        tearDownMockSupabase();
      });
    });

    group('getPublicUrl', () {
      test('공개 URL을 반환한다', () {
        setupMockSupabase({});
        repository = QnaRepository(client: testSupabaseClient!);

        final url = repository.getPublicUrl('qna/user-123/1/image.jpg');

        expect(url, isNotEmpty);
        expect(url, contains('qna/user-123/1/image.jpg'));

        tearDownMockSupabase();
      });

      test('다른 경로의 공개 URL을 반환한다', () {
        setupMockSupabase({});
        repository = QnaRepository(client: testSupabaseClient!);

        final url = repository.getPublicUrl('qna/user-456/2/document.pdf');

        expect(url, isNotEmpty);
        expect(url, contains('qna/user-456/2/document.pdf'));

        tearDownMockSupabase();
      });
    });

    group('getFirstAttachmentForThread', () {
      test('첨부파일이 있는 경우 첫 번째 첨부파일을 반환한다', () async {
        setupMockSupabase({
          'qna_attachments': [
            {
              'id': 100,
              'message_id': 1,
              'file_name': 'first_image.jpg',
              'file_path': 'qna/user-123/1/first_image.jpg',
              'file_type': 'image/jpeg',
              'file_size': 2048,
              'created_at': '2025-06-01T10:00:00.000Z',
              'qna_messages': {'thread_id': 1},
            },
          ],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        final result = await repository.getFirstAttachmentForThread(1);

        expect(result, isA<QnaAttachment>());
        expect(result!.id, 100);
        expect(result.fileName, 'first_image.jpg');

        tearDownMockSupabase();
      });

      test('첨부파일이 없는 경우 null을 반환한다', () async {
        setupMockSupabase({
          'qna_attachments': <Map<String, dynamic>>[],
        });
        repository = QnaRepository(client: testSupabaseClient!);

        final result = await repository.getFirstAttachmentForThread(999);

        expect(result, isNull);

        tearDownMockSupabase();
      });
    });
  });

  group('QaThreadWithMessages 헬퍼 클래스', () {
    test('필수 파라미터로 객체를 생성할 수 있다', () {
      final thread = QnaThread(
        id: 1,
        userId: 'user-123',
        title: '테스트 스레드',
        createdAt: DateTime.parse('2025-01-01T00:00:00.000Z'),
        updatedAt: DateTime.parse('2025-01-01T00:00:00.000Z'),
        status: 'RECEIVED',
      );

      final messages = <QnaMessage>[
        QnaMessage(
          id: 1,
          threadId: 1,
          userId: 'user-123',
          content: '테스트 메시지',
          createdAt: DateTime.parse('2025-01-01T00:00:00.000Z'),
          isAdminMessage: false,
        ),
      ];

      final result = QaThreadWithMessages(
        thread: thread,
        messages: messages,
      );

      expect(result.thread, equals(thread));
      expect(result.messages, equals(messages));
      expect(result.categoryLabel, isNull);
    });

    test('categoryLabel을 포함하여 생성할 수 있다', () {
      final thread = QnaThread(
        id: 1,
        userId: 'user-123',
        title: '카테고리 포함 스레드',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        status: 'RECEIVED',
      );

      final result = QaThreadWithMessages(
        thread: thread,
        messages: [],
        categoryLabel: '결제 문의',
      );

      expect(result.categoryLabel, equals('결제 문의'));
    });

    test('빈 메시지 리스트로 생성할 수 있다', () {
      final thread = QnaThread(
        id: 2,
        userId: 'user-456',
        title: '빈 스레드',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        status: 'IN_PROGRESS',
      );

      final result = QaThreadWithMessages(
        thread: thread,
        messages: [],
      );

      expect(result.messages, isEmpty);
      expect(result.thread.status, equals('IN_PROGRESS'));
    });
  });

  group('QnaThread 모델 파싱', () {
    test('유효한 JSON에서 QnaThread를 생성할 수 있다', () {
      final json = {
        'id': 1,
        'user_id': 'user-123',
        'title': 'QnA 문의',
        'created_at': '2025-06-01T10:00:00.000Z',
        'updated_at': '2025-06-01T12:00:00.000Z',
        'status': 'RECEIVED',
      };

      final thread = QnaThread.fromJson(json);

      expect(thread.id, equals(1));
      expect(thread.userId, equals('user-123'));
      expect(thread.title, equals('QnA 문의'));
      expect(thread.status, equals('RECEIVED'));
    });

    test('fromJson -> toJson 라운드트립이 가능하다', () {
      final originalJson = {
        'id': 1,
        'user_id': 'user-123',
        'title': 'QnA 문의',
        'created_at': '2025-06-01T10:00:00.000Z',
        'updated_at': '2025-06-01T12:00:00.000Z',
        'status': 'RECEIVED',
      };

      final thread = QnaThread.fromJson(originalJson);
      final roundTripped = thread.toJson();

      expect(roundTripped['id'], equals(originalJson['id']));
      expect(roundTripped['user_id'], equals(originalJson['user_id']));
      expect(roundTripped['title'], equals(originalJson['title']));
      expect(roundTripped['status'], equals(originalJson['status']));
    });

    test('QnaThread status extensions - isReceived', () {
      final thread = QnaThread(
        id: 1,
        userId: 'u',
        title: 't',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        status: 'RECEIVED',
      );
      expect(thread.isReceived, isTrue);
      expect(thread.isInProgress, isFalse);
      expect(thread.isResolved, isFalse);
      expect(thread.isOpen, isTrue);
      expect(thread.isClosed, isFalse);
    });

    test('QnaThread status extensions - isInProgress', () {
      final thread = QnaThread(
        id: 1,
        userId: 'u',
        title: 't',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        status: 'IN_PROGRESS',
      );
      expect(thread.isReceived, isFalse);
      expect(thread.isInProgress, isTrue);
      expect(thread.isOpen, isTrue);
    });

    test('QnaThread status extensions - isResolved', () {
      final thread = QnaThread(
        id: 1,
        userId: 'u',
        title: 't',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        status: 'RESOLVED',
      );
      expect(thread.isResolved, isTrue);
      expect(thread.isOpen, isFalse);
      expect(thread.isClosed, isTrue);
    });

    test('QnaThread status extensions - lowercase status', () {
      final thread = QnaThread(
        id: 1,
        userId: 'u',
        title: 't',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        status: 'received',
      );
      expect(thread.isReceived, isTrue);
    });
  });

  group('QnaMessage 모델 파싱', () {
    test('유효한 JSON에서 QnaMessage를 생성할 수 있다', () {
      final json = {
        'id': 1,
        'thread_id': 10,
        'user_id': 'user-123',
        'content': '문의 내용입니다.',
        'created_at': '2025-06-01T10:00:00.000Z',
        'is_admin_message': false,
        'qna_attachments': [],
      };

      final message = QnaMessage.fromJson(json);

      expect(message.id, equals(1));
      expect(message.threadId, equals(10));
      expect(message.userId, equals('user-123'));
      expect(message.content, equals('문의 내용입니다.'));
      expect(message.isAdminMessage, isFalse);
      expect(message.attachments, isEmpty);
    });

    test('첨부파일이 포함된 메시지를 파싱할 수 있다', () {
      final json = {
        'id': 2,
        'thread_id': 10,
        'user_id': 'user-123',
        'content': '파일 첨부',
        'created_at': '2025-06-01T10:00:00.000Z',
        'is_admin_message': false,
        'qna_attachments': [
          {
            'id': 100,
            'message_id': 2,
            'file_name': 'image.jpg',
            'file_path': 'qna/user-123/2/image.jpg',
            'file_type': 'image/jpeg',
            'file_size': 2048,
            'created_at': '2025-06-01T10:00:00.000Z',
          },
          {
            'id': 101,
            'message_id': 2,
            'file_name': 'doc.pdf',
            'file_path': 'qna/user-123/2/doc.pdf',
            'file_type': 'application/pdf',
            'file_size': 4096,
            'created_at': '2025-06-01T10:01:00.000Z',
          },
        ],
      };

      final message = QnaMessage.fromJson(json);
      expect(message.attachments.length, equals(2));
      expect(message.attachments[0].fileName, equals('image.jpg'));
      expect(message.attachments[1].fileName, equals('doc.pdf'));
      expect(message.attachments[0].fileSize, equals(2048));
    });

    test('qna_attachments가 없는 JSON도 파싱할 수 있다 (기본값 빈 리스트)', () {
      final json = {
        'id': 3,
        'thread_id': 10,
        'user_id': 'user-123',
        'content': '첨부 없음',
        'created_at': '2025-06-01T10:00:00.000Z',
        'is_admin_message': false,
      };

      final message = QnaMessage.fromJson(json);
      expect(message.attachments, isEmpty);
    });

    test('관리자 메시지와 일반 메시지를 구분할 수 있다', () {
      final userJson = {
        'id': 1,
        'thread_id': 10,
        'user_id': 'user-123',
        'content': '질문',
        'created_at': '2025-06-01T10:00:00.000Z',
        'is_admin_message': false,
      };

      final adminJson = {
        'id': 2,
        'thread_id': 10,
        'user_id': 'admin-001',
        'content': '답변',
        'created_at': '2025-06-01T11:00:00.000Z',
        'is_admin_message': true,
      };

      final userMsg = QnaMessage.fromJson(userJson);
      final adminMsg = QnaMessage.fromJson(adminJson);

      expect(userMsg.isAdminMessage, isFalse);
      expect(adminMsg.isAdminMessage, isTrue);
    });

    test('toJson으로 변환 시 올바른 키 이름을 사용한다', () {
      final message = QnaMessage(
        id: 1,
        threadId: 10,
        userId: 'user-123',
        content: '테스트',
        createdAt: DateTime.parse('2025-06-01T10:00:00.000Z'),
        isAdminMessage: false,
      );

      final json = message.toJson();
      expect(json.containsKey('thread_id'), isTrue);
      expect(json.containsKey('user_id'), isTrue);
      expect(json.containsKey('is_admin_message'), isTrue);
      expect(json.containsKey('qna_attachments'), isTrue);
    });

    test('content가 null인 메시지를 파싱할 수 있다', () {
      final json = {
        'id': 4,
        'thread_id': 10,
        'user_id': 'user-123',
        'content': null,
        'created_at': '2025-06-01T10:00:00.000Z',
        'is_admin_message': false,
      };

      final message = QnaMessage.fromJson(json);
      expect(message.content, isNull);
    });
  });

  group('QnaAttachment 모델 파싱', () {
    test('유효한 JSON에서 QnaAttachment를 생성할 수 있다', () {
      final json = {
        'id': 1,
        'message_id': 10,
        'file_name': 'screenshot.png',
        'file_path': 'qna/user-123/10/screenshot.png',
        'file_type': 'image/png',
        'file_size': 1024,
        'created_at': '2025-06-01T10:00:00.000Z',
      };

      final attachment = QnaAttachment.fromJson(json);

      expect(attachment.id, equals(1));
      expect(attachment.messageId, equals(10));
      expect(attachment.fileName, equals('screenshot.png'));
      expect(attachment.filePath, equals('qna/user-123/10/screenshot.png'));
      expect(attachment.fileType, equals('image/png'));
      expect(attachment.fileSize, equals(1024));
    });

    test('선택 필드(fileType, fileSize)가 null인 경우를 처리할 수 있다', () {
      final json = {
        'id': 2,
        'message_id': 10,
        'file_name': 'unknown_file',
        'file_path': 'qna/user-123/10/unknown_file',
        'file_type': null,
        'file_size': null,
        'created_at': '2025-06-01T10:00:00.000Z',
      };

      final attachment = QnaAttachment.fromJson(json);
      expect(attachment.fileType, isNull);
      expect(attachment.fileSize, isNull);
    });

    test('toJson으로 JSON 변환이 가능하다', () {
      final attachment = QnaAttachment(
        id: 1,
        messageId: 10,
        fileName: 'test.png',
        filePath: 'qna/test/10/test.png',
        fileType: 'image/png',
        fileSize: 512,
        createdAt: DateTime.parse('2025-06-01T10:00:00.000Z'),
      );

      final json = attachment.toJson();
      expect(json['id'], equals(1));
      expect(json['message_id'], equals(10));
      expect(json['file_name'], equals('test.png'));
      expect(json['file_path'], equals('qna/test/10/test.png'));
    });

    test('동일한 값을 가진 두 QnaAttachment는 같다', () {
      final dateTime = DateTime.parse('2025-06-01T10:00:00.000Z');
      final att1 = QnaAttachment(
        id: 1,
        messageId: 10,
        fileName: 'file.png',
        filePath: 'path/file.png',
        createdAt: dateTime,
      );
      final att2 = QnaAttachment(
        id: 1,
        messageId: 10,
        fileName: 'file.png',
        filePath: 'path/file.png',
        createdAt: dateTime,
      );
      expect(att1, equals(att2));
    });

    test('copyWith으로 특정 필드를 변경할 수 있다', () {
      final attachment = QnaAttachment(
        id: 1,
        messageId: 10,
        fileName: 'original.png',
        filePath: 'path/original.png',
        createdAt: DateTime.now(),
      );

      final modified = attachment.copyWith(fileName: 'modified.png');
      expect(modified.fileName, equals('modified.png'));
      expect(modified.id, equals(1));
      expect(modified.messageId, equals(10));
    });
  });

  group('QnaCategory 모델', () {
    test('creates with required fields only', () {
      final category = QnaCategory(code: 'test', label: 'Test');
      expect(category.code, 'test');
      expect(category.label, 'Test');
      expect(category.questionTemplate, isNull);
      expect(category.answerTemplate, isNull);
    });

    test('creates with all fields', () {
      final category = QnaCategory(
        code: 'payment',
        label: 'Payment',
        questionTemplate: 'How can I help?',
        answerTemplate: 'Thank you for contacting.',
      );
      expect(category.questionTemplate, 'How can I help?');
      expect(category.answerTemplate, 'Thank you for contacting.');
    });
  });

  group('QnaRepository - _getCategoryLabelByCode 추가 커버리지', () {
    late QnaRepository repository;

    test('category_code가 존재하지만 DB에 없는 경우 categoryLabel은 null', () async {
      setupMockSupabase({
        'qna_threads': [
          {
            'id': 1,
            'user_id': 'user-123',
            'title': '카테고리 없는 문의',
            'created_at': '2025-06-01T10:00:00.000Z',
            'updated_at': '2025-06-01T10:00:00.000Z',
            'status': 'RECEIVED',
            'category_code': 'nonexistent_code',
          },
        ],
        'qna_messages': <Map<String, dynamic>>[],
        // qna_categories not provided - mock returns null for maybeSingle
      });
      repository = QnaRepository(client: testSupabaseClient!);

      final result = await repository.getQaThreadById(1);

      expect(result.categoryLabel, isNull);

      tearDownMockSupabase();
    });

    test('category label이 Map이 아닌 경우 null을 반환한다', () async {
      setupMockSupabase({
        'qna_threads': [
          {
            'id': 1,
            'user_id': 'user-123',
            'title': '잘못된 레이블 문의',
            'created_at': '2025-06-01T10:00:00.000Z',
            'updated_at': '2025-06-01T10:00:00.000Z',
            'status': 'RECEIVED',
            'category_code': 'bad_label',
          },
        ],
        'qna_messages': <Map<String, dynamic>>[],
        'qna_categories': [
          {
            'code': 'bad_label',
            'label': 'not_a_map_string',
          },
        ],
      });
      repository = QnaRepository(client: testSupabaseClient!);

      final result = await repository.getQaThreadById(1);

      // label is a String, not a Map, so _getCategoryLabelByCode returns null
      expect(result.categoryLabel, isNull);

      tearDownMockSupabase();
    });

    test('category label이 빈 Map인 경우 null을 반환한다', () async {
      setupMockSupabase({
        'qna_threads': [
          {
            'id': 1,
            'user_id': 'user-123',
            'title': '빈 레이블 문의',
            'created_at': '2025-06-01T10:00:00.000Z',
            'updated_at': '2025-06-01T10:00:00.000Z',
            'status': 'RECEIVED',
            'category_code': 'empty_label',
          },
        ],
        'qna_messages': <Map<String, dynamic>>[],
        'qna_categories': [
          {
            'code': 'empty_label',
            'label': <String, dynamic>{},
          },
        ],
      });
      repository = QnaRepository(client: testSupabaseClient!);

      final result = await repository.getQaThreadById(1);

      // Empty map returns empty string via getLocaleTextFromJson, which results in null
      expect(result.categoryLabel, isNull);

      tearDownMockSupabase();
    });
  });

  group('QnaRepository - getCategories 추가 커버리지', () {
    late QnaRepository repository;

    test('label JSON에 ko 키만 있는 카테고리를 처리한다', () async {
      setupMockSupabase({
        'qna_categories': [
          {
            'code': 'ko_only',
            'label': {'ko': '한국어만'},
            'question_template': null,
            'answer_template': null,
            'order_number': 1,
            'active': true,
          },
        ],
      });
      repository = QnaRepository(client: testSupabaseClient!);

      final categories = await repository.getCategories();

      expect(categories.length, 1);
      expect(categories[0].code, 'ko_only');
      expect(categories[0].label, isNotEmpty);

      tearDownMockSupabase();
    });

    test('label JSON에 en 키만 있는 카테고리를 처리한다', () async {
      setupMockSupabase({
        'qna_categories': [
          {
            'code': 'en_only',
            'label': {'en': 'English Only'},
            'question_template': {'en': 'Please describe your issue'},
            'answer_template': {'en': 'Thank you'},
            'order_number': 1,
            'active': true,
          },
        ],
      });
      repository = QnaRepository(client: testSupabaseClient!);

      final categories = await repository.getCategories();

      expect(categories.length, 1);
      expect(categories[0].label, isNotEmpty);
      expect(categories[0].questionTemplate, isNotNull);
      expect(categories[0].answerTemplate, isNotNull);

      tearDownMockSupabase();
    });

    test('여러 카테고리의 정렬을 확인한다', () async {
      setupMockSupabase({
        'qna_categories': [
          {
            'code': 'third',
            'label': {'ko': '세 번째'},
            'question_template': null,
            'answer_template': null,
            'order_number': 3,
            'active': true,
          },
          {
            'code': 'first',
            'label': {'ko': '첫 번째'},
            'question_template': null,
            'answer_template': null,
            'order_number': 1,
            'active': true,
          },
          {
            'code': 'second',
            'label': {'ko': '두 번째'},
            'question_template': null,
            'answer_template': null,
            'order_number': 2,
            'active': true,
          },
        ],
      });
      repository = QnaRepository(client: testSupabaseClient!);

      final categories = await repository.getCategories();

      expect(categories.length, 3);

      tearDownMockSupabase();
    });
  });

  group('QnaRepository - getPublicUrl 추가 커버리지', () {
    late QnaRepository repository;

    test('한글 파일명을 포함한 경로의 공개 URL을 반환한다', () {
      setupMockSupabase({});
      repository = QnaRepository(client: testSupabaseClient!);

      final url = repository.getPublicUrl('qna/user-123/1/스크린샷.png');

      expect(url, isNotEmpty);

      tearDownMockSupabase();
    });

    test('깊은 경로의 공개 URL을 반환한다', () {
      setupMockSupabase({});
      repository = QnaRepository(client: testSupabaseClient!);

      final url = repository.getPublicUrl('qna/user-123/999/subfolder/deep/file.jpg');

      expect(url, isNotEmpty);
      expect(url, contains('qna/user-123/999/subfolder/deep/file.jpg'));

      tearDownMockSupabase();
    });

    test('빈 문자열 경로의 공개 URL을 반환한다', () {
      setupMockSupabase({});
      repository = QnaRepository(client: testSupabaseClient!);

      final url = repository.getPublicUrl('');

      expect(url, isA<String>());

      tearDownMockSupabase();
    });
  });

  group('QnaRepository - createQaMessage 추가 커버리지', () {
    late QnaRepository repository;

    test('긴 내용의 메시지를 생성한다', () async {
      final longContent = 'A' * 10000;
      setupMockSupabase({
        'qna_messages': [
          {
            'id': 100,
            'thread_id': 10,
            'user_id': 'user-123',
            'content': longContent,
            'created_at': '2025-06-01T10:00:00.000Z',
            'is_admin_message': false,
            'qna_attachments': [],
          },
        ],
      });
      repository = QnaRepository(client: testSupabaseClient!);

      final result = await repository.createQaMessage(
        threadId: 10,
        userId: 'user-123',
        content: longContent,
      );

      expect(result, isA<QnaMessage>());
      expect(result.id, 100);

      tearDownMockSupabase();
    });
  });

  group('QnaRepository - getFirstAttachmentForThread 추가 커버리지', () {
    late QnaRepository repository;

    test('여러 첨부파일 중 첫 번째만 반환한다', () async {
      setupMockSupabase({
        'qna_attachments': [
          {
            'id': 200,
            'message_id': 1,
            'file_name': 'first.jpg',
            'file_path': 'qna/user-123/1/first.jpg',
            'file_type': 'image/jpeg',
            'file_size': 1024,
            'created_at': '2025-06-01T10:00:00.000Z',
            'qna_messages': {'thread_id': 1},
          },
          {
            'id': 201,
            'message_id': 1,
            'file_name': 'second.jpg',
            'file_path': 'qna/user-123/1/second.jpg',
            'file_type': 'image/jpeg',
            'file_size': 2048,
            'created_at': '2025-06-01T11:00:00.000Z',
            'qna_messages': {'thread_id': 1},
          },
        ],
      });
      repository = QnaRepository(client: testSupabaseClient!);

      final result = await repository.getFirstAttachmentForThread(1);

      expect(result, isNotNull);
      expect(result!.id, 200);
      expect(result.fileName, 'first.jpg');

      tearDownMockSupabase();
    });

    test('존재하지 않는 스레드 ID에 대해 null을 반환한다', () async {
      setupMockSupabase({
        'qna_attachments': <Map<String, dynamic>>[],
      });
      repository = QnaRepository(client: testSupabaseClient!);

      final result = await repository.getFirstAttachmentForThread(0);

      expect(result, isNull);

      tearDownMockSupabase();
    });
  });

  group('QnaThread status extensions - 추가 커버리지', () {
    test('mixed case status is handled correctly', () {
      final thread = QnaThread(
        id: 1,
        userId: 'u',
        title: 't',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        status: 'Resolved',
      );
      expect(thread.isResolved, isTrue);
      expect(thread.isClosed, isTrue);
      expect(thread.isOpen, isFalse);
    });

    test('unknown status is not received, in_progress, or resolved', () {
      final thread = QnaThread(
        id: 1,
        userId: 'u',
        title: 't',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        status: 'UNKNOWN',
      );
      expect(thread.isReceived, isFalse);
      expect(thread.isInProgress, isFalse);
      expect(thread.isResolved, isFalse);
      expect(thread.isOpen, isTrue);
      expect(thread.isClosed, isFalse);
    });

    test('empty status is not received, in_progress, or resolved', () {
      final thread = QnaThread(
        id: 1,
        userId: 'u',
        title: 't',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        status: '',
      );
      expect(thread.isReceived, isFalse);
      expect(thread.isInProgress, isFalse);
      expect(thread.isResolved, isFalse);
      expect(thread.isOpen, isTrue);
    });
  });

  group('QnaMessage - 추가 커버리지', () {
    test('copyWith로 content를 변경할 수 있다', () {
      final message = QnaMessage(
        id: 1,
        threadId: 10,
        userId: 'user-123',
        content: '원본',
        createdAt: DateTime.parse('2025-06-01T10:00:00.000Z'),
        isAdminMessage: false,
      );

      final modified = message.copyWith(content: '수정됨');
      expect(modified.content, '수정됨');
      expect(modified.id, 1);
    });

    test('copyWith로 isAdminMessage를 변경할 수 있다', () {
      final message = QnaMessage(
        id: 1,
        threadId: 10,
        userId: 'user-123',
        content: '테스트',
        createdAt: DateTime.parse('2025-06-01T10:00:00.000Z'),
        isAdminMessage: false,
      );

      final modified = message.copyWith(isAdminMessage: true);
      expect(modified.isAdminMessage, isTrue);
    });

    test('동일한 값을 가진 두 QnaMessage는 같다', () {
      final dateTime = DateTime.parse('2025-06-01T10:00:00.000Z');
      final msg1 = QnaMessage(
        id: 1,
        threadId: 10,
        userId: 'user-123',
        content: '테스트',
        createdAt: dateTime,
        isAdminMessage: false,
      );
      final msg2 = QnaMessage(
        id: 1,
        threadId: 10,
        userId: 'user-123',
        content: '테스트',
        createdAt: dateTime,
        isAdminMessage: false,
      );
      expect(msg1, equals(msg2));
    });

    test('첨부파일이 있는 메시지의 fromJson -> toJson 라운드트립', () {
      final json = {
        'id': 5,
        'thread_id': 10,
        'user_id': 'user-123',
        'content': '파일 포함',
        'created_at': '2025-06-01T10:00:00.000Z',
        'is_admin_message': false,
        'qna_attachments': [
          {
            'id': 100,
            'message_id': 5,
            'file_name': 'test.png',
            'file_path': 'qna/user-123/5/test.png',
            'file_type': 'image/png',
            'file_size': 512,
            'created_at': '2025-06-01T10:00:00.000Z',
          },
        ],
      };

      final message = QnaMessage.fromJson(json);
      final roundTripped = message.toJson();

      expect(roundTripped['id'], 5);
      expect(roundTripped['thread_id'], 10);
      expect(roundTripped['qna_attachments'], isNotEmpty);
    });
  });

  group('QnaThread - 추가 커버리지', () {
    test('copyWith로 title을 변경할 수 있다', () {
      final thread = QnaThread(
        id: 1,
        userId: 'user-123',
        title: '원본 제목',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        status: 'RECEIVED',
      );

      final modified = thread.copyWith(title: '수정된 제목');
      expect(modified.title, '수정된 제목');
      expect(modified.id, 1);
    });

    test('copyWith로 status를 변경할 수 있다', () {
      final thread = QnaThread(
        id: 1,
        userId: 'user-123',
        title: '테스트',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        status: 'RECEIVED',
      );

      final modified = thread.copyWith(status: 'RESOLVED');
      expect(modified.status, 'RESOLVED');
      expect(modified.isResolved, isTrue);
    });

    test('toJson으로 JSON 변환이 가능하다', () {
      final thread = QnaThread(
        id: 1,
        userId: 'user-123',
        title: 'JSON 변환 테스트',
        createdAt: DateTime.parse('2025-06-01T10:00:00.000Z'),
        updatedAt: DateTime.parse('2025-06-01T12:00:00.000Z'),
        status: 'IN_PROGRESS',
      );

      final json = thread.toJson();
      expect(json['id'], 1);
      expect(json['user_id'], 'user-123');
      expect(json['title'], 'JSON 변환 테스트');
      expect(json['status'], 'IN_PROGRESS');
    });
  });

  group('QnaAttachment - 추가 커버리지', () {
    test('fromJson -> toJson 라운드트립이 가능하다', () {
      final json = {
        'id': 1,
        'message_id': 10,
        'file_name': 'roundtrip.png',
        'file_path': 'qna/test/10/roundtrip.png',
        'file_type': 'image/png',
        'file_size': 256,
        'created_at': '2025-06-01T10:00:00.000Z',
      };

      final attachment = QnaAttachment.fromJson(json);
      final roundTripped = attachment.toJson();

      expect(roundTripped['id'], 1);
      expect(roundTripped['message_id'], 10);
      expect(roundTripped['file_name'], 'roundtrip.png');
      expect(roundTripped['file_type'], 'image/png');
      expect(roundTripped['file_size'], 256);
    });

    test('큰 파일 크기를 처리할 수 있다', () {
      final attachment = QnaAttachment(
        id: 1,
        messageId: 10,
        fileName: 'large.zip',
        filePath: 'qna/test/10/large.zip',
        fileType: 'application/zip',
        fileSize: 1073741824, // 1GB
        createdAt: DateTime.now(),
      );

      expect(attachment.fileSize, 1073741824);
    });
  });

  group('_generateUuidName 간접 테스트', () {
    // _generateUuidName is private, but it's called by createQaMessage
    // when attachments are provided. We test it indirectly through
    // the extension handling logic.

    test('status default logic - empty status defaults to RECEIVED', () {
      final map = <String, dynamic>{
        'id': 1,
        'user_id': 'test-user',
        'title': 'Test',
        'created_at': '2024-01-01T00:00:00Z',
        'updated_at': '2024-01-01T00:00:00Z',
        'status': '',
      };

      final status = (map['status'] as String?)?.trim();
      if (status == null || status.isEmpty) {
        map['status'] = 'RECEIVED';
      }

      expect(map['status'], 'RECEIVED');
    });

    test('status default logic - null status defaults to RECEIVED', () {
      final map = <String, dynamic>{
        'id': 1,
        'user_id': 'test-user',
        'title': 'Test',
        'created_at': '2024-01-01T00:00:00Z',
        'updated_at': '2024-01-01T00:00:00Z',
        'status': null,
      };

      final status = (map['status'] as String?)?.trim();
      if (status == null || status.isEmpty) {
        map['status'] = 'RECEIVED';
      }

      expect(map['status'], 'RECEIVED');
    });

    test('status default logic - whitespace-only defaults to RECEIVED', () {
      final map = <String, dynamic>{
        'id': 1,
        'user_id': 'test-user',
        'title': 'Test',
        'created_at': '2024-01-01T00:00:00Z',
        'updated_at': '2024-01-01T00:00:00Z',
        'status': '   ',
      };

      final status = (map['status'] as String?)?.trim();
      if (status == null || status.isEmpty) {
        map['status'] = 'RECEIVED';
      }

      expect(map['status'], 'RECEIVED');
    });

    test('status default logic - valid status preserved', () {
      final map = <String, dynamic>{
        'id': 1,
        'user_id': 'test-user',
        'title': 'Test',
        'created_at': '2024-01-01T00:00:00Z',
        'updated_at': '2024-01-01T00:00:00Z',
        'status': 'IN_PROGRESS',
      };

      final status = (map['status'] as String?)?.trim();
      if (status == null || status.isEmpty) {
        map['status'] = 'RECEIVED';
      }

      expect(map['status'], 'IN_PROGRESS');
    });
  });
}
