// ignore: depend_on_referenced_packages
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';

/// Records what `SharePlus.instance` sends to the platform share sheet.
///
/// `SharePlus.instance` keeps the platform that is current at its first use.
/// A test file installs one fake before the first share and calls [reset]
/// before each test.
class FakeSharePlatform extends SharePlatform {
  final shares = <ShareParams>[];

  /// What the share sheet answers.
  ShareResult result = const ShareResult('', ShareResultStatus.success);

  /// When not null, the share sheet throws this.
  Object? error;

  /// Runs when a share arrives, before the answer. A share with a file
  /// deletes the file after the answer, so a test reads the file here.
  void Function(ShareParams params)? onShare;

  @override
  Future<ShareResult> share(ShareParams params) async {
    shares.add(params);
    onShare?.call(params);
    final failure = error;
    if (failure != null) throw failure;
    return result;
  }

  void reset() {
    shares.clear();
    result = const ShareResult('', ShareResultStatus.success);
    error = null;
    onShare = null;
  }
}

FakeSharePlatform installFakeSharePlatform() {
  final platform = FakeSharePlatform();
  SharePlatform.instance = platform;
  return platform;
}
