import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/core/services/video_first_frame_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const methodChannel = MethodChannel('test/video_first_frame');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(methodChannel, null));

  test('channel name matches the native patches', () {
    expect(VideoFirstFrameChannel.channelName, 'fan.picnic/video_first_frame');
  });

  test('isSupported is false when the plugin is missing', () async {
    messenger.setMockMethodCallHandler(
      methodChannel,
      (call) async => throw MissingPluginException(),
    );
    final c = VideoFirstFrameChannel(channel: methodChannel);
    expect(await c.isSupported(), isFalse);
  });

  test('isSupported is false when the plugin answers null', () async {
    messenger.setMockMethodCallHandler(methodChannel, (call) async => null);
    final c = VideoFirstFrameChannel(channel: methodChannel);
    expect(await c.isSupported(), isFalse);
  });

  test('isSupported is true when the patched plugin answers', () async {
    messenger.setMockMethodCallHandler(
      methodChannel,
      (call) async => call.method == 'isSupported' ? true : null,
    );
    final c = VideoFirstFrameChannel(channel: methodChannel);
    expect(await c.isSupported(), isTrue);
  });

  test('watch yields only the requested player, once', () async {
    var now = const Duration(seconds: 1);
    final c = VideoFirstFrameChannel(channel: methodChannel, now: () => now);
    final got = <VideoFirstFrameEvent>[];
    final sub = c.watch(7).listen(got.add);
    await Future<void>.delayed(Duration.zero);

    await c.debugDeliver(3);
    now = const Duration(seconds: 2);
    await c.debugDeliver(7);
    await c.debugDeliver(7); // 중복
    await Future<void>.delayed(Duration.zero);

    expect(got, hasLength(1));
    expect(got.single.playerId, 7);
    expect(got.single.receivedAt, const Duration(seconds: 2));
    await sub.cancel();
  });

  test('an event that arrived before watch() is replayed', () async {
    var now = const Duration(milliseconds: 500);
    final c = VideoFirstFrameChannel(channel: methodChannel, now: () => now);
    await c.debugDeliver(9); // Android: initialize 중 먼저 렌더
    now = const Duration(seconds: 3);
    final e = await c.watch(9).first;
    expect(e.receivedAt, const Duration(milliseconds: 500));
  });

  test('the replay buffer is bounded', () async {
    final c = VideoFirstFrameChannel(channel: methodChannel, recentCapacity: 2);
    await c.debugDeliver(1);
    await c.debugDeliver(2);
    await c.debugDeliver(3);
    final got = <int>[];
    final sub = c.watch(1).listen((e) => got.add(e.playerId));
    await Future<void>.delayed(Duration.zero);
    expect(got, isEmpty, reason: '오래된 항목은 버려진다');
    await sub.cancel();
  });

  test('malformed native calls are ignored', () async {
    final c = VideoFirstFrameChannel(channel: methodChannel);
    final got = <int>[];
    final sub = c.watch(5).listen((e) => got.add(e.playerId));
    await Future<void>.delayed(Duration.zero);
    await messenger.handlePlatformMessage(
      methodChannel.name,
      methodChannel.codec.encodeMethodCall(
        const MethodCall('firstFrame', {'playerId': '5'}),
      ),
      (_) {},
    );
    await Future<void>.delayed(Duration.zero);
    expect(got, isEmpty);
    await sub.cancel();
  });
}
