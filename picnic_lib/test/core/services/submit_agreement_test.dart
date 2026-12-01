// PICNIC-3353: 약관 동의는 저장한 값을 다시 읽어 확인한 뒤에만 성공이다.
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

String _jwt(String id) {
  String part(Object o) =>
      base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  final exp =
      DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/
      1000;
  return '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
      '${part({'sub': id, 'aud': 'authenticated', 'role': 'authenticated', 'exp': exp})}.s';
}

/// PostgREST 의 `user_agreement`. 쓰기 요청의 본문과 Prefer 로 행을 만든다.
class _Server {
  final Map<String, Map<String, dynamic>> rows = {};
  String clock = _t1;
  String userId = _a;
  int writeStatus = 201;
  int readStatus = 200;
  int authRequests = 0;

  /// 쓰기를 저장하지 않는다(응답은 저장한 것처럼 온다).
  bool dropWrites = false;

  /// 쓰기의 응답을 바꾼다.
  List<Map<String, dynamic>> Function(List<Map<String, dynamic>>)?
  onRepresentation;

  /// 조회의 응답을 바꾼다.
  Map<String, dynamic>? Function(Map<String, dynamic>?)? onRead;
  Future<void> Function()? afterWrite;
  final List<http.Request> requests = [];

  List<http.Request> get writes =>
      requests.where((r) => r.method != 'GET').toList();
  List<http.Request> get reads =>
      requests.where((r) => r.method == 'GET').toList();

  String? _stamp(Object? v) => v == 'now' ? clock : v as String?;

  Future<http.Response> handle(http.Request r) async {
    http.Response reply(Object? body, int status) => http.Response(
      jsonEncode(body),
      status,
      request: r,
      headers: {'content-type': 'application/json'},
    );
    if (r.url.path.contains('/auth/v1/')) {
      authRequests++;
      return reply({
        'access_token': _jwt(userId),
        'token_type': 'bearer',
        'expires_in': 3600,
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
    if (!r.url.path.endsWith('/rest/v1/user_agreement')) return reply({}, 404);
    requests.add(r);
    if (r.method != 'GET') {
      if (writeStatus >= 400) return reply({'message': 'no'}, writeStatus);
      final body = (jsonDecode(r.body) as Map).cast<String, dynamic>();
      final id = body['id'] as String;
      final prefer = r.headers['Prefer'] ?? r.headers['prefer'] ?? '';
      var shown = <Map<String, dynamic>>[];
      if (!rows.containsKey(id) ||
          prefer.contains('resolution=merge-duplicates')) {
        final row = {
          'id': id,
          'terms': _stamp(body['terms']),
          'privacy': _stamp(body['privacy']),
        };
        if (!dropWrites) rows[id] = row;
        shown = [row];
      } else if (!prefer.contains('resolution=ignore-duplicates')) {
        return reply({'code': '23505', 'message': 'duplicate key'}, 409);
      }
      await afterWrite?.call();
      return reply(onRepresentation?.call(shown) ?? shown, writeStatus);
    }
    if (readStatus >= 400) return reply({'message': 'no'}, readStatus);
    final wanted = (r.url.queryParameters['id'] ?? '').replaceFirst('eq.', '');
    final row = onRead == null ? rows[wanted] : onRead!(rows[wanted]);
    return reply([?row], 200);
  }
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

  test('stores the consent of the owner and reads it back', () async {
    final outcome = await submitAgreement(await owner());
    expect(outcome.result, AgreementResult.stored);
    expect(outcome.storedAt, DateTime.parse(_t1));

    expect(server.rows, {
      _a: {'id': _a, 'terms': _t1, 'privacy': _t1},
    });
    expect(jsonDecode(server.writes.single.body), {
      'id': _a,
      'terms': 'now',
      'privacy': 'now',
    });
    expect(server.reads.single.url.queryParameters['id'], 'eq.$_a');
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

    expect((await submitAgreement(o)).result, AgreementResult.alreadyAgreed);
    expect(server.rows[_a], {'id': _a, 'terms': _t1, 'privacy': _t1});
  });

  test(
    'AF-05: a retry after a failed read-back keeps the first consent time',
    () async {
      final o = await owner();
      server.readStatus = 500;
      expect((await submitAgreement(o)).result, AgreementResult.failed);
      server
        ..readStatus = 200
        ..clock = _t2;

      expect((await submitAgreement(o)).result, AgreementResult.alreadyAgreed);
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

  test('logout during the read-back: does not report success', () async {
    final o = await owner();
    server.onRead = (row) {
      testSupabaseClient!.auth.signOut(scope: SignOutScope.local);
      return row;
    };
    expect((await submitAgreement(o)).result, AgreementResult.accountChanged);
  });

  final failures = <String, void Function(_Server s)>{
    'the write is rejected': (s) => s.writeStatus = 403,
    'the write is answered but not stored': (s) => s.dropWrites = true,
    'the read-back fails': (s) => s.readStatus = 500,
    'the read-back shows another account': (s) =>
        s.onRead = (row) => {...?row, 'id': _b},
    'the read-back has no terms': (s) =>
        s.onRead = (row) => {...?row, 'terms': null},
    'the read-back has no privacy': (s) =>
        s.onRead = (row) => {...?row, 'privacy': null},
    'the read-back has other terms': (s) =>
        s.onRead = (row) => {...?row, 'terms': _t2},
    'the read-back has another privacy': (s) =>
        s.onRead = (row) => {...?row, 'privacy': _t2},
    'the write shows another account': (s) => s.onRepresentation = (rows) => [
      {...rows.single, 'id': _b},
    ],
    'the write shows no terms': (s) => s.onRepresentation = (rows) => [
      {...rows.single, 'terms': null},
    ],
    'the write shows two rows': (s) =>
        s.onRepresentation = (rows) => [rows.single, rows.single],
  };
  for (final MapEntry(key: name, value: arrange) in failures.entries) {
    test('fails when $name', () async {
      final o = await owner();
      arrange(server);
      expect((await submitAgreement(o)).result, AgreementResult.failed);
    });
  }

  test('fails when neither the write nor the read-back has privacy', () async {
    final o = await owner();
    server
      ..onRepresentation = ((rows) => [
        {...rows.single, 'privacy': null},
      ])
      ..onRead = (row) => {...?row, 'privacy': null};
    expect((await submitAgreement(o)).result, AgreementResult.failed);
  });

  test('fails when neither the write nor the read-back has terms', () async {
    final o = await owner();
    server
      ..onRepresentation = ((rows) => [
        {...rows.single, 'terms': null},
      ])
      ..onRead = (row) => {...?row, 'terms': null};
    expect((await submitAgreement(o)).result, AgreementResult.failed);
  });

  test(
    'another account during the write: does not read anything back',
    () async {
      final o = await owner();
      server.afterWrite = () => signIn(_b);
      await submitAgreement(o);

      expect(server.reads, isEmpty);
    },
  );

  test('nothing written and nothing stored is a failure', () async {
    final o = await owner();
    server
      ..dropWrites = true
      ..onRepresentation = (_) => [];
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
              if (r.url.path.contains('user_agreement') && r.method == 'GET') {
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
}

class _Fake extends http.BaseClient {
  _Fake(this.reply);

  final Future<http.StreamedResponse> Function(http.BaseRequest) reply;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      reply(request);
}
