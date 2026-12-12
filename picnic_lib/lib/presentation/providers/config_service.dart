import 'package:picnic_lib/core/utils/logger.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part '../../generated/providers/config_service.g.dart';

class ConfigService {
  final SupabaseClient _supabase;

  ConfigService(this._supabase);

  Future<String?> getConfig(String key) async {
    try {
      final response = await _supabase
          .from('config')
          .select('value')
          .eq('key', key)
          .maybeSingle();

      return response?['value'] as String?;
    } catch (e, s) {
      logger.e('Error fetching config: $e, $s');
      Sentry.captureException(
        e,
        stackTrace: s,
      );
      return null;
    }
  }

  Future<String?> fetchPatchUpdatePolicy() async {
    final row = await _supabase
        .from('config')
        .select('value')
        .eq('key', 'patch_update_policy')
        .maybeSingle();

    if (row == null) return null;
    // 값이 비어 있는 행은 기본 정책으로 처리합니다.
    return row['value'] as String? ?? '';
  }

  Stream<String?> streamConfig(String key) {
    return _supabase
        .from('config')
        .stream(primaryKey: ['key'])
        .eq('key', key)
        .map((event) =>
            event.isNotEmpty ? event.first['value'] as String? : null);
  }
}

@Riverpod(keepAlive: true)
ConfigService configService(Ref ref) {
  return ConfigService(supabase);
}
