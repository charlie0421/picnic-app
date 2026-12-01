// PICNIC-3353: 약관 동의는 저장한 값을 다시 읽어 확인한 뒤에만 성공이다.
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:picnic_lib/presentation/providers/user_info_provider.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _a = '00000000-0000-4000-8000-00000000000a';
const _b = '00000000-0000-4000-8000-00000000000b';
const _now = '2026-12-01T03:00:00+00:00';

Map<String, dynamic> _row({
  String id = _a,
  String? terms = _now,
  String? privacy = _now,
}) => {'id': id, 'terms': terms, 'privacy': privacy};

String _jwt(String id) {
  String part(Object o) =>
      base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  final exp =
      DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/
      1000;
  return '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
      '${part({'sub': id, 'aud': 'authenticated', 'role': 'authenticated', 'exp': exp})}.s';
}

class _Server {
  /// 쓰기의 응답. upsert().select() 가 돌려주는 행들.
  List<Map<String, dynamic>> written = [_row()];

  /// 다시 읽었을 때의 응답. null 이면 행이 없다.
  Map<String, dynamic>? stored = _row();
  int writeStatus = 201;
  int readStatus = 200;
  String userId = _a;

  /// 쓰기가 서버에 닿은 직후에 실행한다.
  Future<void> Function()? onWrite;
  final List<http.Request> requests = [];

  List<http.Request> get writes =>
      requests.where((r) => r.method != 'GET').toList();
  List<http.Request> get reads =>
      requests.where((r) => r.method == 'GET').toList();

  Future<http.Response> handle(http.Request r) async {
    final json = {'content-type': 'application/json'};
    if (r.url.path.contains('/auth/v1/token')) {
      return http.Response(
        jsonEncode({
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
        }),
        200,
        request: r,
        headers: json,
      );
    }
    if (!r.url.path.endsWith('/rest/v1/user_agreement')) {
      return http.Response('{}', 404, request: r, headers: json);
    }
    requests.add(r);
    if (r.method != 'GET') {
      if (writeStatus >= 400) {
        return http.Response(
          '{"message":"no"}',
          writeStatus,
          request: r,
          headers: json,
        );
      }
      await onWrite?.call();
      return http.Response(
        jsonEncode(written),
        writeStatus,
        request: r,
        headers: json,
      );
    }
    if (readStatus >= 400) {
      return http.Response(
        '{"message":"no"}',
        readStatus,
        request: r,
        headers: json,
      );
    }
    // PostgREST 와 같게: 요청한 사용자의 행만 준다.
    final match =
        stored != null && r.url.queryParameters['id'] == 'eq.${stored!['id']}';
    final rows = match ? [stored!] : <Map<String, dynamic>>[];
    if ((r.headers['Accept'] ?? r.headers['accept'] ?? '').contains(
      'vnd.pgrst.object',
    )) {
      return rows.isEmpty
          ? http.Response(
              '{"code":"PGRST116","details":"The result contains 0 rows","message":"0 rows"}',
              406,
              request: r,
              headers: json,
            )
          : http.Response(
              jsonEncode(rows.first),
              200,
              request: r,
              headers: json,
            );
    }
    return http.Response(jsonEncode(rows), 200, request: r, headers: json);
  }
}

void main() {
  late _Server server;

  Future<bool> run({bool login = true}) async {
    if (login) {
      await testSupabaseClient!.auth.signInWithPassword(
        email: 'a@example.com',
        password: 'x',
      );
    }
    final container = ProviderContainer();
    addTearDown(container.dispose);
    return container.read(setAgreementProvider.future);
  }

  setUp(() {
    server = _Server();
    testSupabaseClient = SupabaseClient(
      'http://localhost:54321',
      'test-anon-key',
      httpClient: MockClient(server.handle),
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
  });

  tearDown(() => testSupabaseClient = null);

  test('succeeds when the row read back is the row that was written', () async {
    expect(await run(), isTrue);

    expect(server.writes, hasLength(1));
    expect((jsonDecode(server.writes.single.body) as Map)['id'], _a);
    expect(server.reads, hasLength(1));
    expect(server.reads.single.url.queryParameters['id'], 'eq.$_a');
  });

  test('fails when nobody is logged in and sends nothing', () async {
    expect(await run(login: false), isFalse);
    expect(server.requests, isEmpty);
  });

  test('fails when the write is rejected', () async {
    server.writeStatus = 403;
    expect(await run(), isFalse);
  });

  test('fails when the write returns no row', () async {
    server.written = [];
    expect(await run(), isFalse);
  });

  test('fails when the row is not there on read-back', () async {
    server.stored = null;
    expect(await run(), isFalse);
  });

  test('fails when the read-back fails', () async {
    server.readStatus = 500;
    expect(await run(), isFalse);
  });

  test('fails when the read-back shows an older consent', () async {
    server.stored = _row(
      terms: '2024-01-01T00:00:00+00:00',
      privacy: '2024-01-01T00:00:00+00:00',
    );
    expect(await run(), isFalse);
  });

  for (final (name, row) in [
    ('terms', _row(terms: null)),
    ('privacy', _row(privacy: null)),
  ]) {
    test('fails when $name is missing', () async {
      server
        ..written = [row]
        ..stored = row;
      expect(await run(), isFalse);
    });
  }

  test('fails when another account is active after the write', () async {
    server.onWrite = () async {
      server.userId = _b;
      await testSupabaseClient!.auth.signInWithPassword(
        email: 'b@example.com',
        password: 'x',
      );
    };
    expect(await run(), isFalse);
    expect((jsonDecode(server.writes.single.body) as Map)['id'], _a);
  });
}
