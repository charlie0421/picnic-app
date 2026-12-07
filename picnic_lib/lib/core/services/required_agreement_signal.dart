import 'dart:async';
import 'dart:convert';

/// 보호된 요청을 서버가 필수 동의 없음으로 거절할 때의 기계 코드 (PICNIC-3353).
const requiredAgreementCode = 'REQUIRED_AGREEMENT';

/// 보호된 요청 하나가 403 [requiredAgreementCode] 로 거절됐다.
///
/// 요청을 보낸 계정([userId])과 로그인([sessionId]), 요청을 보낼 때의 인증
/// 세대([epoch])를 담는다. 받는 쪽은 지금 로그인과 세대가 같을 때만 쓴다. 토큰
/// 자체는 담지 않는다.
final class RequiredAgreementRejection {
  const RequiredAgreementRejection({
    required this.userId,
    required this.sessionId,
    required this.epoch,
  });

  final String userId;
  final String? sessionId;
  final int epoch;
}

/// 프로세스 전체의 거절 신호와 인증 세대.
///
/// HTTP 계층은 요청을 보낼 때 [epoch] 를 잡고, 거절되면 [report] 한다. 동의 확인
/// provider 는 계정이나 로그인이 바뀔 때마다 [advanceEpoch] 한다. 그래서 로그아웃
/// 뒤 다시 로그인하면 그 전에 보낸 요청의 거절은 세대가 달라 버려진다.
abstract final class RequiredAgreementSignals {
  static int _epoch = 0;
  static final StreamController<RequiredAgreementRejection> _rejections =
      StreamController<RequiredAgreementRejection>.broadcast();

  static int get epoch => _epoch;

  static void advanceEpoch() => _epoch++;

  static Stream<RequiredAgreementRejection> get rejections =>
      _rejections.stream;

  static void report(RequiredAgreementRejection rejection) =>
      _rejections.add(rejection);
}

/// 보호된 DB 함수가 필수 동의 없음으로 거절할 때의 SQLSTATE. PostgREST 가 HTTP
/// 403 으로 바꾸고, 본문의 `code` 에 이 값을, `message` 에 raise 의 문구를 싣는다.
const _postgrestForbidden = 'PT403';

/// 403 응답 본문이 필수 동의 거절인가. 아래 셋 중 하나와 정확히 같을 때만 true 다.
///
/// - DB 함수의 거절: `code` 가 `PT403` 이고 `message` 가 [requiredAgreementCode]
/// - 최상위 `code` 가 [requiredAgreementCode]
/// - `error.code` 가 [requiredAgreementCode]
///
/// `message` 만 같은 본문은 거절로 보지 않는다. 다른 오류의 문구일 수 있다.
bool isRequiredAgreementBody(List<int> bytes) {
  try {
    final json = jsonDecode(utf8.decode(bytes));
    if (json is! Map) return false;
    final code = json['code'];
    if (code == requiredAgreementCode) return true;
    if (code == _postgrestForbidden &&
        json['message'] == requiredAgreementCode) {
      return true;
    }
    final error = json['error'];
    return error is Map && error['code'] == requiredAgreementCode;
  } catch (_) {
    return false;
  }
}

/// `Authorization: Bearer <JWT>` 의 계정(`sub`)과 로그인(`session_id`).
///
/// 로그인하지 않은 요청(익명 키)에는 `sub` 이 없으므로 null 이다. 토큰은 비교에만
/// 쓰고 기록하지 않는다.
({String userId, String? sessionId})? bearerIdentity(String? authorization) {
  if (authorization == null) return null;
  const prefix = 'bearer ';
  if (authorization.length <= prefix.length ||
      authorization.substring(0, prefix.length).toLowerCase() != prefix) {
    return null;
  }
  final parts = authorization.substring(prefix.length).trim().split('.');
  if (parts.length != 3) return null;
  try {
    final payload = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    );
    if (payload is! Map) return null;
    final sub = payload['sub'];
    if (sub is! String || sub.isEmpty) return null;
    final sessionId = payload['session_id'];
    return (userId: sub, sessionId: sessionId is String ? sessionId : null);
  } catch (_) {
    return null;
  }
}
