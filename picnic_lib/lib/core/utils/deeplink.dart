import 'dart:async';
import 'dart:convert';
import 'dart:io' show IOException;

import 'package:http/http.dart' as http;
import 'package:picnic_lib/core/config/environment.dart';
import 'package:picnic_lib/core/utils/logger.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// The longest time a share waits for a Branch link.
const branchLinkTimeout = Duration(seconds: 10);

/// Why a Branch link request did not give a usable link.
enum BranchLinkFailureKind { httpStatus, transport, timeout, invalidResponse }

/// A failed Branch link request. Its text holds only closed values: the kind
/// and, for [BranchLinkFailureKind.httpStatus], the HTTP status. It never
/// holds the title, the destination, the Branch key or the response body.
final class BranchLinkFailure implements Exception {
  const BranchLinkFailure(this.kind) : statusCode = null;

  BranchLinkFailure.status(int status)
    : kind = BranchLinkFailureKind.httpStatus,
      statusCode = status >= 100 && status <= 599 ? status : null;

  final BranchLinkFailureKind kind;
  final int? statusCode;

  /// Whether Sentry gets this failure: only a Branch answer that the app
  /// cannot use. A transport failure or a timeout is a user network
  /// condition. The app's `beforeSend` drops the same failures from other
  /// paths (ClientException, SocketException, HandshakeException, wrapped
  /// timeouts) as user network noise.
  bool get isReportable =>
      kind == BranchLinkFailureKind.httpStatus ||
      kind == BranchLinkFailureKind.invalidResponse;

  @override
  String toString() => statusCode == null
      ? 'BranchLinkFailure(kind: ${kind.name})'
      : 'BranchLinkFailure(kind: ${kind.name}, status: $statusCode)';
}

typedef BranchLinkFailureReporter =
    void Function(BranchLinkFailure failure, StackTrace stackTrace);

/// Creates a Branch short link. Throws [BranchLinkFailure] when Branch does
/// not answer 200 with an https link.
///
/// [ogTitle] is the title of the preview card that a messenger shows for the
/// link. Without it, Branch takes the title from the page at [longUrl].
Future<String> createBranchLink(
  String? title,
  String? longUrl, {
  String? ogTitle,
}) async {
  final url = Uri.parse('https://api2.branch.io/v1/url');
  final branchKey = Environment.branchKey;

  logger.i('Creating Branch link: $title, $longUrl');

  final previewTitle = ogTitle?.trim() ?? '';
  final response = await http.post(
    url,
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'branch_key': branchKey,
      'data': {
        'title': title,
        '\$desktop_url': longUrl,
        if (previewTitle.isNotEmpty) '\$og_title': previewTitle,
      },
    }),
  );

  if (response.statusCode != 200) {
    throw BranchLinkFailure.status(response.statusCode);
  }
  Object? decoded;
  try {
    decoded = jsonDecode(response.body);
  } on FormatException {
    throw const BranchLinkFailure(BranchLinkFailureKind.invalidResponse);
  }
  final link = decoded is Map ? decoded['url'] : null;
  if (link is! String || !_isHttpsLink(link)) {
    throw const BranchLinkFailure(BranchLinkFailureKind.invalidResponse);
  }
  return link;
}

bool _isHttpsLink(String value) {
  final uri = Uri.tryParse(value);
  return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
}

/// The web origin that redirects `/vote/detail/{id}` to its vote page.
final _voteDetailWeb = Uri.parse('https://www.picnic.fan');

/// The destination of a shared vote: the `\$desktop_url` of its Branch link.
///
/// The app reads only the path `/vote/detail/{id}`, and a desktop browser
/// opens the whole URL. The Branch host drops a path that is not a short link
/// and sends the browser to the vote list, so this uses the web host if that
/// host redirects the path. Other apps keep the Branch host: their web answers
/// 404 for it. Do not change the path to `/vote/{id}`; the app cannot open it.
String voteShareUrl(int voteId) {
  final web = Uri.tryParse(Environment.webDomain);
  // Uri.origin throws for an address without an http(s) scheme or a host.
  final hasRedirect =
      web != null &&
      web.scheme == _voteDetailWeb.scheme &&
      web.host == _voteDetailWeb.host &&
      web.port == _voteDetailWeb.port;
  final base = hasRedirect ? _voteDetailWeb.origin : Environment.appLinkPrefix;
  return '$base/vote/detail/$voteId';
}

/// The link for a share: a Branch link, or null when Branch fails or does
/// not answer in [timeout]. With null, `ShareUtils.shareToSocial` uses the
/// configured download link, so the share continues.
///
/// Each failure goes to [onFailure] with closed values only. The default
/// reporter logs every failure and sends a Sentry warning only when
/// [BranchLinkFailure.isReportable]. An error that is not a Branch request
/// failure is a defect and is rethrown.
///
/// After a timeout the request keeps running, and `Future.timeout` drops its
/// late result. The share does not wait for it. A late defect still goes to
/// the zone's uncaught-error handler, and a late Branch answer that the app
/// cannot use still goes to [onFailure].
Future<String?> createShareLink(
  String? title,
  String? longUrl, {
  String? ogTitle,
  Duration timeout = branchLinkTimeout,
  BranchLinkFailureReporter? onFailure,
}) async {
  final request = createBranchLink(title, longUrl, ogTitle: ogTitle);
  var timedOut = false;
  try {
    return await request.timeout(
      timeout,
      onTimeout: () {
        timedOut = true;
        throw TimeoutException('Branch link request', timeout);
      },
    );
  } catch (error, stackTrace) {
    final failure = _classifyBranchLinkError(error);
    if (failure == null) rethrow;
    _deliverBranchLinkFailure(onFailure, failure, stackTrace);
    if (timedOut) _watchLateBranchLinkResult(request, onFailure);
    return null;
  }
}

BranchLinkFailure? _classifyBranchLinkError(Object error) => switch (error) {
  BranchLinkFailure() => error,
  TimeoutException() => const BranchLinkFailure(BranchLinkFailureKind.timeout),
  // IOException covers SocketException and the TLS failures
  // (HandshakeException) that IOClient does not wrap.
  http.ClientException() ||
  IOException() => const BranchLinkFailure(BranchLinkFailureKind.transport),
  _ => null,
};

void _deliverBranchLinkFailure(
  BranchLinkFailureReporter? onFailure,
  BranchLinkFailure failure,
  StackTrace stackTrace,
) {
  try {
    (onFailure ?? _reportBranchLinkFailure)(failure, stackTrace);
  } catch (reportError) {
    logger.w('Branch link failure report failed: ${reportError.runtimeType}');
  }
}

/// Handles the result that arrives after the timeout. A late link and a late
/// transport failure need nothing: the share already used the fallback.
void _watchLateBranchLinkResult(
  Future<String> request,
  BranchLinkFailureReporter? onFailure,
) {
  unawaited(
    request.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {
        final failure = _classifyBranchLinkError(error);
        if (failure == null) {
          Zone.current.handleUncaughtError(error, stackTrace);
        } else if (failure.isReportable) {
          _deliverBranchLinkFailure(onFailure, failure, stackTrace);
        }
      },
    ),
  );
}

void _reportBranchLinkFailure(BranchLinkFailure failure, StackTrace stack) {
  logger.w('Branch link unavailable, sharing the download link: $failure');
  if (!failure.isReportable) return;
  unawaited(
    Sentry.captureException(
      failure,
      stackTrace: stack,
      withScope: (scope) {
        scope.level = SentryLevel.warning;
        scope.setTag('branch_link_failure_kind', failure.kind.name);
        if (failure.statusCode != null) {
          scope.setTag('branch_link_status', '${failure.statusCode}');
        }
        scope.fingerprint = ['branch-share-link-failure', failure.kind.name];
      },
    ).then<void>(
      (_) {},
      onError: (Object e) =>
          logger.w('Branch link Sentry report failed: ${e.runtimeType}'),
    ),
  );
}

Future<String> getLongUrl(String shortUrl) async {
  final branchKey = Environment.branchKey;
  final response = await http.get(
    Uri.parse(
      'https://api2.branch.io/v1/url?url=${Uri.encodeComponent(shortUrl)}&branch_key=$branchKey',
    ),
  );

  if (response.statusCode == 200) {
    logger.i(response.body);
    return jsonDecode(response.body)['long_url'];
  } else {
    throw Exception('Failed to get long URL');
  }
}
