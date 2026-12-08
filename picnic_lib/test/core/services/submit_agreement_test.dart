// PICNIC-3353: 약관 동의는 서버 함수로 저장하고, 상태를 따로 다시 읽어 확인한 뒤에만
// 성공이다. 예전 표(user_agreement)에는 쓰지 않는다.
import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:picnic_lib/core/services/agreement_service.dart';
import 'package:picnic_lib/core/services/auth/auth_owner.dart';
import 'package:picnic_lib/core/utils/retry_http_client.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _a = '00000000-0000-4000-8000-00000000000a';
const _b = '00000000-0000-4000-8000-00000000000b';
const _t1 = '2026-12-01T03:00:00+00:00';
const _t2 = '2026-12-01T04:00:00+00:00';

String _jwt(String id, {Duration life = const Duration(hours: 1)}) {
  String part(Object o) =>
      base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  final exp = DateTime.now().add(life).millisecondsSinceEpoch ~/ 1000;
  return '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
      '${part({'sub': id, 'aud': 'authenticated', 'role': 'authenticated', 'exp': exp})}.s';
}

/// 요청의 Bearer 토큰이 가리키는 계정. 실제 서버의 `auth.uid()` 와 같다.
String? _callerOf(http.BaseRequest r) {
  final authorization = r.headers['authorization'];
  if (authorization == null || !authorization.startsWith('Bearer ')) return null;
  final parts = authorization.substring('Bearer '.length).split('.');
  if (parts.length != 3) return null;
  final claims = jsonDecode(
    utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
  );
  return claims is Map ? claims['sub'] as String? : null;
}

/// 요청의 Bearer 토큰이 만료됐는가. 토큰이 없으면 false.
bool _expired(http.BaseRequest r) {
  final authorization = r.headers['authorization'];
  if (authorization == null || !authorization.startsWith('Bearer ')) return false;
  final parts = authorization.substring('Bearer '.length).split('.');
  if (parts.length != 3) return false;
  final claims = jsonDecode(
    utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
  );
  final exp = claims is Map ? claims['exp'] : null;
  return exp is int &&
      DateTime.now().isAfter(DateTime.fromMillisecondsSinceEpoch(exp * 1000));
}

/// 필수 동의 서버 함수 두 개와 프로필 표. 저장은 처음 시각을 바꾸지 않는다.
///
/// 실제 서버처럼 요청의 토큰으로 계정을 정한다. [userId] 는 로그인 응답에만 쓴다.
class _Server {
  final Map<String, Map<String, dynamic>> rows = {};
  String clock = _t1;
  String userId = _a;
  int authRequests = 0;

  /// 로그인 응답으로 주는 접근 토큰의 수명.
  Duration tokenLife = const Duration(hours: 1);

  /// 로그인과 토큰 갱신 응답에 서버가 적는 수명(초, `expires_in`). null 이면 적지
  /// 않는다. 실제 서버는 토큰의 수명을 적는다. [tokenLife] 만 짧게 하면 발급된 지
  /// 오래된 토큰이거나, 시계가 서버보다 앞선 기기가 보는 새 토큰이다.
  int? declaredLife = 3600;

  /// 토큰 갱신 요청에 응답하기 전에 실행된다. 400 이상을 돌려주면 그 상태 코드의
  /// 오류로 끝내고, 아니면 새 토큰으로 답한다.
  Future<int> Function()? onRefresh;

  /// 저장 함수의 응답 상태.
  int submitStatus = 200;

  /// 상태 함수의 응답 상태.
  int statusReadStatus = 200;

  /// 상태 함수가 오류로 답할 때의 본문. 없으면 `{message: no}` 다.
  Map<String, dynamic>? statusReadError;

  /// 저장 함수가 저장한 것처럼 답하지만 저장하지 않는다.
  bool dropSubmits = false;

  /// 저장 함수의 응답 본문을 바꾼다.
  Object? Function(Map<String, dynamic>)? onSubmitReply;

  /// 상태 함수의 응답 본문을 바꾼다.
  Object? Function(Map<String, dynamic>)? onStatusReply;

  /// 저장한 뒤, 응답하기 전.
  Future<void> Function()? afterWrite;

  /// 프로필 표의 행. id → 행.
  final Map<String, Map<String, dynamic>> profiles = {};
  int profileStatus = 200;
  String? rawProfiles;

  final List<http.Request> requests = [];

  List<http.Request> get submits => [
    for (final r in requests)
      if (r.url.path == '/rest/v1/rpc/submit_required_agreement') r,
  ];
  List<http.Request> get statusReads => [
    for (final r in requests)
      if (r.url.path == '/rest/v1/rpc/get_required_agreement_status') r,
  ];

  Map<String, dynamic> statusOf(String id) {
    final row = rows[id];
    return {
      'user_id': id,
      'agreed': row?['terms'] != null && row?['privacy'] != null,
      'terms': row?['terms'],
      'privacy': row?['privacy'],
    };
  }

  Future<http.Response> handle(http.Request r) async {
    http.Response reply(Object? body, int status) => http.Response(
      jsonEncode(body),
      status,
      request: r,
      headers: {'content-type': 'application/json'},
    );
    if (r.url.path.contains('/auth/v1/')) {
      authRequests++;
      final refresh = onRefresh;
      if (refresh != null &&
          r.url.queryParameters['grant_type'] == 'refresh_token') {
        final status = await refresh();
        if (status >= 400) return reply({'message': 'unavailable'}, status);
      }
      return reply({
        'access_token': _jwt(userId, life: tokenLife),
        'token_type': 'bearer',
        'expires_in': declaredLife,
        'refresh_token': 'r-$userId',
        'user': {
          'id': userId,
          'aud': 'authenticated',
          'role': 'authenticated',
          'app_metadata': <String, dynamic>{},
          'user_metadata': <String, dynamic>{},
          'created_at': '2026-01-01T00:00:00Z',
        },
      }, 200);
    }
    requests.add(r);
    // 실제 서버(PostgREST)는 만료된 토큰의 요청을 함수에 넘기지 않고 거절한다.
    if (_expired(r)) {
      return reply({'code': 'PGRST301', 'message': 'JWT expired'}, 401);
    }
    final caller = _callerOf(r);
    if (r.url.path == '/rest/v1/rpc/submit_required_agreement') {
      if (submitStatus >= 400) return reply({'message': 'no'}, submitStatus);
      if (caller == null) return reply({'message': 'no caller'}, 403);
      final choices = jsonDecode(r.body) as Map;
      if (choices['p_terms_accepted'] != true ||
          choices['p_privacy_accepted'] != true) {
        return reply({'message': 'Both choices must be accepted'}, 400);
      }
      final stored = {'id': caller, 'terms': clock, 'privacy': clock};
      final answer = rows[caller] ?? stored;
      if (!dropSubmits) rows.putIfAbsent(caller, () => stored);
      await afterWrite?.call();
      final body = {
        'user_id': caller,
        'agreed': true,
        'terms': answer['terms'],
        'privacy': answer['privacy'],
      };
      return reply(onSubmitReply == null ? body : onSubmitReply!(body), 200);
    }
    if (r.url.path == '/rest/v1/rpc/get_required_agreement_status') {
      if (statusReadStatus >= 400) {
        return reply(statusReadError ?? {'message': 'no'}, statusReadStatus);
      }
      if (caller == null) return reply({'message': 'no caller'}, 403);
      final body = statusOf(caller);
      return reply(onStatusReply == null ? body : onStatusReply!(body), 200);
    }
    if (r.url.path == '/rest/v1/user_profiles') {
      if (profileStatus >= 400) return reply({'message': 'no'}, profileStatus);
      if (rawProfiles != null) {
        return http.Response(
          rawProfiles!,
          200,
          request: r,
          headers: {'content-type': 'application/json'},
        );
      }
      final wanted = (r.url.queryParameters['id'] ?? '').replaceFirst(
        'eq.',
        '',
      );
      return reply([?profiles[wanted]], 200);
    }
    if (r.url.path == '/functions/v1/delete-user') {
      return reply({'success': deleteStatus == 200}, deleteStatus);
    }
    return reply({}, 404);
  }

  /// 탈퇴 함수의 응답 상태.
  int deleteStatus = 200;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Server server;
  late ProviderContainer container;

  Future<void> signIn(String id) async {
    server.userId = id;
    await testSupabaseClient!.auth.signInWithPassword(
      email: 'a@example.com',
      password: 'x',
    );
  }

  Future<AuthOwner> owner() async {
    await signIn(_a);
    return AuthOwner.capture(container);
  }

  setUp(() {
    server = _Server();
    container = ProviderContainer();
    testSupabaseClient = SupabaseClient(
      'http://localhost:54321',
      'test-anon-key',
      httpClient: MockClient(server.handle),
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
  });

  tearDown(() {
    container.dispose();
    testSupabaseClient = null;
  });

  test(
    'submits both choices to the owner RPC and reads back through the status RPC',
    () async {
      await submitAgreement(await owner());

      final submit = server.requests.where(
        (r) => r.url.path == '/rest/v1/rpc/submit_required_agreement',
      );
      expect(submit, hasLength(1));
      expect(jsonDecode(submit.single.body), {
        'p_terms_accepted': true,
        'p_privacy_accepted': true,
      });
      final readBack = server.requests
          .skipWhile((r) => r != submit.single)
          .skip(1);
      expect(
        readBack.any(
          (r) => r.url.path == '/rest/v1/rpc/get_required_agreement_status',
        ),
        isTrue,
      );
      expect(
        server.requests.any((r) => r.url.path == '/rest/v1/user_agreement'),
        isFalse,
      );
    },
  );

  test('stores the consent of the owner and reads it back', () async {
    final outcome = await submitAgreement(await owner());
    expect(outcome.result, AgreementResult.stored);
    expect(outcome.storedAt, DateTime.parse(_t1));
    expect(outcome.status!.isMemberOf(_a), isTrue);

    expect(server.rows, {
      _a: {'id': _a, 'terms': _t1, 'privacy': _t1},
    });
    expect(server.submits, hasLength(1));
    expect(server.statusReads, hasLength(1));
    expect(
      server.requests.map((r) => r.url.path),
      [
        '/rest/v1/rpc/submit_required_agreement',
        '/rest/v1/rpc/get_required_agreement_status',
      ],
      reason: 'no client time, no legacy table, no other request',
    );
  });

  test('AF-04: does not refresh a valid session', () async {
    final o = await owner();
    final before = server.authRequests;
    await submitAgreement(o);
    expect(server.authRequests, before);
  });

  test('AF-05: keeps the first consent time', () async {
    final o = await owner();
    await submitAgreement(o);
    server.clock = _t2;

    final again = await submitAgreement(o);
    expect(again.result, AgreementResult.stored);
    expect(again.storedAt, DateTime.parse(_t1));
    expect(server.rows[_a], {'id': _a, 'terms': _t1, 'privacy': _t1});
  });

  test(
    'AF-05: a retry after a failed read-back keeps the first consent time',
    () async {
      final o = await owner();
      server.statusReadStatus = 500;
      expect((await submitAgreement(o)).result, AgreementResult.failed);
      server
        ..statusReadStatus = 200
        ..clock = _t2;

      final retry = await submitAgreement(o);
      expect(retry.result, AgreementResult.stored);
      expect(retry.storedAt, DateTime.parse(_t1));
      expect(server.rows[_a]!['terms'], _t1);
    },
  );

  test('nobody is logged in: sends nothing', () async {
    expect(
      (await submitAgreement(AuthOwner.capture(container))).result,
      AgreementResult.accountChanged,
    );
    expect(server.requests, isEmpty);
  });

  test('another account before the write: sends nothing', () async {
    final o = await owner();
    await signIn(_b);

    expect((await submitAgreement(o)).result, AgreementResult.accountChanged);
    expect(server.requests, isEmpty);
  });

  test('A to B to A before the write: sends nothing', () async {
    final o = await owner();
    await signIn(_b);
    await signIn(_a);

    expect((await submitAgreement(o)).result, AgreementResult.accountChanged);
    expect(server.requests, isEmpty);
  });

  test('another account during the write: does not report success', () async {
    final o = await owner();
    server.afterWrite = () => signIn(_b);

    expect((await submitAgreement(o)).result, AgreementResult.accountChanged);
    expect(server.rows.keys, [_a]);
  });

  // 동의를 누른 로그인의 토큰을 요청에 직접 싣는다. SDK 는 보내기 직전에 만료된 토큰을
  // 갱신하지만 직접 실은 토큰은 바꾸지 않는다. 그래서 싣기 전에 갱신한다.
  test(
    'the token of the owner has expired: it is refreshed first and the consent '
    'is stored',
    () async {
      server.tokenLife = const Duration(seconds: -5);
      final o = await owner();
      server.tokenLife = const Duration(hours: 1);

      final outcome = await submitAgreement(o);

      expect(outcome.result, AgreementResult.stored);
      expect(server.submits, hasLength(1));
      expect(_callerOf(server.submits.single), _a);
      expect(_expired(server.submits.single), isFalse);
    },
  );

  test(
    'the token of the owner is inside the expiry margin: it is refreshed first',
    () async {
      server.tokenLife = const Duration(seconds: 10);
      final o = await owner();
      final before = testSupabaseClient!.auth.currentSession!.accessToken;
      server.tokenLife = const Duration(hours: 1);

      final outcome = await submitAgreement(o);

      expect(outcome.result, AgreementResult.stored);
      expect(
        server.submits.single.headers['authorization'],
        isNot('Bearer $before'),
        reason: 'the consent goes out with the refreshed token',
      );
    },
  );

  /// 갱신이 한 번 실패로 끝난 뒤부터(SDK 의 재시도 약 12초가 모두 끝난 뒤) 서버가
  /// 다시 답한다. SDK 는 실패로 끝난 갱신을 인증 이벤트의 오류로 알린다.
  ///
  /// 서버가 계속 답하지 않으면 SDK 가 요청을 보내기 전에 하는 갱신도 실패한다. 그때는
  /// SDK 가 만료된 토큰의 요청을 스스로 막으므로, 이 코드가 막는지 알 수 없다.
  void refreshFailsOnce() {
    var down = true;
    final events = testSupabaseClient!.auth.onAuthStateChange.listen(
      (_) {},
      onError: (Object _) => down = false,
    );
    addTearDown(events.cancel);
    server.onRefresh = () async => down ? 503 : 200;
  }

  test(
    'the token of the owner has expired and cannot be refreshed: nothing is '
    'sent with the expired token',
    () async {
      server.tokenLife = const Duration(seconds: -5);
      final o = await owner();
      server.tokenLife = const Duration(hours: 1);
      refreshFailsOnce();

      final outcome = await submitAgreement(o);

      expect(outcome.result, AgreementResult.failed);
      expect(server.submits, isEmpty);
    },
  );

  // SDK 는 요청을 보내기 직전에 갱신을 한 번 더 기다린다. 직접 실은 토큰은 그 뒤에도
  // 바뀌지 않는다. 기다리는 사이 그 토큰이 만료되면 서버가 거절한다. 그래서 갱신하지
  // 못한 토큰으로는 만료 전이어도 보내지 않는다.
  test(
    'the token of the owner is inside the expiry margin and cannot be '
    'refreshed: nothing is sent',
    () async {
      // 갱신이 실패로 끝난 때에도 만료 전이도록 넉넉히 둔다(여유 30초 안, 재시도는
      // 약 12초).
      server.tokenLife = const Duration(seconds: 25);
      final o = await owner();
      server.tokenLife = const Duration(hours: 1);
      refreshFailsOnce();

      final outcome = await submitAgreement(o);

      expect(outcome.result, AgreementResult.failed);
      expect(server.submits, isEmpty);
      expect(server.rows, isEmpty);
    },
  );

  // SDK 의 여유(30초)보다 조금 더 남은 토큰. SDK 는 이 토큰을 갱신하지 않고 보낸다.
  // 이 코드도 갱신을 시작하지 않는다. 이 코드만 시작한 갱신의 응답이 늦게 오면, 그 사이
  // 로그인한 다른 계정의 세션을 SDK 가 그 응답으로 덮어쓴다.
  test(
    'the token of the owner has a little more life than the SDK margin: no '
    'refresh is started and the consent goes out with that token',
    () async {
      server.tokenLife = const Duration(seconds: 35);
      final o = await owner();
      final before = testSupabaseClient!.auth.currentSession!.accessToken;
      final auth = server.authRequests;
      server.tokenLife = const Duration(hours: 1);

      final outcome = await submitAgreement(o);

      expect(outcome.result, AgreementResult.stored);
      expect(server.authRequests, auth, reason: 'no refresh by this code');
      expect(
        server.submits.single.headers['authorization'],
        'Bearer $before',
      );
    },
  );

  // 서버가 주는 토큰의 수명이 SDK 의 여유(30초)보다 짧으면, 갱신으로 받은 토큰도 SDK 가
  // 보내기 직전에 갱신을 다시 기다린다. 직접 실은 토큰은 그 사이 만료될 수 있다. 그런
  // 토큰으로는 보내지 않는다. 수명은 서버가 갱신 응답에 적은 값(expires_in)으로 본다.
  test(
    'the server gives tokens that live less than the SDK margin: the refreshed '
    'token is not sent',
    () async {
      server.tokenLife = const Duration(seconds: 10);
      final o = await owner();
      final before = testSupabaseClient!.auth.currentSession!.accessToken;
      final auth = server.authRequests;
      server
        ..tokenLife = const Duration(seconds: 12)
        ..declaredLife = 12;

      final outcome = await submitAgreement(o);

      expect(outcome.result, AgreementResult.failed);
      expect(server.authRequests, auth + 1, reason: 'precondition: one refresh');
      expect(
        testSupabaseClient!.auth.currentSession!.accessToken,
        isNot(before),
        reason: 'precondition: the refresh ended without an error',
      );
      expect(server.submits, isEmpty);
      expect(server.rows, isEmpty);
    },
  );

  // 시계가 서버보다 앞선 기기에서는 서버가 방금 준 토큰도 기기의 시계로는 만료가 가깝다.
  // SDK 는 그런 기기에서 요청마다 갱신하고 그 토큰으로 보내며, 서버는 자기 시계로
  // 받아들인다. 그래서 갱신한 토큰의 수명을 기기의 시계로 묻지 않는다. 그렇게 물으면
  // 그 기기에서는 동의를 저장할 수 없다.
  test(
    'the clock of the device runs ahead of the server: the refreshed token '
    'looks close to its end and the consent still goes out with it',
    () async {
      // 기기의 시계로는 10초 남짓 남은 토큰이다. 서버가 적은 수명은 한 시간이다.
      server.tokenLife = const Duration(seconds: 10);
      final o = await owner();
      final before = testSupabaseClient!.auth.currentSession!.accessToken;
      final auth = server.authRequests;
      server.tokenLife = const Duration(seconds: 12);

      final outcome = await submitAgreement(o);

      expect(outcome.result, AgreementResult.stored);
      // 새 토큰도 이 시계로는 만료가 가깝다. 그래서 SDK 는 보내는 요청마다(저장, 저장
      // 뒤의 읽기) 그 직전에 스스로 갱신한다. 이 코드의 갱신은 한 번이다.
      expect(
        server.authRequests,
        auth + 3,
        reason:
            'one refresh by this code, then one by the SDK before each of the '
            'two requests (the save and the read-back)',
      );
      expect(server.statusReads, hasLength(1), reason: 'one read-back');
      expect(_callerOf(server.submits.single), _a);
      expect(
        server.submits.single.headers['authorization'],
        isNot('Bearer $before'),
        reason: 'the consent goes out with a refreshed token',
      );
      expect(server.rows.keys, [_a]);
    },
  );

  // 이 코드는 SDK 의 여유를 숫자로 적어 쓴다(SDK 가 내보내지 않는다). SDK 가 그 값을
  // 2초 이상 바꾸면 이 테스트가 실패한다. 1초 차이는 잡지 못한다.
  // 토큰의 만료 시각은 초 단위로 내림한다. 그래서 여유보다 2초 긴 토큰은 31초 넘게,
  // 1초 짧은 토큰은 29초 이하로 남는다.
  Session token(Duration life) => Session.fromJson({
    'access_token': _jwt(_a, life: life),
    'token_type': 'bearer',
    'user': {
      'id': _a,
      'aud': 'authenticated',
      'role': 'authenticated',
      'app_metadata': <String, dynamic>{},
      'user_metadata': <String, dynamic>{},
      'created_at': '2026-01-01T00:00:00Z',
    },
  })!;

  test('the expiry margin of this code is the margin of the SDK', () {
    expect(
      token(sdkExpiryMargin + const Duration(seconds: 2)).isExpired,
      isFalse,
    );
    expect(
      token(sdkExpiryMargin - const Duration(seconds: 1)).isExpired,
      isTrue,
    );
  });

  // 이 코드가 갱신을 시작하는 기준은 SDK 의 기준과 같다. 더 일찍 시작하면 SDK 가
  // 시작하지 않는 갱신이다. 위 테스트와 같이 2초 이상의 차이를 잡는다.
  test('this code asks for a refresh exactly when the SDK does', () {
    expect(sdkWaitsToRefresh(token(const Duration(seconds: 32))), isFalse);
    expect(sdkWaitsToRefresh(token(const Duration(seconds: 29))), isTrue);
  });

  // 경계. 서버가 적은 수명이 SDK 의 여유와 같으면 SDK 는 받은 직후부터 갱신을 다시
  // 기다린다. 여유보다 1초 길면 보낸다. 토큰의 실제 만료는 한 시간 뒤로 두어, 서버가
  // 적은 수명만 다르게 한다.
  for (final (declared, sent) in [(30, false), (31, true)]) {
    test(
      'the server declares a lifetime of $declared s for the refreshed token: '
      'the consent ${sent ? 'goes out with it' : 'is not sent'}',
      () async {
        server.tokenLife = const Duration(seconds: 10);
        final o = await owner();
        final before = testSupabaseClient!.auth.currentSession!.accessToken;
        final auth = server.authRequests;
        server
          ..tokenLife = const Duration(hours: 1)
          ..declaredLife = declared;

        final outcome = await submitAgreement(o);

        expect(
          server.authRequests,
          auth + 1,
          reason: 'precondition: one refresh',
        );
        expect(
          testSupabaseClient!.auth.currentSession!.accessToken,
          isNot(before),
          reason: 'precondition: the refresh ended without an error',
        );
        expect(
          outcome.result,
          sent ? AgreementResult.stored : AgreementResult.failed,
        );
        expect(server.submits, hasLength(sent ? 1 : 0));
      },
    );
  }

  // 서버가 수명을 적지 않으면 이 코드는 수명을 알 수 없다. 그때는 요청을 막지 않는다.
  test(
    'the server declares no lifetime for the refreshed token: the consent '
    'still goes out with it',
    () async {
      server.tokenLife = const Duration(seconds: 10);
      final o = await owner();
      final before = testSupabaseClient!.auth.currentSession!.accessToken;
      server
        ..tokenLife = const Duration(seconds: 12)
        ..declaredLife = null;

      final outcome = await submitAgreement(o);

      expect(outcome.result, AgreementResult.stored);
      expect(
        server.submits.single.headers['authorization'],
        isNot('Bearer $before'),
      );
    },
  );

  test(
    'B signs in while the expired token of A is refreshed: nothing is sent',
    () async {
      server.tokenLife = const Duration(seconds: -5);
      final o = await owner();
      server
        ..tokenLife = const Duration(hours: 1)
        ..onRefresh = () async {
          await signIn(_b);
          return 503;
        };

      final outcome = await submitAgreement(o);

      expect(outcome.result, AgreementResult.accountChanged);
      expect(server.submits, isEmpty);
      expect(server.rows, isEmpty);
    },
  );

  test(
    'a token with time left is not refreshed',
    () async {
      final o = await owner();
      final before = server.authRequests;

      final outcome = await submitAgreement(o);

      expect(outcome.result, AgreementResult.stored);
      expect(server.authRequests, before);
    },
  );

  test(
    'B signs in while the SDK refreshes the token of A: the consent goes out '
    'with the token of A only',
    () async {
      // A 의 토큰은 SDK 의 만료 여유(30초) 안이다. 이 코드는 그런 토큰을 갱신하지 않고는
      // 싣지 않는다. 운영에서 SDK 만 갱신을 기다리는 일은 두 경우다: 이 코드가 본 직후
      // 토큰이 여유 안으로 들어온 때, 그리고 갱신으로 받은 토큰도 기기의 시계로 여유
      // 안인 때(시계가 서버보다 토큰의 수명 가까이 앞선 기기, [sdkWaitsToRefresh]). 첫
      // 경우를 만들려고 이 코드의 판단만 바꾼다.
      server.tokenLife = const Duration(seconds: 10);
      final o = await owner();
      sdkWaitsToRefresh = (_) => false;
      addTearDown(resetSdkWaitsToRefresh);
      var refreshes = 0;
      server.onRefresh = () async {
        refreshes++;
        // SDK 의 갱신을 기다리는 동안 B 가 로그인하고, A 의 갱신은 일시 오류로 끝난다.
        server.tokenLife = const Duration(hours: 1);
        await signIn(_b);
        return 503;
      };

      final outcome = await submitAgreement(o);

      expect(refreshes, greaterThan(0), reason: 'the SDK waited for a refresh');
      expect(outcome.result, AgreementResult.accountChanged);
      expect(
        server.submits.map(_callerOf),
        [_a],
        reason: 'B did not press agree; the request of A carries the token of A',
      );
      expect(server.rows.containsKey(_b), isFalse);
    },
  );

  test('logout during the read-back: does not report success', () async {
    final o = await owner();
    server.onStatusReply = (body) {
      testSupabaseClient!.auth.signOut(scope: SignOutScope.local);
      return body;
    };
    expect((await submitAgreement(o)).result, AgreementResult.accountChanged);
  });

  final failures = <String, void Function(_Server s)>{
    'the submit is rejected': (s) => s.submitStatus = 403,
    'the submit is answered but not stored': (s) => s.dropSubmits = true,
    'the read-back fails': (s) => s.statusReadStatus = 500,
    'the read-back is refused': (s) => s
      ..statusReadStatus = 403
      ..statusReadError = {
        'code': '42501',
        'message': 'REQUIRED_AGREEMENT_ACCOUNT_INACTIVE',
      },
    'the read-back shows another account': (s) =>
        s.onStatusReply = (body) => {...body, 'user_id': _b},
    'the read-back has no terms': (s) =>
        s.onStatusReply = (body) => {...body, 'terms': null},
    'the read-back has no privacy': (s) =>
        s.onStatusReply = (body) => {...body, 'privacy': null},
    'the read-back has other terms': (s) =>
        s.onStatusReply = (body) => {...body, 'terms': _t2},
    'the read-back has another privacy': (s) =>
        s.onStatusReply = (body) => {...body, 'privacy': _t2},
    'the read-back is not agreed': (s) => s.onStatusReply = (body) => {
      ...body,
      'agreed': false,
      'privacy': null,
    },
    'the read-back time has no zone': (s) => s.onStatusReply = (body) => {
      ...body,
      'terms': '2026-12-01T03:00:00',
    },
    'the read-back time is not a time': (s) =>
        s.onStatusReply = (body) => {...body, 'terms': 'yesterday'},
    'the read-back agreed is a string': (s) =>
        s.onStatusReply = (body) => {...body, 'agreed': 'true'},
    'the read-back is a list': (s) => s.onStatusReply = (body) => [body],
    'the read-back has no user': (s) =>
        s.onStatusReply = (body) => {...body}..remove('user_id'),
    'the submit shows another account': (s) =>
        s.onSubmitReply = (body) => {...body, 'user_id': _b},
    'the submit shows no terms': (s) =>
        s.onSubmitReply = (body) => {...body, 'terms': null},
    'the submit shows other times': (s) =>
        s.onSubmitReply = (body) => {...body, 'terms': _t2, 'privacy': _t2},
    'the submit is not agreed': (s) => s.onSubmitReply = (body) => {
      ...body,
      'agreed': false,
      'terms': null,
      'privacy': null,
    },
    'the submit is a list': (s) => s.onSubmitReply = (body) => [body],
  };
  for (final MapEntry(key: name, value: arrange) in failures.entries) {
    test('fails when $name', () async {
      final o = await owner();
      arrange(server);
      final outcome = await submitAgreement(o);
      expect(outcome.result, AgreementResult.failed);
      expect(outcome.status, isNull);
      expect(outcome.storedAt, isNull);
    });
  }

  test(
    'another account during the write: does not read anything back',
    () async {
      final o = await owner();
      server.afterWrite = () => signIn(_b);
      await submitAgreement(o);

      expect(server.statusReads, isEmpty);
    },
  );

  test('an empty submit answer is a failure', () async {
    final o = await owner();
    server
      ..dropSubmits = true
      ..onSubmitReply = (_) => null;
    expect((await submitAgreement(o)).result, AgreementResult.failed);
  });

  for (final (name, fail) in [
    (
      'a transport error',
      (Uri u) async => throw http.ClientException('connection closed', u),
    ),
    (
      'an error in the body stream',
      (Uri u) async => http.StreamedResponse(
        Stream<List<int>>.error(http.ClientException('connection reset', u)),
        200,
        headers: {'content-type': 'application/json'},
      ),
    ),
  ]) {
    test(
      'AF-12: $name of the read-back does not put the account id in the log',
      () async {
        final o = await owner();
        final inner = testSupabaseClient!;
        testSupabaseClient = null;
        final client = SupabaseClient(
          'http://localhost:54321',
          'test-anon-key',
          httpClient: RetryHttpClient(
            _Fake((r) async {
              if (r.url.path.contains('get_required_agreement_status')) {
                return fail(r.url);
              }
              final full = await server.handle(
                http.Request(r.method, r.url)
                  ..headers.addAll(r.headers)
                  ..bodyBytes = await r.finalize().toBytes(),
              );
              return http.StreamedResponse(
                Stream.value(full.bodyBytes),
                full.statusCode,
                request: r,
                headers: full.headers,
              );
            }),
          ),
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        );
        testSupabaseClient = client;
        addTearDown(inner.dispose);
        final lines = <String>[];
        await runZoned(
          () async {
            await client.auth.signInWithPassword(
              email: 'a@example.com',
              password: 'x',
            );
            expect(
              (await submitAgreement(AuthOwner.capture(container))).result,
              AgreementResult.failed,
            );
          },
          zoneSpecification: ZoneSpecification(
            print: (_, _, _, l) => lines.add(l),
          ),
        );

        expect(o.userId, _a);
        expect(lines, isNotEmpty);
        expect(lines.where((l) => l.contains(_a)), isEmpty);
      },
    );
  }

  group('readRequiredAgreementStatus', () {
    test('an agreed owner is a confirmed member', () async {
      final o = await owner();
      server.rows[_a] = {'id': _a, 'terms': _t1, 'privacy': _t2};

      final read = await readRequiredAgreementStatus(o);
      expect(read.read, AgreementStatusRead.ok);
      expect(read.status!.isMemberOf(_a), isTrue);
      expect(read.status!.terms, DateTime.parse(_t1));
      expect(read.status!.privacy, DateTime.parse(_t2));
      expect(server.submits, isEmpty, reason: 'reading never submits');
    });

    test('a new account reads false and nulls, and is not a member', () async {
      final read = await readRequiredAgreementStatus(await owner());
      expect(read.read, AgreementStatusRead.ok);
      expect(read.status!.agreed, isFalse);
      expect(read.status!.terms, isNull);
      expect(read.status!.isMemberOf(_a), isFalse);
    });

    test('a partial consent stays a pending member', () async {
      final o = await owner();
      server.rows[_a] = {'id': _a, 'terms': _t1, 'privacy': null};

      final read = await readRequiredAgreementStatus(o);
      expect(read.read, AgreementStatusRead.ok);
      expect(read.status!.terms, DateTime.parse(_t1));
      expect(read.status!.isMemberOf(_a), isFalse);
    });

    final malformed = <String, Object? Function(Map<String, dynamic>)>{
      'another account': (b) => {...b, 'user_id': _b},
      'agreed without times': (b) => {...b, 'agreed': true},
      'not agreed with both times': (b) => {
        ...b,
        'terms': _t1,
        'privacy': _t1,
      },
      'a time without a zone': (b) => {
        ...b,
        'terms': '2026-12-01 03:00:00',
      },
      'a number as a time': (b) => {...b, 'terms': 1764558000},
      'no agreed field': (b) => {...b}..remove('agreed'),
      'not agreed without the terms field': (b) => {...b}..remove('terms'),
      'not agreed without the privacy field': (b) => {...b}..remove('privacy'),
      'month 13': (b) => {
        ...b,
        'agreed': true,
        'terms': '2026-13-01T03:00:00+00:00',
        'privacy': _t1,
      },
      'day 31 of a 30-day month': (b) => {
        ...b,
        'agreed': true,
        'terms': _t1,
        'privacy': '2026-11-31T03:00:00+00:00',
      },
      'hour 24': (b) => {
        ...b,
        'agreed': true,
        'terms': '2026-12-01T24:00:00+00:00',
        'privacy': _t1,
      },
      'minute 60': (b) => {
        ...b,
        'agreed': true,
        'terms': '2026-12-01T03:60:00+00:00',
        'privacy': _t1,
      },
      'a zone of 25 hours': (b) => {
        ...b,
        'agreed': true,
        'terms': '2026-12-01T03:00:00+25:00',
        'privacy': _t1,
      },
      'a zone minute of 60': (b) => {
        ...b,
        'agreed': true,
        'terms': '2026-12-01T03:00:00+09:60',
        'privacy': _t1,
      },
      'null': (_) => null,
      'a list': (b) => [b],
    };
    for (final MapEntry(key: name, value: reply) in malformed.entries) {
      test('$name is a failure', () async {
        final o = await owner();
        server.onStatusReply = reply;
        final read = await readRequiredAgreementStatus(o);
        expect(read.read, AgreementStatusRead.failed);
        expect(read.status, isNull);
      });
    }

    for (final (text, moment) in [
      ('2028-02-29T23:59:59.123456+09:00', DateTime.utc(2028, 2, 29, 14, 59, 59, 123, 456)),
      ('2026-12-01 03:00:00+00', DateTime.utc(2026, 12, 1, 3)),
      ('2026-12-01T03:00:00Z', DateTime.utc(2026, 12, 1, 3)),
    ]) {
      test('the stored time $text is read as that moment', () async {
        final o = await owner();
        server.onStatusReply = (body) => {
          ...body,
          'agreed': true,
          'terms': text,
          'privacy': text,
        };
        final read = await readRequiredAgreementStatus(o);
        expect(read.read, AgreementStatusRead.ok);
        expect(read.status!.terms!.isAtSameMomentAs(moment), isTrue);
      });
    }

    for (final message in [
      'REQUIRED_AGREEMENT_AUTH_REQUIRED',
      'REQUIRED_AGREEMENT_ACCOUNT_INACTIVE',
    ]) {
      test('the server refuses the caller with $message: refused', () async {
        final o = await owner();
        server
          ..statusReadStatus = 403
          ..statusReadError = {
            'code': '42501',
            'details': null,
            'hint': null,
            'message': message,
          };
        final read = await readRequiredAgreementStatus(o);
        expect(read.read, AgreementStatusRead.refused);
        expect(read.status, isNull);
      });
    }

    for (final (name, status, body) in [
      (
        'another 42501 error',
        403,
        {
          'code': '42501',
          'message': 'permission denied for function get_required_agreement_status',
        },
      ),
      (
        'the refusal message under another SQLSTATE',
        400,
        {'code': 'P0001', 'message': 'REQUIRED_AGREEMENT_ACCOUNT_INACTIVE'},
      ),
      (
        'a request to try again',
        409,
        {'code': '40001', 'message': 'REQUIRED_AGREEMENT_RETRY'},
      ),
      ('a server error', 500, {'message': 'no'}),
    ]) {
      test('$name is a failure, not a refusal', () async {
        final o = await owner();
        server
          ..statusReadStatus = status
          ..statusReadError = body;
        final read = await readRequiredAgreementStatus(o);
        expect(read.read, AgreementStatusRead.failed);
        expect(read.status, isNull);
      });
    }

    test('a logout during the read: account changed', () async {
      final o = await owner();
      server.onStatusReply = (body) {
        testSupabaseClient!.auth.signOut(scope: SignOutScope.local);
        return body;
      };
      final read = await readRequiredAgreementStatus(o);
      expect(read.read, AgreementStatusRead.accountChanged);
    });

    test('nobody is logged in: sends nothing', () async {
      final read = await readRequiredAgreementStatus(
        AuthOwner.capture(container),
      );
      expect(read.read, AgreementStatusRead.accountChanged);
      expect(server.requests, isEmpty);
    });
  });

  group('deleteOwnAccount', () {
    List<http.Request> deletes() => [
      for (final r in server.requests)
        if (r.url.path == '/functions/v1/delete-user') r,
    ];

    test('sends the owner id to delete-user once and succeeds on 200', () async {
      expect(await deleteOwnAccount(await owner()), isTrue);
      expect(deletes(), hasLength(1));
      expect(jsonDecode(deletes().single.body), {'userId': _a});
    });

    test('fails on a server error and does not send again', () async {
      final o = await owner();
      server.deleteStatus = 500;
      expect(await deleteOwnAccount(o), isFalse);
      expect(deletes(), hasLength(1));
    });

    test('another account before the request: sends nothing', () async {
      final o = await owner();
      await signIn(_b);
      expect(await deleteOwnAccount(o), isFalse);
      expect(deletes(), isEmpty);
    });

    test('nobody is logged in: sends nothing', () async {
      expect(
        await deleteOwnAccount(AuthOwner.capture(container)),
        isFalse,
      );
      expect(deletes(), isEmpty);
    });

    // 탈퇴 요청에도 확인을 누른 로그인의 토큰을 직접 싣는다. SDK 에 맡기면, 토큰이
    // SDK 의 만료 여유 안일 때 SDK 가 갱신을 기다린 뒤에 고른 토큰으로 나간다. 갱신이
    // 일시 오류로 끝나고 그 사이 다른 계정이 로그인했으면 그 계정의 토큰이고, 갱신이
    // 거절돼 로그인이 끝났으면 공개 키다.
    test(
      'B signs in while the SDK refreshes the token of A: the delete request '
      'goes out with the token of A only',
      () async {
        // 이 코드는 SDK 의 만료 여유(30초) 안의 토큰을 갱신하지 않고는 싣지 않는다.
        // SDK 만 갱신을 기다리는 상태를 만들려고 이 코드의 판단만 바꾼다.
        server.tokenLife = const Duration(seconds: 10);
        final o = await owner();
        sdkWaitsToRefresh = (_) => false;
        addTearDown(resetSdkWaitsToRefresh);
        var refreshes = 0;
        server.onRefresh = () async {
          refreshes++;
          server.tokenLife = const Duration(hours: 1);
          await signIn(_b);
          return 503;
        };

        expect(await deleteOwnAccount(o), isFalse);

        expect(refreshes, greaterThan(0), reason: 'the SDK waited for a refresh');
        expect(
          deletes().map(_callerOf),
          [_a],
          reason: 'B did not confirm; the request of A carries the token of A',
        );
        expect(jsonDecode(deletes().single.body), {'userId': _a});
      },
    );

    test(
      'the SDK refreshes the token of A and the refresh is refused: the '
      'delete request still carries the token of A',
      () async {
        server.tokenLife = const Duration(seconds: 10);
        final o = await owner();
        sdkWaitsToRefresh = (_) => false;
        addTearDown(resetSdkWaitsToRefresh);
        // SDK 는 거절된 갱신 뒤에 세션을 지운다. SDK 에 맡긴 요청은 공개 키로 나간다.
        server.onRefresh = () async => 400;

        expect(await deleteOwnAccount(o), isFalse);

        expect(deletes().map(_callerOf), [_a]);
      },
    );

    test(
      'the token of the owner is inside the expiry margin: it is refreshed '
      'first and the delete request carries the new token',
      () async {
        server.tokenLife = const Duration(seconds: 10);
        final o = await owner();
        final before = testSupabaseClient!.auth.currentSession!.accessToken;
        final auth = server.authRequests;
        server.tokenLife = const Duration(hours: 1);

        expect(await deleteOwnAccount(o), isTrue);

        expect(server.authRequests, auth + 1, reason: 'one refresh');
        final sent = deletes().single.headers['authorization'];
        expect(sent, isNot('Bearer $before'));
        expect(
          sent,
          'Bearer ${testSupabaseClient!.auth.currentSession!.accessToken}',
        );
      },
    );

    test(
      'the token of the owner is inside the expiry margin and cannot be '
      'refreshed: nothing is sent',
      () async {
        server.tokenLife = const Duration(seconds: 25);
        final o = await owner();
        server.tokenLife = const Duration(hours: 1);
        refreshFailsOnce();

        expect(await deleteOwnAccount(o), isFalse);

        expect(deletes(), isEmpty);
      },
    );

    test(
      'B signs in while this code refreshes the token of A: nothing is sent',
      () async {
        server.tokenLife = const Duration(seconds: 10);
        final o = await owner();
        server.onRefresh = () async {
          server.tokenLife = const Duration(hours: 1);
          server.onRefresh = null;
          await signIn(_b);
          return 200;
        };

        expect(await deleteOwnAccount(o), isFalse);

        expect(deletes(), isEmpty);
      },
    );
  });

  group('readAccountStanding', () {
    test('reads only the id and deleted_at of the owner', () async {
      final o = await owner();
      server.profiles[_a] = {'id': _a, 'deleted_at': null};

      expect(await readAccountStanding(o), AccountStandingRead.active);
      final read = server.requests.single;
      expect(read.url.queryParameters['select'], 'id,deleted_at');
      expect(read.url.queryParameters['id'], 'eq.$_a');
    });

    test('a withdrawn account is withdrawn', () async {
      final o = await owner();
      server.profiles[_a] = {'id': _a, 'deleted_at': '2026-01-01T00:00:00Z'};
      expect(await readAccountStanding(o), AccountStandingRead.withdrawn);
    });

    test('no profile row yet is active', () async {
      expect(
        await readAccountStanding(await owner()),
        AccountStandingRead.active,
      );
    });

    for (final (name, raw) in [
      ('another account', '[{"id":"$_b","deleted_at":null}]'),
      ('two rows', '[{"id":"$_a"},{"id":"$_a"}]'),
      ('not a list', '{}'),
      ('malformed', '{not json'),
    ]) {
      test('$name is a failure', () async {
        final o = await owner();
        server.rawProfiles = raw;
        expect(await readAccountStanding(o), AccountStandingRead.failed);
      });
    }

    test('a server error is a failure', () async {
      final o = await owner();
      server.profileStatus = 500;
      expect(await readAccountStanding(o), AccountStandingRead.failed);
    });
  });
}

class _Fake extends http.BaseClient {
  _Fake(this.reply);

  final Future<http.StreamedResponse> Function(http.BaseRequest) reply;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      reply(request);
}
