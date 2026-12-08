// PICNIC-3353: 실패한 요청의 로그에 URL 의 조건(계정 ID)이 남지 않는다.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:picnic_lib/core/utils/retry_http_client.dart';

const _id = '00000000-0000-4000-8000-00000000000a';

void main() {
  for (final (name, fail) in [
    ('a socket error', (Uri u) => const SocketException('connection refused')),
    (
      'a client error that carries the URL',
      (Uri u) => http.ClientException('connection closed', u),
    ),
    (
      'an error whose text has the URL',
      (Uri u) => Exception('broken $u, again'),
    ),
  ]) {
    test('$name does not put the query of the request in the log', () async {
      final lines = <String>[];
      await runZoned(
        () async {
          final client = RetryHttpClient(
            MockClient((r) async => throw fail(r.url)),
          );
          try {
            await client.get(
              Uri.parse(
                'http://localhost/rest/v1/user_agreement?select=id&id=eq.$_id',
              ),
            );
          } catch (_) {}
        },
        zoneSpecification: ZoneSpecification(
          print: (_, _, _, line) => lines.add(line),
        ),
      );

      expect(lines.join('\n'), contains('/rest/v1/user_agreement'));
      expect(lines.where((l) => l.contains(_id)), isEmpty);
    });
  }

  test('the synthetic 500 does not carry the query', () async {
    final client = RetryHttpClient(
      MockClient((r) async => throw http.ClientException('closed', r.url)),
    );
    final response = await client.get(
      Uri.parse('http://localhost/rest/v1/user_agreement?id=eq.$_id'),
    );

    expect(response.statusCode, 500);
    expect(response.body, isNot(contains(_id)));
  });

  test('an error in the body stream does not carry the query', () async {
    final uri = Uri.parse('http://localhost/rest/v1/user_agreement?id=eq.$_id');
    final client = RetryHttpClient(
      MockClient.streaming(
        (r, _) async => http.StreamedResponse(
          Stream<List<int>>.error(http.ClientException('reset', uri)),
          200,
        ),
      ),
    );

    Object? error;
    try {
      await client.get(uri);
    } catch (e) {
      error = e;
    }
    expect(error, isNotNull);
    expect('$error', contains('reset'));
    expect('$error', isNot(contains(_id)));
  });
}
