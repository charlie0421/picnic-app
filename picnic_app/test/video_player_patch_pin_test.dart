import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/core/services/video_first_frame_channel.dart';

/// 자체숏폼 "탭 → 첫 영상 프레임" 계측의 릴리스 배선을 고정한다.
///
/// 패치는 `third_party/video_player_*` 의 로컬 복사본에 있다
/// (`PICNIC_PATCH.md`). `flutter pub upgrade` 나 override 삭제로 pub.dev 판이
/// 다시 잡히면 앱은 그대로 돌지만 계측은 조용히 `unsupported` 가 된다. 이
/// 테스트가 그걸 잡는다. 업스트림 버전을 올릴 때는 [pinned] 를 같이 바꾼다.
void main() {
  const pinned = '2.9.4';
  const packages = ['video_player_android', 'video_player_avfoundation'];

  String read(String path) => File(path).readAsStringSync();

  /// pubspec.lock 의 `  <name>:` 블록.
  String lockBlock(String lock, String name) {
    final lines = lock.split('\n');
    final start = lines.indexOf('  $name:');
    expect(start, isNonNegative, reason: '$name 이 pubspec.lock 에 없다');
    final block = <String>[];
    for (var i = start + 1; i < lines.length; i++) {
      final l = lines[i];
      if (l.startsWith('  ') && !l.startsWith('   ')) break;
      if (l.trim().isEmpty) break;
      block.add(l);
    }
    return block.join('\n');
  }

  for (final name in packages) {
    test('$name resolves to the pinned local patch $pinned', () {
      final pubspec = read('pubspec.yaml');
      expect(
        pubspec,
        contains('    $name:\n        path: third_party/$name\n'),
        reason: 'dependency_overrides 의 로컬 패치 경로',
      );

      final block = lockBlock(read('pubspec.lock'), name);
      expect(block, contains('source: path'));
      expect(block, contains('path: "third_party/$name"'));
      expect(block, contains('version: "$pinned"'));

      final vendored = read('third_party/$name/pubspec.yaml');
      expect(vendored, contains('name: $name'));
      expect(vendored, contains('version: $pinned'));
      expect(File('third_party/$name/LICENSE').existsSync(), isTrue);
      expect(File('third_party/$name/PICNIC_PATCH.md').existsSync(), isTrue);
    });
  }

  test('Android patch reports Media3 onRenderedFirstFrame once per player', () {
    const dir =
        'third_party/video_player_android/android/src/main/java/io/flutter/plugins/videoplayer';
    final notifier = read('$dir/PicnicFirstFrameNotifier.java');
    expect(notifier, contains('"${VideoFirstFrameChannel.channelName}"'));
    expect(notifier, contains('public void onRenderedFirstFrame()'));
    expect(notifier, contains('exoPlayer.removeListener(this)'));
    expect(notifier, contains('invokeMethod("firstFrame", args)'));
    expect(notifier, contains('"isSupported"'));

    final plugin = read('$dir/VideoPlayerPlugin.java');
    expect(
      plugin,
      contains('firstFrameNotifier.watch(videoPlayer.getExoPlayer(), id)'),
    );
    expect(plugin, contains('new PicnicFirstFrameNotifier('));
  });

  test('iOS patch reports the first real FlutterTexture pixel buffer', () {
    const dir =
        'third_party/video_player_avfoundation/darwin/video_player_avfoundation/Sources/video_player_avfoundation';
    final texture = read('$dir/FVPTextureBasedVideoPlayer.m');
    expect(texture, contains('- (CVPixelBufferRef)copyPixelBuffer'));
    expect(
      texture,
      contains('if (buffer && !self.picnicFirstPixelBufferReported)'),
    );
    final header = read(
      '$dir/include/video_player_avfoundation/FVPTextureBasedVideoPlayer.h',
    );
    expect(header, contains('picnicOnFirstPixelBuffer'));

    final plugin = read('$dir/FVPVideoPlayerPlugin.m');
    expect(plugin, contains('@"${VideoFirstFrameChannel.channelName}"'));
    expect(plugin, contains('player.picnicOnFirstPixelBuffer = '));
    expect(plugin, contains('@"isSupported"'));
  });

  test('only the PICNIC app turns the telemetry on', () {
    expect(
      read('lib/main.dart'),
      contains('AdFirstFrameTelemetry.enabled = true;'),
    );
    expect(
      read('../ttja_app/lib/main.dart'),
      isNot(contains('AdFirstFrameTelemetry')),
    );
    expect(read('../ttja_app/pubspec.yaml'), isNot(contains('third_party/')));
  });
}
