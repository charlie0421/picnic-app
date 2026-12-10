import 'package:picnic_lib/core/utils/logger.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart' as shorebird;
import 'package:universal_platform/universal_platform.dart';

final updater = shorebird.ShorebirdUpdater();

class ShorebirdUtils {
  /// Shorebird 패치 사용 가능 여부 확인
  static Future<bool> isPatchingAvailable() async {
    if (UniversalPlatform.isWeb) {
      return false;
    }
    return true;
  }

  static Future<shorebird.Patch?> checkPatch() async {
    try {
      final patch = await updater.readCurrentPatch();
      logger.i('📋 현재 패치 상태: ${patch?.number ?? "패치 없음"}');
      return patch;
    } catch (e, stackTrace) {
      logger.e('❌ Shorebird 패치 정보 읽기 중 오류 발생: $e', stackTrace: stackTrace);
      return null;
    }
  }
}
