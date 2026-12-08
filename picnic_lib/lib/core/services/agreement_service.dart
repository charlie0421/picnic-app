import 'dart:async';

import 'package:picnic_lib/core/services/auth/auth_owner.dart';
import 'package:picnic_lib/core/utils/logger.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

/// 필수 동의 상태를 읽는 서버 함수 (PICNIC-3353).
const requiredAgreementStatusRpc = 'get_required_agreement_status';

/// 필수 동의를 저장하는 서버 함수 (PICNIC-3353).
const submitRequiredAgreementRpc = 'submit_required_agreement';

const _requestTimeout = Duration(seconds: 30);

/// 서버가 돌려준 필수 동의(이용약관·개인정보) 상태.
///
/// 서버 응답은 `{user_id, agreed, terms, privacy}` 객체 하나다. 시각은 시간대가
/// 있는 문자열이어야 한다. 이 형식을 벗어난 응답은 [parse] 가 null 로 만든다.
final class RequiredAgreementStatus {
  const RequiredAgreementStatus._({
    required this.userId,
    required this.agreed,
    required this.terms,
    required this.privacy,
  });

  final String userId;
  final bool agreed;

  /// 이용약관에 동의한 서버 시각.
  final DateTime? terms;

  /// 개인정보 수집·이용에 동의한 서버 시각.
  final DateTime? privacy;

  /// [id] 계정이 두 동의를 모두 마쳤다고 서버가 확인했는가.
  bool isMemberOf(String? id) =>
      id != null &&
      userId == id &&
      agreed &&
      terms != null &&
      privacy != null;

  /// 두 동의 시각이 [other] 와 같은 순간인가.
  bool hasSameTimesAs(RequiredAgreementStatus other) =>
      _sameMoment(terms, other.terms) && _sameMoment(privacy, other.privacy);

  static bool _sameMoment(DateTime? a, DateTime? b) =>
      a != null && b != null && a.isAtSameMomentAs(b);

  /// 서버 응답 [body] 를 읽는다. 형식이 맞지 않으면 null.
  ///
  /// `agreed` 가 true 이면 두 시각이 모두 있어야 한다. 새 계정이나 지워진 행은
  /// false 와 null 이고, 한쪽 시각만 남아 있을 수 있다. false 인데 두 시각이 모두
  /// 있으면 서로 맞지 않는 응답이므로 받지 않는다.
  static RequiredAgreementStatus? parse(Object? body) {
    if (body is! Map) return null;
    final userId = body['user_id'];
    final agreed = body['agreed'];
    if (userId is! String || userId.isEmpty || agreed is! bool) return null;
    // 서버는 두 시각 칸을 언제나 보낸다(없으면 null). 칸이 빠진 응답은 "동의 없음"이
    // 아니라 읽지 못한 응답이다.
    if (!body.containsKey('terms') || !body.containsKey('privacy')) return null;
    final terms = _timestamp(body['terms']);
    final privacy = _timestamp(body['privacy']);
    if (!terms.ok || !privacy.ok) return null;
    final both = terms.value != null && privacy.value != null;
    if (agreed != both) return null;
    return RequiredAgreementStatus._(
      userId: userId,
      agreed: agreed,
      terms: terms.value,
      privacy: privacy.value,
    );
  }

  /// 시간대(`Z` 또는 `±hh[:mm]`)가 있는 ISO 8601 시각만 받는다.
  static final _withZone = RegExp(
    r'^(\d{4})-(\d{2})-(\d{2})[T ](\d{2}):(\d{2})(?::(\d{2})(?:\.\d{1,6})?)?'
    r'(?:[zZ]|[+-](\d{2})(?::?(\d{2}))?)$',
  );

  static ({bool ok, DateTime? value}) _timestamp(Object? value) {
    if (value == null) return (ok: true, value: null);
    if (value is! String) return (ok: false, value: null);
    final match = _withZone.firstMatch(value);
    if (match == null || !_inRange(match)) return (ok: false, value: null);
    final parsed = DateTime.tryParse(value);
    return (ok: parsed != null, value: parsed);
  }

  /// 날짜와 시각의 각 칸이 달력 범위 안인가.
  ///
  /// [DateTime.tryParse] 는 범위를 벗어난 값(13월, 30일까지인 달의 31일, 24시)을 다음
  /// 단위로 넘겨 받아들인다. 그 결과는 서버가 저장한 시각이 아니므로 받지 않는다.
  static bool _inRange(RegExpMatch match) {
    int part(int group) => int.parse(match.group(group) ?? '0');
    final (year, month, day) = (part(1), part(2), part(3));
    final (hour, minute, second) = (part(4), part(5), part(6));
    final civil = DateTime.utc(year, month, day, hour, minute, second);
    return civil.year == year &&
        civil.month == month &&
        civil.day == day &&
        civil.hour == hour &&
        civil.minute == minute &&
        civil.second == second &&
        part(7) <= 23 &&
        part(8) <= 59;
  }
}

enum AgreementStatusRead {
  /// 이 계정의 상태를 읽었다.
  ok,

  /// 읽지 못했거나 응답을 믿을 수 없다(형식 오류, 다른 계정).
  failed,

  /// 서버가 이 계정의 조회를 거절했다(로그인이 필요하다, 쓸 수 없는 계정이다).
  /// 읽기 실패가 아니라 서버의 답이다.
  refused,

  /// 요청한 계정이 더 이상 로그인 계정이 아니다.
  accountChanged,
}

typedef AgreementStatusOutcome = ({
  AgreementStatusRead read,
  RequiredAgreementStatus? status,
});

/// [owner] 가 아직 같은 로그인인가. await 뒤마다 확인한다.
Future<bool> _owns(AuthOwner owner) async =>
    await owner.stillCurrent() && owner.isCurrent;

const AgreementStatusOutcome _statusChanged = (
  read: AgreementStatusRead.accountChanged,
  status: null,
);
const AgreementStatusOutcome _statusFailed = (
  read: AgreementStatusRead.failed,
  status: null,
);
const AgreementStatusOutcome _statusRefused = (
  read: AgreementStatusRead.refused,
  status: null,
);

/// 상태 함수가 호출 계정을 거절할 때의 SQLSTATE 와 문구. 서버가 고정한 값이다.
/// 로그인이 필요하거나(익명, 토큰 없음) 쓸 수 없는 계정(인증이 지워짐, 차단됨,
/// 미확인, 탈퇴)일 때 이렇게 답한다.
const _refusedSqlState = '42501';
const _refusedMessages = {
  'REQUIRED_AGREEMENT_AUTH_REQUIRED',
  'REQUIRED_AGREEMENT_ACCOUNT_INACTIVE',
};

/// [error] 가 상태 함수의 계정 거절인가. SQLSTATE 와 문구가 둘 다 같을 때만 true 다.
/// 문구만 같은 오류, 다른 42501(권한 없음)은 읽기 실패로 둔다.
bool _isAccountRefusal(Object error) =>
    error is PostgrestException &&
    error.code == _refusedSqlState &&
    _refusedMessages.contains(error.message);

/// [owner] 의 필수 동의 상태를 서버에서 읽는다.
///
/// 응답의 `user_id` 가 [owner] 가 아니면 실패다. 서버가 이 계정을 거절하면
/// [AgreementStatusRead.refused] 다. 오류 내용과 계정 ID 는 기록하지 않는다.
Future<AgreementStatusOutcome> readRequiredAgreementStatus(
  AuthOwner owner,
) async {
  final userId = owner.userId;
  if (userId == null || !await _owns(owner)) return _statusChanged;
  try {
    final body = await supabase
        .rpc<dynamic>(requiredAgreementStatusRpc)
        .timeout(_requestTimeout);
    if (!await _owns(owner)) return _statusChanged;
    final status = RequiredAgreementStatus.parse(body);
    if (status == null || status.userId != userId) {
      logger.e('The required agreement status was not usable');
      return _statusFailed;
    }
    return (read: AgreementStatusRead.ok, status: status);
  } catch (error) {
    if (!await _owns(owner)) return _statusChanged;
    if (_isAccountRefusal(error)) {
      logger.e('The required agreement status was refused');
      return _statusRefused;
    }
    logger.e('Error reading the required agreement status');
    return _statusFailed;
  }
}

enum AccountStandingRead {
  /// 탈퇴하지 않은 계정이다(프로필 행이 아직 없을 수도 있다).
  active,

  /// 탈퇴한 계정이다.
  withdrawn,

  /// 읽지 못했거나 응답을 믿을 수 없다.
  failed,

  /// 요청한 계정이 더 이상 로그인 계정이 아니다.
  accountChanged,
}

/// [owner] 가 탈퇴한 계정인지 읽는다. 동의 전에 허용된 최소 조회다.
///
/// 프로필의 `id` 와 `deleted_at` 만 읽는다. 잔액·닉네임 같은 회원 정보는 읽지
/// 않는다. 목록으로 읽어 깨진 본문을 "행 없음"과 구분한다.
Future<AccountStandingRead> readAccountStanding(AuthOwner owner) async {
  final userId = owner.userId;
  if (userId == null || !await _owns(owner)) {
    return AccountStandingRead.accountChanged;
  }
  try {
    final rows = await supabase
        .from('user_profiles')
        .select('id,deleted_at')
        .eq('id', userId)
        .timeout(_requestTimeout);
    if (!await _owns(owner)) return AccountStandingRead.accountChanged;
    if (rows.length > 1 || rows.any((r) => r['id'] != userId)) {
      logger.e('The account standing was not usable');
      return AccountStandingRead.failed;
    }
    if (rows.isEmpty) return AccountStandingRead.active;
    return rows.single['deleted_at'] == null
        ? AccountStandingRead.active
        : AccountStandingRead.withdrawn;
  } catch (_) {
    if (!await _owns(owner)) return AccountStandingRead.accountChanged;
    logger.e('Error reading the account standing');
    return AccountStandingRead.failed;
  }
}

enum AgreementResult {
  /// 서버가 두 동의를 저장했고, 따로 다시 읽은 값이 같다. 이미 저장돼 있던 동의도
  /// 이 결과이며, 그때 시각은 처음 동의한 서버 시각이다.
  stored,

  /// 저장하지 못했거나 저장을 확인하지 못했다.
  failed,

  /// 동의 화면을 연 계정이 더 이상 로그인 계정이 아니다.
  accountChanged,
}

typedef AgreementOutcome = ({
  AgreementResult result,
  DateTime? storedAt,
  RequiredAgreementStatus? status,
});

AgreementOutcome _result(AgreementResult r) =>
    (result: r, storedAt: null, status: null);

/// [owner] 가 두 동의를 각각 누른 뒤에 부른다. 서버 함수에 두 동의를 보내고,
/// 저장된 상태를 따로 다시 읽어 확인한다 (PICNIC-3353).
///
/// 보내는 값은 두 개의 true 뿐이다. 시각은 서버가 정한다. 저장 응답과 다시 읽은
/// 상태가 모두 [owner] 의 것이고, 두 시각이 있고 서로 같을 때만
/// [AgreementResult.stored] 다. 서버는 처음 동의한 시각을 바꾸지 않으므로 다시
/// 시도해도 같은 시각이 돌아온다. 예전 표에 직접 쓰는 대체 경로는 없다.
Future<AgreementOutcome> submitAgreement(AuthOwner owner) async {
  final userId = owner.userId;
  if (userId == null || !await _owns(owner)) {
    return _result(AgreementResult.accountChanged);
  }
  // 아래에서 토큰을 직접 싣는다. SDK 는 보내기 직전에 만료가 가까운 토큰을 갱신하지만
  // 직접 실은 토큰은 바꾸지 않는다. 그래서 싣기 전에, SDK 가 갱신을 기다릴 토큰이면
  // 먼저 갱신한다(SDK 가 스스로 갱신하는 때에만). 갱신하지 못한 토큰으로는 만료
  // 전이어도 보내지 않는다. 갱신으로 받은 토큰도, 서버가 적은 수명이 SDK 의 여유보다
  // 길지 않으면 보내지 않는다(서버가 거절할 수 있는 요청은 보내지 않는다). 갱신을
  // 기다리는 사이 로그인이 바뀔 수 있으므로 소유자를 다시 확인한다.
  final usable = await refreshShortLivedAccessToken(timeout: _requestTimeout);
  if (!await _owns(owner)) return _result(AgreementResult.accountChanged);
  if (!usable) {
    logger.e('Error refreshing the session before the required agreement');
    return _result(AgreementResult.failed);
  }
  // 동의를 누른 로그인의 토큰을 요청에 직접 싣는다. SDK 에 맡기면 토큰 갱신을
  // 기다리는 사이 로그인한 다른 계정의 토큰으로 나가, 그 계정의 동의로 저장될 수
  // 있다.
  // 위 확인과 이 줄 사이에 await 가 없어야 한다.
  final token = owner.accessToken;
  if (token == null) return _result(AgreementResult.accountChanged);

  RequiredAgreementStatus? written;
  try {
    final body = await supabase
        .rpc<dynamic>(
          submitRequiredAgreementRpc,
          params: {'p_terms_accepted': true, 'p_privacy_accepted': true},
        )
        .setHeader('Authorization', 'Bearer $token')
        .timeout(_requestTimeout);
    if (!await _owns(owner)) return _result(AgreementResult.accountChanged);
    written = RequiredAgreementStatus.parse(body);
  } catch (_) {
    if (!await _owns(owner)) return _result(AgreementResult.accountChanged);
    logger.e('Error submitting the required agreement');
    return _result(AgreementResult.failed);
  }

  final reread = await readRequiredAgreementStatus(owner);
  switch (reread.read) {
    case AgreementStatusRead.accountChanged:
      return _result(AgreementResult.accountChanged);
    case AgreementStatusRead.failed || AgreementStatusRead.refused:
      return _result(AgreementResult.failed);
    case AgreementStatusRead.ok:
      break;
  }
  final stored = reread.status!;
  if (written == null ||
      !written.isMemberOf(userId) ||
      !stored.isMemberOf(userId) ||
      !stored.hasSameTimesAs(written)) {
    logger.e('The required agreement was not confirmed');
    return _result(AgreementResult.failed);
  }
  return (result: AgreementResult.stored, storedAt: stored.terms, status: stored);
}

/// 동의 전의 회원이 스스로 탈퇴한다. 확인 창에서 탈퇴를 누른 뒤에만 부른다.
///
/// 내 정보 화면의 탈퇴와 같은 서버 함수(`delete-user`)를 쓴다. [owner] 가 아직
/// 로그인 계정이고 서버가 성공을 돌려줬을 때만 true 다. 다시 보내지 않는다.
///
/// 요청에는 확인을 누른 로그인의 토큰을 직접 싣는다(내 정보 화면의 탈퇴도 그렇게
/// 한다). SDK 에 맡기면, 토큰이 SDK 의 만료 여유 안일 때 SDK 가 토큰 갱신을 기다린
/// 뒤에 고른 토큰으로 나간다. 그 갱신이 일시 오류로 끝나고 그 사이 다른 계정이
/// 로그인했으면 그 계정의 토큰이고, 갱신이 거절돼 로그인이 끝났으면 공개 키다.
/// 토큰의 규칙은 [submitAgreement] 와 같다.
Future<bool> deleteOwnAccount(AuthOwner owner) async {
  final userId = owner.userId;
  if (userId == null || !await _owns(owner)) return false;
  final usable = await refreshShortLivedAccessToken(timeout: _requestTimeout);
  if (!await _owns(owner)) return false;
  if (!usable) {
    logger.e('Error refreshing the session before the account deletion');
    return false;
  }
  // 위 확인과 이 줄 사이에 await 가 없어야 한다.
  final token = owner.accessToken;
  if (token == null) return false;
  try {
    final response = await supabase.functions
        .invoke(
          'delete-user',
          body: {'userId': userId},
          headers: {'Authorization': 'Bearer $token'},
        )
        .timeout(_requestTimeout);
    if (!await _owns(owner)) return false;
    return response.status == 200;
  } catch (_) {
    logger.e('Error deleting the account before the agreement');
    return false;
  }
}
