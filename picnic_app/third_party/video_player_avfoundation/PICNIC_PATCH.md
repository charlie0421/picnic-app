# PICNIC local patch — video_player_avfoundation 2.9.4

This directory is a copy of the pub.dev package `video_player_avfoundation`
**2.9.4** (BSD-3-Clause, see `LICENSE` and `AUTHORS`; upstream copyright is kept
in every file). `picnic_app/pubspec.yaml` uses it through `dependency_overrides`.
Only `picnic_app` uses it. `ttja_app` and `picnic_lib` tests keep the pub.dev
package.

Excluded from the copy: `example/`, `test/`, `darwin/RunnerTests/`.

## Change

The patch adds a first-pixel-buffer signal for texture players. It changes no
playback behavior.

| File | Change |
|---|---|
| `.../include/video_player_avfoundation/FVPTextureBasedVideoPlayer.h` | Adds the atomic block property `picnicOnFirstPixelBuffer`. |
| `.../FVPTextureBasedVideoPlayer.m` | In `copyPixelBuffer`, the first time a real (non-NULL) pixel buffer comes from `AVPlayerItemVideoOutput`, it calls the block once on the main queue. `disposeWithError:` clears the block. |
| `.../FVPVideoPlayerPlugin.m` | Creates the `fan.picnic/video_first_frame` method channel (answers `isSupported` with `true`). In `createTexturePlayerWithOptions:` it sets the block to send `firstFrame {playerId}`. |

The engine calls `copyPixelBuffer` only while the `Texture` widget is in the
layer tree. So the signal comes after the widget is on screen, and the first
non-NULL buffer is the first video frame that Flutter composites.

Platform-view players get no signal. The PICNIC app uses the default texture view.

## Update procedure

1. Copy the new upstream version here. Do not edit the pub cache.
2. Apply the three `PICNIC PATCH` changes again.
3. Update the version in `picnic_app/test/video_player_patch_pin_test.dart`.
4. Run that test, then make a native iOS build (`pod install` runs during the
   build). The change needs a new store binary. Shorebird OTA cannot deliver it.
