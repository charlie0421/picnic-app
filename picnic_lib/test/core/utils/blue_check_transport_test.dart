import 'dart:async';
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
    '/rest/v1/rpc/get_blue_check_status',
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

  for (final stalls in [false, true]) {
    test(
      'Blue status body ${stalls ? 'stall' : 'error'} is sanitized without retry or logging',
      () async {
        final output = <String>[];
        void listen(OutputEvent event) => output.addAll(event.lines);
        Logger.addOutputListener(listen);
        addTearDown(() => Logger.removeOutputListener(listen));
        var attempts = 0;
        final body = StreamController<List<int>>();
        final client = RetryHttpClient(
          MockClient.streaming((request, _) async {
            attempts++;
            if (!stalls) body.addError(StateError('private-provider-body'));
            return http.StreamedResponse(
              body.stream,
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            );
          }),
          bodyInactivityTimeout: const Duration(milliseconds: 10),
        );
        addTearDown(client.close);
        await expectLater(
          client.post(
            Uri.parse(
              'https://example.invalid/rest/v1/rpc/get_blue_check_status',
            ),
          ),
          throwsA(
            isA<http.ClientException>().having(
              (error) => error.message,
              'safe body error',
              'Blue request unavailable',
            ),
          ),
        );
        await body.close();
        expect(attempts, 1);
        expect(output, isEmpty);
      },
    );
  }
}
