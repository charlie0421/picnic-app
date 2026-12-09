import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/core/utils/shorebird_utils.dart';

void main() {
  group('ShorebirdUtils', () {
    test('isPatchingAvailable returns true on non-web platform', () async {
      final available = await ShorebirdUtils.isPatchingAvailable();
      expect(available, isTrue);
    });
  });
}
