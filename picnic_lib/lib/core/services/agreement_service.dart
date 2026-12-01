import 'package:picnic_lib/core/services/auth/auth_owner.dart';
import 'package:picnic_lib/core/utils/logger.dart';
import 'package:picnic_lib/supabase_options.dart';

enum AgreementResult {
  /// 이번에 저장했고, 다시 읽은 값이 같다.
  stored,

  /// 이미 저장된 동의가 있다. 그 시각을 바꾸지 않았다.
  alreadyAgreed,

  /// 저장하지 못했거나 저장을 확인하지 못했다.
  failed,

  /// 동의 화면을 연 계정이 더 이상 로그인 계정이 아니다.
  accountChanged,
}

/// [owner] 의 약관·개인정보 동의를 저장하고, 저장된 값을 다시 읽어 확인한다
/// (PICNIC-3353).
///
/// 처음 저장된 시각을 덮어쓰지 않는다. 확인에 실패한 뒤 다시 시도하면 이미 저장된
/// 행을 읽어 [AgreementResult.alreadyAgreed] 가 된다. `storedAt` 은 저장된 동의
/// 시각이고 [AgreementResult.stored] 일 때만 있다.
Future<({AgreementResult result, DateTime? storedAt})> submitAgreement(
  AuthOwner owner,
) async {
  final userId = owner.userId;
  if (userId == null || !await owner.stillCurrent() || !owner.isCurrent) {
    return _result(AgreementResult.accountChanged);
  }
  try {
    final written = await supabase
        .from('user_agreement')
        .upsert(
          {'id': userId, 'terms': 'now', 'privacy': 'now'},
          onConflict: 'id',
          ignoreDuplicates: true,
        )
        .select('id,terms,privacy');
    if (!await owner.stillCurrent() || !owner.isCurrent) {
      return _result(AgreementResult.accountChanged);
    }

    final stored = await supabase
        .from('user_agreement')
        .select('id,terms,privacy')
        .eq('id', userId)
        .maybeSingle();
    if (!await owner.stillCurrent() || !owner.isCurrent) {
      return _result(AgreementResult.accountChanged);
    }

    if (!_isAgreementOf(userId, stored)) {
      logger.e('User agreement was not stored');
      return _result(AgreementResult.failed);
    }
    // ignoreDuplicates: 이미 행이 있으면 아무 행도 돌려주지 않는다.
    if (written.isEmpty) return _result(AgreementResult.alreadyAgreed);

    final row = written.length == 1 ? written.single : null;
    if (!_isAgreementOf(userId, row) ||
        row!['terms'] != stored!['terms'] ||
        row['privacy'] != stored['privacy']) {
      logger.e('User agreement differs from what was written');
      return _result(AgreementResult.failed);
    }
    return (
      result: AgreementResult.stored,
      storedAt: DateTime.tryParse('${stored['terms']}'),
    );
  } catch (e, s) {
    logger.e('Error setting user agreement', error: e, stackTrace: s);
    return _result(AgreementResult.failed);
  }
}

({AgreementResult result, DateTime? storedAt}) _result(AgreementResult r) =>
    (result: r, storedAt: null);

bool _isAgreementOf(String userId, Map<String, dynamic>? row) =>
    row != null &&
    row['id'] == userId &&
    row['terms'] != null &&
    row['privacy'] != null;
