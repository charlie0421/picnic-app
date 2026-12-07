// PICNIC-3353: 보호된 요청이 403 REQUIRED_AGREEMENT 로 거절되면, 그 요청을 보낸 계정·
// 로그인·인증 세대로 알린다. 응답은 원래 호출자에게 그대로 가고, 요청은 다시 보내지
// 않는다. 토큰은 기록하지 않는다.
import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:picnic_lib/core/services/required_agreement_signal.dart';
import 'package:picnic_lib/core/utils/retry_http_client.dart';

const _a = '00000000-0000-4000-8000-00000000000a';

String _jwt(Map<String, Object?> claims) {
  String part(Object o) =>
      base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  return '${part({'alg': 'HS256', 'typ': 'JWT'})}.${part(claims)}.sig';
}

final _memberToken = _jwt({
  'sub': _a,
  'session_id': 'session-1',
  'role': 'authenticated',
});

class _Inner extends http.BaseClient {
  _Inner(this.reply);

  final Future<http.StreamedResponse> Function(http.BaseRequest) reply;
  int sends = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    sends++;
    return reply(request);
  }
}

http.StreamedResponse _response(
  http.BaseRequest request,
  int status,
  Object? body,
) => http.StreamedResponse(
  Stream.value(utf8.encode(body is String ? body : jsonEncode(body))),
  status,
  request: request,
  headers: {'content-type': 'application/json'},
);

final _url = Uri.parse('https://test.supabase.co/rest/v1/rpc/cast_vote');

void main() {
  late List<RequiredAgreementRejection> seen;
  late StreamSubscription<RequiredAgreementRejection> subscription;

  setUp(() {
    seen = [];
    subscription = RequiredAgreementSignals.rejections.listen(seen.add);
  });

  tearDown(() => subscription.cancel());

  Future<void> delivered() => Future<void>.delayed(Duration.zero);

  test(
    'a 403 with the top-level code reports the account, login and epoch of the request',
    () async {
      final inner = _Inner(
        (r) async =>
            _response(r, 403, {'code': 'REQUIRED_AGREEMENT', 'message': 'x'}),
      );
      final epoch = RequiredAgreementSignals.epoch;

      final response = await RetryHttpClient(inner).post(
        _url,
        headers: {'Authorization': 'Bearer $_memberToken'},
        body: '{"p_vote_id":1}',
      );
      await delivered();

      expect(response.statusCode, 403);
      expect(jsonDecode(response.body), {
        'code': 'REQUIRED_AGREEMENT',
        'message': 'x',
      }, reason: 'the original caller still gets the response');
      expect(response.request, isNotNull);
      expect(inner.sends, 1, reason: 'the vote is not sent again');
      expect(seen, hasLength(1));
      expect(seen.single.userId, _a);
      expect(seen.single.sessionId, 'session-1');
      expect(seen.single.epoch, epoch);
    },
  );

  test('error.code REQUIRED_AGREEMENT is reported too', () async {
    final inner = _Inner(
      (r) async => _response(r, 403, {
        'error': {'code': 'REQUIRED_AGREEMENT', 'message': 'agree first'},
      }),
    );
    await RetryHttpClient(
      inner,
    ).post(_url, headers: {'Authorization': 'Bearer $_memberToken'});
    await delivered();

    expect(seen.map((r) => r.userId), [_a]);
  });

  test(
    'the refusal of a database function (PostgREST: code PT403, message '
    'REQUIRED_AGREEMENT) is reported',
    () async {
      // 운영 서버의 보호된 DB 함수가 실제로 돌려주는 본문이다. PostgREST 는
      // SQLSTATE 를 code 에, raise 의 문구를 message 에 싣는다.
      final inner = _Inner(
        (r) async => _response(r, 403, {
          'code': 'PT403',
          'details': null,
          'hint': null,
          'message': 'REQUIRED_AGREEMENT',
        }),
      );
      final epoch = RequiredAgreementSignals.epoch;

      final response = await RetryHttpClient(
        inner,
      ).post(_url, headers: {'Authorization': 'Bearer $_memberToken'});
      await delivered();

      expect(response.statusCode, 403);
      expect(inner.sends, 1);
      expect(seen, hasLength(1));
      expect(seen.single.userId, _a);
      expect(seen.single.sessionId, 'session-1');
      expect(seen.single.epoch, epoch);
    },
  );

  final ignored = <String, (int, Object?, String?)>{
    'another 403 code': (403, {'code': '42501'}, 'Bearer $_memberToken'),
    'PT403 with another message': (
      403,
      {'code': 'PT403', 'details': null, 'hint': null, 'message': 'FORBIDDEN'},
      'Bearer $_memberToken',
    ),
    'the agreement message under another SQLSTATE': (
      403,
      {'code': '42501', 'message': 'REQUIRED_AGREEMENT'},
      'Bearer $_memberToken',
    ),
    'the code in the message only': (
      403,
      {'message': 'REQUIRED_AGREEMENT'},
      'Bearer $_memberToken',
    ),
    'a code in another field': (
      403,
      {
        'details': {'code': 'REQUIRED_AGREEMENT'},
      },
      'Bearer $_memberToken',
    ),
    'another case of the code': (
      403,
      {'code': 'required_agreement'},
      'Bearer $_memberToken',
    ),
    'another status': (
      401,
      {'code': 'REQUIRED_AGREEMENT'},
      'Bearer $_memberToken',
    ),
    'a body that is not JSON': (403, 'REQUIRED_AGREEMENT', 'Bearer $_memberToken'),
    'a guest request with the anon key': (
      403,
      {'code': 'REQUIRED_AGREEMENT'},
      'Bearer test-anon-key',
    ),
    'a token without an account': (
      403,
      {'code': 'REQUIRED_AGREEMENT'},
      'Bearer ${_jwt({'role': 'anon'})}',
    ),
    'no authorization': (403, {'code': 'REQUIRED_AGREEMENT'}, null),
  };
  for (final MapEntry(key: name, value: (status, body, auth))
      in ignored.entries) {
    test('$name reports nothing and keeps the response', () async {
      final inner = _Inner((r) async => _response(r, status, body));
      final response = await RetryHttpClient(inner).post(
        _url,
        headers: {'Authorization': ?auth},
      );
      await delivered();

      expect(seen, isEmpty);
      expect(response.statusCode, status);
      expect(
        response.body,
        body is String ? body : jsonEncode(body),
      );
      expect(inner.sends, 1);
    });
  }

  test('a GET rejected with REQUIRED_AGREEMENT is not retried', () async {
    final inner = _Inner(
      (r) async => _response(r, 403, {'code': 'REQUIRED_AGREEMENT'}),
    );
    await RetryHttpClient(
      inner,
    ).get(_url, headers: {'Authorization': 'Bearer $_memberToken'});
    await delivered();

    expect(inner.sends, 1);
    expect(seen, hasLength(1));
  });

  test(
    'the epoch is the one from when the request was sent, not when it answered',
    () async {
      final epoch = RequiredAgreementSignals.epoch;
      final inner = _Inner((r) async {
        // 응답을 기다리는 동안 로그아웃하고 다시 로그인했다.
        RequiredAgreementSignals.advanceEpoch();
        return _response(r, 403, {'code': 'REQUIRED_AGREEMENT'});
      });
      await RetryHttpClient(
        inner,
      ).post(_url, headers: {'Authorization': 'Bearer $_memberToken'});
      await delivered();

      expect(seen.single.epoch, epoch);
      expect(RequiredAgreementSignals.epoch, isNot(epoch));
    },
  );

  test('an error in the body of a 403 reaches the caller', () async {
    final inner = _Inner(
      (r) async => http.StreamedResponse(
        Stream<List<int>>.error(http.ClientException('reset', r.url)),
        403,
        request: r,
      ),
    );
    await expectLater(
      RetryHttpClient(
        inner,
      ).post(_url, headers: {'Authorization': 'Bearer $_memberToken'}),
      throwsA(anything),
    );
    await delivered();
    expect(seen, isEmpty);
    expect(inner.sends, 1);
  });

  test('a streamed caller reads the same bytes', () async {
    final body = {'code': 'REQUIRED_AGREEMENT', 'hint': 'ü'};
    final inner = _Inner((r) async => _response(r, 403, body));
    final request = http.Request('POST', _url)
      ..headers['Authorization'] = 'Bearer $_memberToken';

    final streamed = await RetryHttpClient(inner).send(request);
    final bytes = await streamed.stream.toBytes();

    expect(streamed.statusCode, 403);
    expect(jsonDecode(utf8.decode(bytes)), body);
  });

  test('the access token is not logged', () async {
    final lines = <String>[];
    await runZoned(
      () async {
        final inner = _Inner(
          (r) async => _response(r, 403, {'code': 'REQUIRED_AGREEMENT'}),
        );
        await RetryHttpClient(
          inner,
        ).post(_url, headers: {'Authorization': 'Bearer $_memberToken'});
        await delivered();
      },
      zoneSpecification: ZoneSpecification(
        print: (_, _, _, line) => lines.add(line),
      ),
    );

    expect(lines.where((l) => l.contains(_memberToken)), isEmpty);
    expect(lines.where((l) => l.contains('session-1')), isEmpty);
  });

  group('bearerIdentity', () {
    test('reads the account and login of a member token', () {
      expect(bearerIdentity('Bearer $_memberToken'), (
        userId: _a,
        sessionId: 'session-1',
      ));
    });

    test('is null for the anon key, a token without sub, or no header', () {
      expect(bearerIdentity('Bearer test-anon-key'), isNull);
      expect(bearerIdentity('Bearer ${_jwt({'role': 'anon'})}'), isNull);
      expect(bearerIdentity(null), isNull);
      expect(bearerIdentity('Basic abc'), isNull);
    });
  });
}
