import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import 'package:picnic_lib/core/services/required_agreement_signal.dart';
import 'package:picnic_lib/core/utils/logger.dart';

class NetworkError implements Exception {
  final String message;
  final bool isRetryable;

  NetworkError(this.message, {this.isRetryable = true});

  @override
  String toString() => 'NetworkError: $message';
}

class RetryHttpClient extends http.BaseClient {
  final http.Client _inner;
  final int maxAttempts;
  final Duration timeout;
  final Duration bodyInactivityTimeout;

  final Random _random = Random();

  RetryHttpClient(
    this._inner, {
    this.maxAttempts = 3,
    this.timeout = const Duration(seconds: 30),
    this.bodyInactivityTimeout = const Duration(seconds: 30),
  });

  // postgrest 2.6.0/2.7.0 dereferences `response.request!.method` in
  // _parseResponse on non-2xx paths. If `request` is null on the http.Response
  // reaching postgrest, a TypeError is thrown to the user. We override the
  // high-level methods used by postgrest (get/post/put/patch/delete/head) so
  // we can convert StreamedResponse -> Response ourselves and guarantee that
  // the resulting Response always carries a non-null `request`.
  @override
  Future<http.Response> get(Uri url, {Map<String, String>? headers}) =>
      _sendUnstreamedSafe('GET', url, headers, null, null);

  @override
  Future<http.Response> head(Uri url, {Map<String, String>? headers}) =>
      _sendUnstreamedSafe('HEAD', url, headers, null, null);

  @override
  Future<http.Response> post(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) =>
      _sendUnstreamedSafe('POST', url, headers, body, encoding);

  @override
  Future<http.Response> put(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) =>
      _sendUnstreamedSafe('PUT', url, headers, body, encoding);

  @override
  Future<http.Response> patch(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) =>
      _sendUnstreamedSafe('PATCH', url, headers, body, encoding);

  @override
  Future<http.Response> delete(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) =>
      _sendUnstreamedSafe('DELETE', url, headers, body, encoding);

  Future<http.Response> _sendUnstreamedSafe(
    String method,
    Uri url,
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  ) async {
    final request = http.Request(method, url);
    if (headers != null) request.headers.addAll(headers);
    if (encoding != null) request.encoding = encoding;
    if (body != null) {
      if (body is String) {
        request.body = body;
      } else if (body is List) {
        request.bodyBytes = body.cast<int>();
      } else if (body is Map) {
        request.bodyFields = body.cast<String, String>();
      } else {
        throw ArgumentError('Invalid request body "$body".');
      }
    }
    final streamed = await send(request);
    return _ensureRequestPresent(
      await http.Response.fromStream(streamed),
      request,
    );
  }

  /// Guarantees [response.request] is non-null.
  ///
  /// postgrest's `_parseResponse` does `response.request!.method` on the
  /// error branch. If the underlying http stack ever yields a Response with
  /// `request == null` (observed on Android in production), we rebuild it
  /// here using [fallback] so postgrest can never throw a null-check error.
  http.Response _ensureRequestPresent(
    http.Response response,
    http.BaseRequest fallback,
  ) {
    if (response.request != null) return response;
    return http.Response.bytes(
      response.bodyBytes,
      response.statusCode,
      request: fallback,
      headers: response.headers,
      isRedirect: response.isRedirect,
      persistentConnection: response.persistentConnection,
      reasonPhrase: response.reasonPhrase,
    );
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    // 요청을 보내기 전에 보낸 계정과 인증 세대를 잡는다. 응답을 기다리는 동안
    // 계정이 바뀌어도 거절은 이 요청의 계정 것으로 알린다(PICNIC-3353).
    final epoch = RequiredAgreementSignals.epoch;
    final identity = bearerIdentity(_authorizationOf(request.headers));
    final response = await _send(request);
    if (response.statusCode != 403 || identity == null) return response;
    return _observeRequiredAgreement(request, response, identity, epoch);
  }

  static String? _authorizationOf(Map<String, String> headers) {
    for (final MapEntry(:key, :value) in headers.entries) {
      if (key.toLowerCase() == 'authorization') return value;
    }
    return null;
  }

  /// 403 응답의 본문을 읽어 필수 동의 거절이면 알린다. 본문은 그대로 돌려준다.
  ///
  /// 요청을 다시 보내지 않는다. 본문을 읽다 난 오류도 원래 호출자에게 그대로 간다.
  Future<http.StreamedResponse> _observeRequiredAgreement(
    http.BaseRequest request,
    http.StreamedResponse response,
    ({String userId, String? sessionId}) identity,
    int epoch,
  ) async {
    Stream<List<int>> body;
    List<int>? bytes;
    try {
      bytes = await response.stream.toBytes();
      body = Stream<List<int>>.value(bytes);
    } catch (e, s) {
      body = Stream<List<int>>.error(e, s);
    }
    if (bytes != null && isRequiredAgreementBody(bytes)) {
      RequiredAgreementSignals.report(
        RequiredAgreementRejection(
          userId: identity.userId,
          sessionId: identity.sessionId,
          epoch: epoch,
        ),
      );
    }
    return http.StreamedResponse(
      body,
      response.statusCode,
      headers: response.headers,
      isRedirect: response.isRedirect,
      persistentConnection: response.persistentConnection,
      reasonPhrase: response.reasonPhrase,
      request: response.request ?? request,
    );
  }

  Future<http.StreamedResponse> _send(http.BaseRequest request) async {
    // Blue payloads and upstream exceptions can contain a number or OTP.
    // One attempt only: the page owns retries and their stable request UUID.
    final path = request.url.path;
    if (path.startsWith('/functions/v1/blue-phone-verification/') ||
        path == '/rest/v1/rpc/get_blue_check_status' ||
        path == '/rest/v1/rpc/update_blue_reward_profile') {
      try {
        final response = await _inner.send(request).timeout(timeout);
        return http.StreamedResponse(
          response.stream
              .handleError((Object _) {
                throw http.ClientException('Blue request unavailable');
              })
              .timeout(
                bodyInactivityTimeout,
                onTimeout: (sink) {
                  sink.addError(
                    http.ClientException('Blue request unavailable'),
                  );
                  sink.close();
                },
              ),
          response.statusCode,
          headers: response.headers,
          request: request,
        );
      } catch (_) {
        throw http.ClientException('Blue request unavailable');
      }
    }
    Exception? lastException;
    // 비멱등 요청(예: POST/PUT/PATCH/DELETE)은 재시도하지 않음
    final int attemptsAllowed = _isIdempotent(request.method) ? maxAttempts : 1;

    for (int attempt = 1; attempt <= attemptsAllowed; attempt++) {
      try {
        if (attempt > 1) {
          logger.d('Request attempt $attempt/$maxAttempts to ${_forLog(request.url)}');
        }

        final copiedRequest = await _copyRequest(request);
        return await _sendWithTimeout(copiedRequest);
      } catch (e) {
        lastException = e is Exception ? e : Exception(e.toString());

        final detailedLog = _createDetailedErrorLog(
          lastException,
          attempt,
          request.url,
        );
        logger.w(detailedLog);

        if (attempt == attemptsAllowed || !_shouldRetry(lastException)) {
          break;
        }

        await _handleRetryDelay(attempt);
      }
    }

    logger.e('All retry attempts failed for ${_forLog(request.url)}');
    return _createErrorResponse(lastException, request);
  }

  Future<http.StreamedResponse> _sendWithTimeout(
    http.BaseRequest request,
  ) async {
    try {
      // Content-Length 헤더 제거하여 chunked transfer encoding 사용
      request.headers.remove('Content-Length');
      request.headers['Connection'] = 'keep-alive';

      final response = await _inner
          .send(request)
          .timeout(
            timeout,
            onTimeout: () {
              throw TimeoutException(
                'Request timed out after ${timeout.inSeconds} seconds',
                timeout,
              );
            },
          );

      // 안전한 응답 처리.
      //
      // `timeout` 은 헤더 수신(_inner.send)까지만 감싼다. 헤더 이후 본문이
      // 멈추면 Response.fromStream 이 영원히 완료되지 않아 provider 가
      // loading 에 갇힌다. 그래서 본문 스트림에는 별도의 inactivity 예산을
      // 건다: 마지막 바이트 이후 bodyInactivityTimeout 동안 아무 데이터도
      // 오지 않을 때만 실패한다. 총 소요시간 상한이 아니므로 바이트가 계속
      // 흐르는 느린 회선은 실패하지 않는다. Stream.timeout 은 이벤트마다
      // 타이머를 리셋하고, sink.close() 로 하류가 done 을 받으면 원본
      // 구독과 타이머가 함께 정리된다.
      //
      // 이 시점에 send() 는 이미 반환된 뒤라 본문 타임아웃 에러는 *이
      // 클래스의* 재시도 루프에는 다시 들어오지 않는다. 단, 이는
      // RetryHttpClient 내부에 한정된 사실이다. 상위 레이어는 자기 재시도
      // 정책을 따로 가진다 — 예: ReceiptVerificationService 는
      // invoke(...).timeout(30s/60s) 으로 본문 소비까지 감싸고 catch-all
      // 백오프로 같은 POST 를 재전송한다. 그 경로의 replay 는 이 변경
      // 이전에도 (총 타임아웃 → TimeoutException 경유로) 이미 일어나던
      // 동작이고, 서버 영수증 멱등성 + 409 duplicate 판정으로 처리된다.
      // test/core/services/receipt_verification_body_stall_replay_test.dart
      // 가 그 경로를 고정한다.
      return http.StreamedResponse(
        response.stream.handleError((error, stackTrace) {
          logger.e(
            'Stream error during response processing',
            error: _forLog(error),
            stackTrace: stackTrace,
          );
          throw NetworkError(
            'Stream processing error: ${_forLog(error)}',
            isRetryable: true,
          );
        }).timeout(
          bodyInactivityTimeout,
          onTimeout: (sink) {
            logger.e(
              'Response body stalled: no data for '
              '${bodyInactivityTimeout.inSeconds}s from ${_forLog(request.url)}',
            );
            sink.addError(
              NetworkError(
                'Response body timed out after '
                '${bodyInactivityTimeout.inSeconds}s of inactivity',
                isRetryable: true,
              ),
            );
            sink.close();
          },
        ),
        response.statusCode,
        headers: response.headers,
        isRedirect: response.isRedirect,
        persistentConnection: response.persistentConnection,
        reasonPhrase: response.reasonPhrase,
        request: request,
      );
    } on TimeoutException {
      rethrow;
    } catch (e, s) {
      logger.e('Error sending request', error: _forLog(e), stackTrace: s);
      if (e is SocketException || e.toString().contains('connection')) {
        throw NetworkError('Network connection error: $e', isRetryable: true);
      }
      throw ClientException('Failed to send request: $e', request.url);
    }
  }

  /// 로그에 쓸 글. URL 의 조건(`?id=eq.<계정 ID>`)을 지운다(PICNIC-3353).
  static String _forLog(Object? value) =>
      '$value'.replaceAll(RegExp(r'\?[^\s,)\]]+'), '?…');

  String _createDetailedErrorLog(Exception error, int attempt, Uri url) {
    return '''
Attempt $attempt failed:
URL: ${_forLog(url)}
Error Type: ${error.runtimeType}
Error Message: ${_forLog(error)}
Timestamp: ${DateTime.now().toIso8601String()}
Headers: ${error is ClientException ? _forLog(error.uri) : 'N/A'}
''';
  }

  Future<void> _handleRetryDelay(int attempt) async {
    // 지수 백오프 with 약간의 랜덤성 추가
    final baseDelay = Duration(milliseconds: 200 * attempt * attempt);
    final jitter = Duration(milliseconds: (_random.nextDouble() * 50).round());
    await Future.delayed(baseDelay + jitter);
  }

  http.StreamedResponse _createErrorResponse(
    Exception? lastException,
    http.BaseRequest request,
  ) {
    final errorMessage = lastException == null
        ? 'Unknown network error'
        : _forLog(lastException);
    final errorBytes = utf8.encode('{"error": "$errorMessage"}');

    return http.StreamedResponse(
      Stream.fromIterable([errorBytes]),
      500,
      contentLength: errorBytes.length,
      reasonPhrase: 'Network Error',
      request: request,
      headers: {
        'Content-Type': 'application/json; charset=utf-8',
        'X-Error-Type': lastException?.runtimeType.toString() ?? 'Unknown',
        'X-Error-Time': DateTime.now().toIso8601String(),
      },
    );
  }

  bool _shouldRetry(Exception error) {
    // _sendWithTimeout 은 SocketException 을 NetworkError 로 감싸서 던진다.
    // 이 분기가 없으면 감싸진 예외가 아래 타입 검사에도, 문자열 검사에도
    // 걸리지 않아 콜드스타트의 "Failed host lookup" 이 재시도 없이 즉시
    // _createErrorResponse 의 가짜 500 으로 떨어진다.
    if (error is NetworkError) {
      return error.isRetryable;
    }

    if (error is SocketException ||
        error is TimeoutException ||
        error is ClientException) {
      return true;
    }

    final errorString = error.toString().toLowerCase();
    // 'content size exceeds' 는 재시도 대상이 맞다: 통신사 프록시의
    // Android gzip/Content-Length 불일치는 연결 종속적이라 새 연결로
    // 재시도하면 대개 복구된다.
    return errorString.contains('connection closed') ||
        errorString.contains('connection reset') ||
        errorString.contains('broken pipe') ||
        errorString.contains('before full header was received') ||
        errorString.contains('content size exceeds');
  }

  bool _isIdempotent(String method) {
    final m = method.toUpperCase();
    return m == 'GET' || m == 'HEAD' || m == 'OPTIONS';
  }

  Future<http.BaseRequest> _copyRequest(http.BaseRequest original) async {
    http.BaseRequest copy;
    if (original is http.Request) {
      copy = http.Request(original.method, original.url)
        ..encoding = original.encoding
        ..body = original.body;
    } else if (original is http.MultipartRequest) {
      copy = http.MultipartRequest(original.method, original.url)
        ..fields.addAll(original.fields)
        ..files.addAll(original.files);
    } else {
      throw UnsupportedError(
        'Unsupported request type: ${original.runtimeType}',
      );
    }

    copy
      ..headers.addAll(original.headers)
      ..followRedirects = original.followRedirects
      ..maxRedirects = original.maxRedirects
      ..persistentConnection = true;

    return copy;
  }

  @override
  void close() {
    _inner.close();
    super.close();
  }
}
