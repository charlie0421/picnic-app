# PICNIC local patch — video_player_android 2.9.4

This directory is a copy of the pub.dev package `video_player_android` **2.9.4**
(BSD-3-Clause, see `LICENSE` and `AUTHORS`; upstream copyright is kept in every
file). `picnic_app/pubspec.yaml` uses it through `dependency_overrides`. Only
`picnic_app` uses it. `ttja_app` and `picnic_lib` tests keep the pub.dev package.

Excluded from the copy: `android/build/`, `example/`, `test/`.

## Change

The patch adds a first-rendered-frame signal for texture players. It changes no
playback behavior.

| File | Change |
|---|---|
| `android/src/main/java/io/flutter/plugins/videoplayer/PicnicFirstFrameNotifier.java` | New. Adds a Media3 `Player.Listener`. On the first `onRenderedFirstFrame()` it removes itself and calls `firstFrame {playerId}` on the `fan.picnic/video_first_frame` method channel. It answers `isSupported` with `true`. |
| `android/src/main/java/io/flutter/plugins/videoplayer/VideoPlayerPlugin.java` | Creates the notifier on attach, removes it on detach. Calls `watch(...)` in `createForTextureView`. Each change has a `PICNIC PATCH` comment. |

Platform-view players get no signal. The PICNIC app uses the default texture view.

## Update procedure

1. Copy the new upstream version here. Do not edit the pub cache.
2. Apply the two `PICNIC PATCH` changes again.
3. Update the version in `picnic_app/test/video_player_patch_pin_test.dart`.
4. Run that test, then make a native build. The change needs a new store
   binary. Shorebird OTA cannot deliver it.
