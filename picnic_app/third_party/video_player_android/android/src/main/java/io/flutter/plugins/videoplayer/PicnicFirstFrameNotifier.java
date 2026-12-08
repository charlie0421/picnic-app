// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// PICNIC PATCH (not part of upstream video_player_android). See PICNIC_PATCH.md.

package io.flutter.plugins.videoplayer;

import androidx.annotation.NonNull;
import androidx.media3.common.Player;
import androidx.media3.exoplayer.ExoPlayer;
import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.MethodChannel;
import java.util.HashMap;
import java.util.Map;

/**
 * Sends {@code firstFrame {playerId}} to Dart once per texture player, when Media3 reports {@link
 * Player.Listener#onRenderedFirstFrame()}: the first video frame has been rendered into the
 * player's Flutter {@code SurfaceProducer} surface.
 *
 * <p>Media3 calls {@code onRenderedFirstFrame} again after a surface change (for example when the
 * app returns from background and the surface is recreated). The listener removes itself after the
 * first call, so only the genuine first frame is reported.
 *
 * <p>Answers {@code isSupported} with {@code true} so Dart can tell a patched binary from an
 * unpatched one. Listener callbacks run on the application looper (main thread), which is where
 * {@link MethodChannel#invokeMethod} must be called.
 */
final class PicnicFirstFrameNotifier {
  static final String CHANNEL = "fan.picnic/video_first_frame";

  @NonNull private final MethodChannel channel;

  PicnicFirstFrameNotifier(@NonNull BinaryMessenger messenger) {
    channel = new MethodChannel(messenger, CHANNEL);
    channel.setMethodCallHandler(
        (call, result) -> {
          if ("isSupported".equals(call.method)) {
            result.success(true);
          } else {
            result.notImplemented();
          }
        });
  }

  void detach() {
    channel.setMethodCallHandler(null);
  }

  void watch(@NonNull ExoPlayer exoPlayer, long playerId) {
    exoPlayer.addListener(
        new Player.Listener() {
          private boolean reported = false;

          @Override
          public void onRenderedFirstFrame() {
            if (reported) {
              return;
            }
            reported = true;
            exoPlayer.removeListener(this);
            Map<String, Object> args = new HashMap<>();
            args.put("playerId", playerId);
            channel.invokeMethod("firstFrame", args);
          }
        });
  }
}
