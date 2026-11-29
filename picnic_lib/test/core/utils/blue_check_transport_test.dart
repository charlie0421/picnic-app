import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:logger/logger.dart';
import 'package:picnic_lib/core/utils/retry_http_client.dart';

void main() {
  for (final path in [
    '/functions/v1/blue-phone-verification/start',
    '/functions/v1/blue-phone-verification/confirm',
    '/rest/v1/rpc/update_blue_reward_profile',
  ]) {
    test(
      'sensitive transport failure is sanitized without logging or retry: $path',
      () async {
        final output = <String>[];
        void listen(OutputEvent event) => output.addAll(event.lines);
        Logger.addOutputListener(listen);
        addTearDown(() => Logger.removeOutputListener(listen));
        var attempts = 0;
        final client = RetryHttpClient(
          MockClient((request) async {
            attempts++;
            throw http.ClientException(
              'raw provider error: private-number private-code',
            );
          }),
        );
        addTearDown(client.close);
        await expectLater(
          client.post(
            Uri.parse('https://example.invalid$path'),
            body: jsonEncode({
              'phone': 'private-number',
              'code': 'private-code',
            }),
          ),
          throwsA(
            isA<http.ClientException>().having(
              (error) => error.message,
              'safe error',
              'Blue request unavailable',
            ),
          ),
        );
        expect(attempts, 1);
        expect(output, isEmpty);
      },
    );
  }
}
