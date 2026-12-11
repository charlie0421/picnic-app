import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/presentation/providers/config_service.dart';

import '../../helpers/mocks/mock_supabase.dart';

ConfigService _service({Map<String, dynamic>? row, Object? error}) {
  final client = FakeSupabaseClient();
  client.setTable('config', (query) {
    query.setSelectResult('value', (filter) {
      filter.singleResult = row;
      filter.singleError = error;
    });
  });
  return ConfigService(client);
}

void main() {
  test('returns the raw policy as stored', () async {
    const raw = ' {"mode":"silent"} ';
    expect(await _service(row: {'value': raw}).fetchPatchUpdatePolicy(), raw);
  });

  test('returns null for a missing row', () async {
    expect(await _service().fetchPatchUpdatePolicy(), isNull);
  });

  test('returns an empty value for a row with SQL NULL', () async {
    expect(await _service(row: {'value': null}).fetchPatchUpdatePolicy(), '');
  });

  test('propagates query failures', () async {
    final failure = StateError('DB unavailable');
    await expectLater(
      _service(error: failure).fetchPatchUpdatePolicy(),
      throwsA(same(failure)),
    );
  });
}
