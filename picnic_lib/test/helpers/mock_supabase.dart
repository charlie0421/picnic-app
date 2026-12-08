import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:picnic_lib/supabase_options.dart';

/// 테스트용 가짜 JWT 생성
String _createFakeJwt(String userId, {String? sessionId}) {
  String base64UrlEncode(String input) {
    return base64Url.encode(utf8.encode(input)).replaceAll('=', '');
  }
  final header = base64UrlEncode(jsonEncode({'alg': 'HS256', 'typ': 'JWT'}));
  final payload = base64UrlEncode(jsonEncode({
    'sub': userId,
    'session_id': ?sessionId,
    'email': 'test@test.com',
    'aud': 'authenticated',
    'role': 'authenticated',
    'exp': (DateTime.now().add(mockTokenLife).millisecondsSinceEpoch / 1000).floor(),
    'iat': (DateTime.now().millisecondsSinceEpoch / 1000).floor(),
  }));
  final signature = base64UrlEncode('fake-signature');
  return '$header.$payload.$signature';
}

/// 로그인과 토큰 갱신 응답으로 주는 접근 토큰의 수명. 만료가 가까운 토큰을 만들 때
/// 바꾼다.
Duration mockTokenLife = const Duration(hours: 1);

/// 로그인과 토큰 갱신 응답에 서버가 적는 수명(초, `expires_in`). null 이면 적지 않는다.
/// 실제 서버는 토큰의 수명을 적는다. [mockTokenLife] 만 짧게 하면 발급된 지 오래된
/// 토큰이거나, 시계가 서버보다 앞선 기기가 보는 새 토큰이다.
int? mockDeclaredTokenLife = 3600;

/// 토큰 갱신 요청에 응답하기 전에 실행된다. 400 이상을 돌려주면 그 상태 코드의 오류로
/// 끝내고, 아니면 새 토큰으로 답한다.
Future<int> Function()? onMockTokenRefresh;

/// REST 요청마다 표(또는 `rpc/함수`) 이름, 요청 토큰의 계정, Authorization 값을
/// 적는다. 요청이 어느 로그인의 어느 토큰으로 나갔는지 단언할 때 쓴다. 로그인하지 않은
/// 요청의 계정은 null 이다.
final List<({String table, String? userId, String? authorization})>
capturedMockRequestUsers = [];

/// 마지막 setup 이후 mock 클라이언트가 받은 요청 URI 기록.
///
/// 이 하네스는 `.eq()` 필터를 무시하고 테이블 픽스처 전체를 돌려주므로,
/// "쿼리가 사용자로 스코핑되는가" 같은 보안 속성은 응답만으로는 테스트할 수
/// 없다. 그런 속성은 여기 기록된 URI 의 쿼리 파라미터
/// (예: `user_id=eq.<uid>`) 를 단언해서 와이어 레벨로 고정한다.
final List<Uri> capturedMockRequests = [];

/// [capturedMockRequests] 중 쓰기(POST·PATCH·PUT·DELETE)만. 저장이 실제로
/// 요청됐는지(또는 요청되지 않았는지)를 단언할 때 쓴다.
final List<http.Request> capturedMockWrites = [];

/// 함수 키별 상태코드 **큐**. 호출마다 앞에서 하나씩 소비하고, 비면
/// [setupMockSupabase] 의 functionStatusCodes(고정값) → 200 순으로 폴백한다.
///
/// "첫 호출은 401, 재시도는 200" 같은 순서 의존 시나리오(예: 만료 토큰
/// auth 복구)를 결정론적으로 만들 때 쓴다.
final Map<String, List<int>> functionStatusQueues = {};

/// 테이블별 REST 응답 지연. 위젯 테스트의 fake async 위에서 돌기 때문에
/// `tester.pump(delay)` 로 시간을 흘려보내기 전까지 응답이 오지 않는다.
///
/// "서버가 느릴 때 사용자가 그 사이에 또 탭한다" 같은 경쟁 시나리오를
/// 결정론적으로 만들 때 쓴다 (예: 투표 다이얼로그 다회 표출, PICNIC-2655).
/// [setupMockSupabase] 와 [tearDownMockSupabase] 가 비운다.
final Map<String, Duration> tableResponseDelays = {};

/// 테이블 요청을 하나씩 붙잡는다. 몇 번째 요청인지(0부터)를 받아, 끝나면 응답한다.
/// 돌려준 값이 400 이상이면 그 상태의 오류로 응답한다.
final Map<String, Future<int?> Function(int index)> tableGates = {};

/// Edge Function 요청을 붙잡는다. 함수 이름별로, 돌려준 Future 가 끝나면 응답한다.
final Map<String, Future<void> Function()> functionGates = {};
final Map<String, int> _tableGateCounts = {};

/// 테이블별 REST 응답 본문을 그대로(200) 돌려준다. 깨진 본문·빈 본문을 만들 때 쓴다.
/// `'POST:user_agreement'` 처럼 요청 방법을 붙인 키가 먼저다.
final Map<String, String> rawTableBodies = {};

/// 테이블·RPC 요청에 오류 응답(상태와 본문)을 그대로 돌려준다. 서버가 SQLSTATE 와 고정
/// 문구로 거절하는 경우를 만들 때 쓴다. `'POST:user_agreement'` 처럼 요청 방법을 붙인
/// 키가 먼저다.
final Map<String, ({int status, String body})> rawTableErrors = {};

/// 새 로그인마다 커진다. 토큰 갱신은 같은 세션 ID 를 유지한다(Supabase 와 같다).
int _signIns = 0;

/// 값이 있으면 로그인 응답의 사용자를 이 값으로 바꾼다(다른 계정의 로그인).
String? nextSignInUserId;

/// 필수 동의 RPC 의 표 이름(`rpc/<함수>`). 지연·게이트·상태 코드·원본 본문을 이
/// 키로 정한다 (PICNIC-3353).
const agreementStatusRpcKey = 'rpc/get_required_agreement_status';
const submitAgreementRpcKey = 'rpc/submit_required_agreement';

/// 서버가 저장한 필수 동의. 계정 ID → `{terms, privacy}`.
///
/// 비어 있으면 상태 RPC 는 프로필 픽스처의 `user_agreement` 를 따른다(예전
/// 테스트의 동의 기록). 저장 RPC 는 처음 저장한 시각을 바꾸지 않는다. 저장 시각은
/// `user_agreement` 픽스처에 그 계정의 행이 있으면 그 값, 없으면 지금이다.
final Map<String, Map<String, String?>> mockRequiredAgreements = {};

/// 요청의 Bearer 토큰의 `sub`. 로그인하지 않은 요청은 null.
String? _requestUserId(http.Request request) {
  final auth = request.headers['Authorization'] ?? request.headers['authorization'];
  if (auth == null || !auth.startsWith('Bearer ')) return null;
  final parts = auth.substring(7).split('.');
  if (parts.length != 3) return null;
  try {
    final payload = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    );
    return payload is Map ? payload['sub'] as String? : null;
  } catch (_) {
    return null;
  }
}

/// 원본 본문 또는 픽스처에서 [table] 의 행 목록.
List<Map<String, dynamic>> _fixtureRows(
  Map<String, dynamic> tableResponses,
  String table,
) {
  Object? data;
  final raw = rawTableBodies[table];
  if (raw != null) {
    try {
      data = jsonDecode(raw);
    } catch (_) {
      return const [];
    }
  } else {
    data = tableResponses[table];
  }
  if (data is! List) return const [];
  return [
    for (final row in data)
      if (row is Map) row.cast<String, dynamic>(),
  ];
}

Map<String, dynamic> _agreementStatusOf(
  Map<String, dynamic> tableResponses,
  String userId,
) {
  var stored = mockRequiredAgreements[userId];
  if (stored == null) {
    for (final row in _fixtureRows(tableResponses, 'user_profiles')) {
      final embed = row['user_agreement'];
      if (row['id'] == userId && embed is Map) {
        stored = {
          'terms': embed['terms'] as String?,
          'privacy': embed['privacy'] as String?,
        };
      }
    }
  }
  final terms = stored?['terms'];
  final privacy = stored?['privacy'];
  return {
    'user_id': userId,
    'agreed': terms != null && privacy != null,
    'terms': terms,
    'privacy': privacy,
  };
}

http.Response? _agreementRpc(
  http.Request request,
  String tableName,
  Map<String, dynamic> tableResponses,
) {
  if (tableName != agreementStatusRpcKey && tableName != submitAgreementRpcKey) {
    return null;
  }
  http.Response reply(Object? body, int status) => http.Response(
    jsonEncode(body),
    status,
    request: request,
    headers: {'content-type': 'application/json'},
  );
  final userId = _requestUserId(request);
  if (userId == null) return reply({'message': 'not signed in'}, 401);
  if (tableName == submitAgreementRpcKey) {
    final choices = jsonDecode(request.body);
    if (choices is! Map ||
        choices['p_terms_accepted'] != true ||
        choices['p_privacy_accepted'] != true) {
      return reply({'message': 'Both choices must be accepted'}, 400);
    }
    final current = _agreementStatusOf(tableResponses, userId);
    if (current['agreed'] != true) {
      final now = DateTime.now().toUtc().toIso8601String();
      Map<String, dynamic>? fixture;
      for (final r in _fixtureRows(tableResponses, 'user_agreement')) {
        if (r['id'] == userId) fixture = r;
      }
      mockRequiredAgreements[userId] = {
        'terms': current['terms'] as String? ??
            fixture?['terms'] as String? ??
            now,
        'privacy': current['privacy'] as String? ??
            fixture?['privacy'] as String? ??
            now,
      };
    } else {
      mockRequiredAgreements[userId] ??= {
        'terms': current['terms'] as String?,
        'privacy': current['privacy'] as String?,
      };
    }
  }
  return reply(_agreementStatusOf(tableResponses, userId), 200);
}

/// Supabase 테스트용 Mock HTTP 응답 설정
///
/// 사용법:
/// ```dart
/// setUp(() {
///   setupMockSupabase({
///     'reward': [{'id': 1, 'title': {'ko': '보상'}}],
///     'banner': [{'id': 1, 'title': {'ko': '배너'}}],
///   });
/// });
/// tearDown(() => tearDownMockSupabase());
/// ```
void setupMockSupabase(Map<String, dynamic> tableResponses, {
  String? userId,
  Map<String, int>? functionStatusCodes,
  Map<String, int>? tableStatusCodes,
}) {
  _setupClient(tableResponses, userId: userId, functionStatusCodes: functionStatusCodes, tableStatusCodes: tableStatusCodes);
}

/// 인증된 사용자 세션을 포함한 Mock Supabase 설정 (비동기)
///
/// isSupabaseLoggedSafely가 true를 반환해야 하는 테스트에 사용:
/// ```dart
/// setUp(() async {
///   await setupMockSupabaseWithAuth({...}, userId: 'test-user-id');
/// });
/// ```
Future<void> setupMockSupabaseWithAuth(Map<String, dynamic> tableResponses, {
  required String userId,
  Map<String, int>? functionStatusCodes,
  Map<String, int>? tableStatusCodes,
}) async {
  _setupClient(tableResponses, userId: userId, functionStatusCodes: functionStatusCodes, tableStatusCodes: tableStatusCodes);

  // 인증된 세션 설정
  try {
    await testSupabaseClient!.auth.signInWithPassword(
      email: 'test@test.com',
      password: 'fake-password',
    );
  } catch (_) {
    // mock이 올바른 응답을 반환하면 세션이 설정됨
  }
}

void _setupClient(Map<String, dynamic> tableResponses, {
  String? userId,
  Map<String, int>? functionStatusCodes,
  Map<String, int>? tableStatusCodes,
}) {
  capturedMockRequests.clear();
  capturedMockWrites.clear();
  capturedMockRequestUsers.clear();
  functionStatusQueues.clear();
  functionGates.clear();
  tableResponseDelays.clear();
  rawTableBodies.clear();
  rawTableErrors.clear();
  tableGates.clear();
  _tableGateCounts.clear();
  nextSignInUserId = null;
  mockTokenLife = const Duration(hours: 1);
  mockDeclaredTokenLife = 3600;
  onMockTokenRefresh = null;
  mockRequiredAgreements.clear();

  final mockClient = MockClient((request) async {
    final uri = request.url;
    final path = uri.path;
    capturedMockRequests.add(uri);
    if (request.method != 'GET' && request.method != 'HEAD') {
      capturedMockWrites.add(request);
    }

    // Auth endpoints
    if (path.contains('/auth/')) {
      if (userId != null) {
        // Token endpoint (sign-in, refresh)
        if (path.contains('/token') || path.contains('/user')) {
          final onRefresh = onMockTokenRefresh;
          if (onRefresh != null &&
              uri.queryParameters['grant_type'] == 'refresh_token') {
            final status = await onRefresh();
            if (status >= 400) {
              return http.Response(
                jsonEncode({'message': 'unavailable'}),
                status,
                request: request,
                headers: {'content-type': 'application/json'},
              );
            }
          }
          if (uri.queryParameters['grant_type'] != 'refresh_token') _signIns++;
          return http.Response(
            jsonEncode({
              'access_token': _createFakeJwt(
                nextSignInUserId ?? userId,
                sessionId: 'session-$_signIns',
              ),
              'token_type': 'bearer',
              'expires_in': mockDeclaredTokenLife,
              'refresh_token': 'fake-refresh-token',
              'user': {
                'id': nextSignInUserId ?? userId,
                'email': 'test@test.com',
                'aud': 'authenticated',
                'role': 'authenticated',
                'app_metadata': {},
                'user_metadata': {},
                'created_at': DateTime.now().toIso8601String(),
              },
            }),
            200,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response(
          jsonEncode({
            'id': userId,
            'email': 'test@test.com',
            'aud': 'authenticated',
          }),
          200,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response('{"error": "not authenticated"}', 401, request: request);
    }

    // Edge Functions
    if (path.contains('/functions/v1/')) {
      final funcName = path.split('/functions/v1/').last;
      final method = request.method.toUpperCase();
      final functionGate = functionGates[funcName];
      if (functionGate != null) await functionGate();
      // Support method-specific keys like 'functions:attendance-check:POST'
      final methodKey = 'functions:$funcName:$method';
      final genericKey = 'functions:$funcName';

      final responseKey = tableResponses.containsKey(methodKey) ? methodKey : genericKey;

      if (tableResponses.containsKey(responseKey)) {
        final statusCodeKey = tableResponses.containsKey(methodKey) ? methodKey : genericKey;
        final queued = functionStatusQueues[statusCodeKey] ?? functionStatusQueues[genericKey];
        final statusCode = (queued != null && queued.isNotEmpty)
            ? queued.removeAt(0)
            : functionStatusCodes?[statusCodeKey] ?? 200;
        return http.Response(
          jsonEncode(tableResponses[responseKey]),
          statusCode,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response(
        jsonEncode({'success': true, 'data': {}}),
        200,
        request: request,
        headers: {'content-type': 'application/json'},
      );
    }

    // REST endpoints (table queries)
    if (path.contains('/rest/v1/')) {
      final tableName = path.split('/rest/v1/').last.split('?').first;
      capturedMockRequestUsers.add((
        table: tableName,
        userId: _requestUserId(request),
        authorization:
            request.headers['Authorization'] ?? request.headers['authorization'],
      ));
      final acceptHeader = request.headers['Accept'] ?? request.headers['accept'] ?? '';
      final isSingle = acceptHeader.contains('vnd.pgrst.object');

      // 서버는 요청이 도착한 때의 값으로 답한다. 지연 전에 정한다.
      final raw =
          rawTableBodies['${request.method}:$tableName'] ??
          rawTableBodies[tableName];
      final rawError =
          rawTableErrors['${request.method}:$tableName'] ??
          rawTableErrors[tableName];

      final delay = tableResponseDelays[tableName];
      if (delay != null) {
        await Future<void>.delayed(delay);
      }

      final gate = tableGates[tableName];
      if (gate != null) {
        final index = _tableGateCounts[tableName] ?? 0;
        _tableGateCounts[tableName] = index + 1;
        final status = await gate(index);
        if (status != null && status >= 400) {
          return http.Response(
            jsonEncode({'message': 'gate', 'code': 'PGRST000'}),
            status,
            request: request,
            headers: {'content-type': 'application/json'},
          );
        }
      }

      if (rawError != null) {
        return http.Response(
          rawError.body,
          rawError.status,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }

      if (raw != null) {
        return http.Response(
          raw,
          200,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }

      // Check if this table should return an error status code
      final tableStatusCode = tableStatusCodes?[tableName];
      if (tableStatusCode != null && tableStatusCode >= 400) {
        return http.Response(
          jsonEncode({'message': 'Mock error for table $tableName', 'code': 'PGRST000'}),
          tableStatusCode,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }

      if (tableResponses.containsKey(tableName)) {
        var data = tableResponses[tableName];
        // 탈퇴 여부의 최소 조회(PICNIC-3353)는 서버처럼 id 로 거른다. 다른 조회는
        // 예전처럼 픽스처 전체를 돌려준다.
        final idFilter = uri.queryParameters['id'];
        if (tableName == 'user_profiles' &&
            uri.queryParameters['select'] == 'id,deleted_at' &&
            idFilter != null &&
            idFilter.startsWith('eq.') &&
            data is List) {
          final wanted = idFilter.substring(3);
          data = [
            for (final row in data)
              if (row is Map && row['id'] == wanted) row,
          ];
        }
        // .single() / .maybeSingle() sends Accept: application/vnd.pgrst.object+json
        if (isSingle && data is List) {
          if (data.isEmpty) {
            return http.Response(
              'null',
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }
          return http.Response(
            jsonEncode(data.first),
            200,
            request: request,
            headers: {
              'content-type': 'application/json',
              'content-range': '0-0/1',
            },
          );
        }
        return http.Response(
          jsonEncode(data),
          200,
          request: request,
          headers: {
            'content-type': 'application/json',
            'content-range': '0-${(data as List).length}/*',
          },
        );
      }
      final rpc = _agreementRpc(request, tableName, tableResponses);
      if (rpc != null) return rpc;
      if (isSingle) {
        return http.Response('null', 200, request: request, headers: {'content-type': 'application/json'});
      }
      return http.Response('[]', 200, request: request, headers: {'content-type': 'application/json'});
    }

    // Storage
    if (path.contains('/storage/v1/')) {
      return http.Response('{}', 200, request: request, headers: {'content-type': 'application/json'});
    }

    // Default
    return http.Response('{}', 200, request: request, headers: {'content-type': 'application/json'});
  });

  testSupabaseClient = SupabaseClient(
    'http://localhost:54321',
    'test-anon-key-for-testing-purposes-only',
    httpClient: mockClient,
    authOptions: const AuthClientOptions(
      autoRefreshToken: false,
    ),
  );
}

/// Mock Supabase 정리
void tearDownMockSupabase() {
  testSupabaseClient = null;
  capturedMockRequests.clear();
  capturedMockWrites.clear();
  capturedMockRequestUsers.clear();
  functionStatusQueues.clear();
  functionGates.clear();
  tableResponseDelays.clear();
  rawTableBodies.clear();
  rawTableErrors.clear();
  tableGates.clear();
  _tableGateCounts.clear();
  nextSignInUserId = null;
  mockTokenLife = const Duration(hours: 1);
  mockDeclaredTokenLife = 3600;
  onMockTokenRefresh = null;
  mockRequiredAgreements.clear();
}

/// [userId] 로 로그인된 세션의 JSON. `auth.recoverSession` 으로 계정을 바꿀 때 쓴다.
String fakeSessionFor(
  String userId, {
  bool withSessionId = true,
}) => jsonEncode({
  'access_token': _createFakeJwt(
    userId,
    sessionId: withSessionId ? 'other-${++_signIns}' : null,
  ),
  'token_type': 'bearer',
  'expires_in': 3600,
  'refresh_token': 'fake-refresh-$userId',
  'expires_at':
      DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000,
  'user': {
    'id': userId,
    'email': 'other@test.com',
    'aud': 'authenticated',
    'role': 'authenticated',
    'app_metadata': <String, dynamic>{},
    'user_metadata': <String, dynamic>{},
    'created_at': '2026-01-01T00:00:00Z',
  },
});
