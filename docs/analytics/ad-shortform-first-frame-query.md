# Internal shortform ad: tap to first video frame (rendered estimate)

This document tells how to read the PICNIC app metric "time from the ad tap to
the first rendered video frame" in Sentry. The metric covers the internal
shortform ad (자체숏폼) in the free charge station, on Android and iOS.

### 중국 광고 첫 프레임 · 화면 표시 추정

광고 탭을 수락한 시점부터 첫 영상 프레임을 받은 뒤 해당 광고 화면의
렌더링이 끝난 시점까지 걸린 시간을 집계합니다. Sentry에서 국가가 중국으로
분류된 표본의 중앙값(P50), P90, 실제 표본 수를 앱 버전과 운영체제별로
확인할 수 있습니다. 표본이 0건이면 두 백분위 값은 비워 둡니다.
[Sentry에서 화면 표시 추정 열기][cn-first-frame]

[cn-first-frame]: https://icon-casting.sentry.io/explore/traces/?id=2900905&title=%EC%A4%91%EA%B5%AD%20%EA%B4%91%EA%B3%A0%20%EC%B2%AB%20%ED%94%84%EB%A0%88%EC%9E%84%20%C2%B7%20%ED%99%94%EB%A9%B4%20%ED%91%9C%EC%8B%9C%20%EC%B6%94%EC%A0%95&project=4507695242739712&statsPeriod=14d&mode=aggregate&query=user.geo.country_code%3ACN%20transaction%3Aad.shortform.first_frame%20span.op%3Aui.ad.shortform.first_frame.rendered_estimate&aggregateField=%7B%22groupBy%22%3A%22release%22%7D&aggregateField=%7B%22groupBy%22%3A%22os.name%22%7D&aggregateField=%7B%22yAxes%22%3A%5B%22p50%28span.duration%29%22%2C%22p90%28span.duration%29%22%5D%2C%22chartType%22%3A1%7D&aggregateField=%7B%22yAxes%22%3A%5B%22count_sample%28%29%22%5D%2C%22chartType%22%3A0%7D

> **What the value is.** The end time is the end of the raster-thread stage
> (`FramePhase.rasterFinish`) of one Flutter engine frame. The metric uses
> that time as an explicit estimate of screen time. It is **not** the time
> when the display physically showed the frame (strict presentation).
> Public `FrameTiming` has no field that says the frame was submitted. The
> metric does not guarantee that pixels were submitted in every case where
> the engine can discard a scene. Do not present a result as "observed screen
> display time". Call it "rendered estimate".

## What is measured

- **Start:** the tap that the ad session guard accepts. The app reads a
  monotonic clock (`Timeline.now`) before the login check, the daily limit
  check and the ad issue request (`ShortformInternalPlatform.runAdSession`).
- **End (`rendered_estimate`):** all of these must occur, for the same
  player:
  1. The native player reports its first real video frame.
     - Android: Media3 `onRenderedFirstFrame`. The frame is in the player's
       Flutter `SurfaceProducer` surface.
     - iOS: the first non-NULL pixel buffer that `FlutterTexture.copyPixelBuffer`
       gives to the engine.
  2. The player's `VideoPlayer` texture widget is attached on the ad route.
  3. After 1 and 2, the app requests a **new** Flutter frame. It identifies
     that frame by its engine frame number
     (`PlatformDispatcher.frameData.frameNumber`). In that frame, the texture
     box must be laid out with a non-zero size, and the ad route must be
     visible: top route, app `resumed`, full loading overlay hidden.
  4. The engine reports `FrameTiming` for **the same frame number**. The end
     time is `FramePhase.rasterFinish` of that frame (the end of its
     raster-thread stage).
- The app never pairs a timing of another frame number. If the engine reports
  only later frames, the app treats the requested frame as skipped and
  requests one more frame (at most 3 requests). A post-frame callback or the
  decoder signal alone never ends the measurement.
- The engine sends `FrameTiming` in batches (about every second in release
  builds). The app uses only the timestamps inside the report. The arrival
  time of the report is not part of the value.
- The app checks that the timing is in the same clock domain as its own clock.
  The begin-frame callback must be between `buildStart` and `buildFinish`, the
  post-frame callback must be after `buildFinish`, and the raster phases must
  be in order (tolerance 2 ms). If a check fails, the result is
  `timing_unavailable`.
- **Viewport size changes.** The engine can discard a whole scene when its
  layer tree size differs from the current surface size
  (`ShouldDiscardLayerTree`, for example during rotation or a window resize),
  and can still report raster timings for it. When the physical view size
  changes, the app drops the measured-frame candidates, the frame request in
  progress and any timings it has not paired yet. It keeps the native signal
  and the texture attachment. When the size has not changed for 300 ms, the
  app requests a new frame. If size changes drop measured frames more than 2
  times, the result is `timing_unavailable`. A metrics change with the same
  size (insets only) is ignored. This lowers the risk of pairing a discarded
  scene; it does not guarantee pixel submission.
- **The ad's own close confirmation.** The close prompt can open before the
  texture is attached, and it is still drawn during its reverse animation
  after it is popped. The app treats the time from the X tap to the dialog
  route's `completed` (end of the reverse animation) as the prompt window.
  A native signal, a texture attachment or a measured frame in that window,
  or a frame whose rasterization finished in that window, does not give
  `rendered_estimate`. If the user confirms the close at any point in that
  window, the result is `cancelled`. If the user continues and something
  came in the window, the result is `obscured`. If nothing came in the window,
  the measurement continues normally.
- Each accepted tap gives exactly one result. The app observes the app
  lifecycle from the tap, and removes the observer when the result is sent.
- Only the PICNIC app sends this metric (`AdFirstFrameTelemetry.enabled` in
  `picnic_app/lib/main.dart`). ttja sends nothing.

## Sentry fields

| Field | Value |
|---|---|
| transaction | `ad.shortform.first_frame` |
| `span.op` | `ui.ad.shortform.first_frame.<outcome>` (every outcome has a suffix; there is no op without a suffix) |
| `span.duration` | monotonic milliseconds from the tap to the result |
| `span.status` | `ok` for `rendered_estimate` only. `ok` means "the estimate completed", not "display observed". |
| tag `ad_first_frame.outcome` | same `<outcome>` value |
| tag `ad_first_frame.path` | `texture` |
| tag `ad_first_frame.measure` | `raster_finish_estimate` |
| `os.name` | `Android` or `iOS` (set by the app from the target platform) |
| `release`, `dist`, `environment` | the app's Sentry release values |

### Outcomes

| `<outcome>` | Meaning |
|---|---|
| `rendered_estimate` | The raster-thread stage of the new frame after the native signal ended while the ad was visible. Only this value has a meaningful duration distribution. |
| `preflight_rejected` | The preflight denied the ad: the user is not logged in, the server disabled the ad, or the hourly or daily limit is reached. |
| `preflight_failed` | The preflight could not decide, so the ad did not open: the limit check request failed (transport or server error, unreadable response), or the screen went away or a newer request replaced this one. This is an operational failure, not a denial. |
| `blocked` | Anti-abuse stopped the ad issue request. |
| `load_failed` | The "광고 로드에 실패했습니다" dialog appeared (issue, initialize, play or load watchdog failure). |
| `cancelled` | The user confirmed the ad close (X) before the result. This includes every case where the first frame, the texture attachment or the raster finish came in the close prompt window. |
| `back_navigation` | A pop that the ad page did not start (for example the Android back button) closed the ad route before the result. |
| `route_removed` | The ad route went away without a pop (another navigation replaced it) before the result. |
| `background` | The app went to `hidden`, `paused` or `detached` before the result. `inactive` alone does not end the measurement. |
| `obscured` | At the measured frame, another route, dialog or overlay covered the ad, or the app was not `resumed`. Also: something came in the close prompt window (including its reverse animation) and the user then continued playback. |
| `unsupported` | The binary has no native patch (for example an OTA patch on an older binary). |
| `no_signal` | The texture was attached and the binary is patched, but no native frame signal came within 20 seconds (watchdog). |
| `timing_unavailable` | The measured frame was found, but no matching raster timing came within 5 seconds, the clock-domain check failed, the engine gave no frame number, or view size changes dropped measured frames more than 2 times. |
| `error` | The ad session ended with an exception. |

If the user closes the ad, presses back or leaves the app after the measured
frame but before its timing report arrives, the app compares the two times.
If rasterization finished first, the result is `rendered_estimate`.
Otherwise the result is the close, back or background outcome.

## Privacy

The app sends this metric through a separate Sentry hub
(`AdFirstFrameSentry` in
`picnic_lib/lib/presentation/widgets/vote/store/free_charge_station/platforms/ad_first_frame_sentry.dart`).

- The separate hub has its own empty scope. The global scope (logged-in user,
  tags, extras, contexts, breadcrumbs, attachments) is not applied. Global
  event processors, integrations and the profiler do not run.
- Each metric gets a new trace ID and a new sample random value, also when
  two results are sent at the same time (the scope reset and the transaction
  start run one at a time). The metric is not linked to other events through
  the trace or the dynamic sampling context in the envelope header.
- The last and only `beforeSendTransaction` of the separate hub rebuilds the
  event from an allowlist. It removes user, request, extra, breadcrumbs,
  server name, device and app contexts, trace data and measurements. It drops
  the event if it has child spans or a parent span.
- The global `beforeSendTransaction` drops any transaction that has the metric
  marker, because its envelope header would use the global trace. Other
  transactions pass unchanged.
- The app logs nothing about the metric content.

The test
`picnic_lib/test/presentation/widgets/vote/store/free_charge_station/platforms/ad_first_frame_sentry_test.dart`
checks the final serialized envelope bytes with sentinel values.

## Queries

Use the `spans` dataset. Facts verified on the PICNIC production Sentry API:

- The `transactions` dataset returns HTTP 410.
- Filter the country with `user.geo.country_code:CN`. `geo.country_code:CN`
  returns zero rows on spans without an error.
- `os.name` grouping returns `Android` and `iOS` for app spans.
- Use `count_sample()` for the real number of received events. `count()`
  extrapolates from the sample rate.

Set these values first. Do not commit the token.

```sh
export SENTRY_AUTH_TOKEN=...      # read scope for the PICNIC org
export SENTRY_ORG=...             # same value as the Codemagic SENTRY_ORG
export SENTRY_PROJECT_ID=...      # numeric id of the PICNIC app project
export RELEASE='...'              # exact Sentry release of the patched binary
```

### Prefilter by release and OS

Read each release and OS separately. The saved view groups by both.
For the API examples below, filter by one release and one OS. Releases before the native patch
send nothing or only `unsupported`, and the two platforms have different
signal points (see "Accuracy limits"). Add both filters to every query:

```text
release:"$RELEASE" os.name:Android
release:"$RELEASE" os.name:iOS
```

### Pagination

The events API returns at most `per_page` rows (maximum 100). Read the `Link`
response header. If the `rel="next"` entry has `results="true"`, request the
next page with its `cursor` value. Stop when `results="false"`. Do not report
totals from the first page only.

```sh
cursor=''
while :; do
  resp=$(curl -sG -D /tmp/h.txt "https://sentry.io/api/0/organizations/$SENTRY_ORG/events/" \
    -H "Authorization: Bearer $SENTRY_AUTH_TOKEN" \
    --data-urlencode "dataset=spans" \
    --data-urlencode "project=$SENTRY_PROJECT_ID" \
    --data-urlencode "statsPeriod=14d" \
    --data-urlencode "query=transaction:ad.shortform.first_frame release:\"$RELEASE\" os.name:Android" \
    --data-urlencode "field=span.op" \
    --data-urlencode "field=user.geo.country_code" \
    --data-urlencode "field=count_sample()" \
    --data-urlencode "per_page=100" \
    ${cursor:+--data-urlencode "cursor=$cursor"})
  echo "$resp"
  next=$(grep -i '^link:' /tmp/h.txt | grep -o 'rel="next"; results="true"; cursor="[^"]*"' | sed 's/.*cursor="//; s/"$//')
  [ -z "$next" ] && break
  cursor=$next
done
```

### 1. Rendered estimate (not observed display): count, p50, p90

```sh
curl -sG "https://sentry.io/api/0/organizations/$SENTRY_ORG/events/" \
  -H "Authorization: Bearer $SENTRY_AUTH_TOKEN" \
  --data-urlencode "dataset=spans" \
  --data-urlencode "project=$SENTRY_PROJECT_ID" \
  --data-urlencode "statsPeriod=14d" \
  --data-urlencode "query=span.op:ui.ad.shortform.first_frame.rendered_estimate release:\"$RELEASE\" os.name:Android user.geo.country_code:CN" \
  --data-urlencode "field=count_sample()" \
  --data-urlencode "field=p50(span.duration)" \
  --data-urlencode "field=p90(span.duration)" \
  --data-urlencode "per_page=100"
```

Use **화면 표시 추정** as the Korean reporting label. Report both
percentiles with the received sample count for the same release and OS.

### 2. All outcomes: count by outcome

```sh
curl -sG "https://sentry.io/api/0/organizations/$SENTRY_ORG/events/" \
  -H "Authorization: Bearer $SENTRY_AUTH_TOKEN" \
  --data-urlencode "dataset=spans" \
  --data-urlencode "project=$SENTRY_PROJECT_ID" \
  --data-urlencode "statsPeriod=14d" \
  --data-urlencode "query=transaction:ad.shortform.first_frame release:\"$RELEASE\" os.name:Android user.geo.country_code:CN" \
  --data-urlencode "field=span.op" \
  --data-urlencode "field=count_sample()" \
  --data-urlencode "sort=-count_sample()" \
  --data-urlencode "per_page=100"
```

The suffix of `span.op` is the outcome. The completion rate of the estimate
for one release and OS is: `rendered_estimate` `count_sample()` / all
outcomes `count_sample()`. Report `timing_unavailable` and `no_signal`
separately; they are measurement gaps, not load failures. Report
`preflight_failed` separately from `preflight_rejected`; it counts failed
limit checks, not denials.

To query all countries, remove `user.geo.country_code:CN`. To count events
without a country, use `!has:user.geo.country_code`.

### Sampling

- Only sampled transactions arrive. The metric uses the app's
  `tracesSampleRate` (20 % in production at the time of writing).
- `count_sample()` is the received sample size. `count()` is about
  `count_sample() / tracesSampleRate` and is an extrapolation.
- Small samples give wide p90 intervals. Report the sample size with every
  percentile.

### Checks before you trust a result

1. Run query 2 without the country filter. If it returns no rows, check that
   the release has the native patch (see below) and that `tracesSampleRate` is
   above zero.
2. If `timing_unavailable` is a large share, check the engine frame-number and
   `FrameTiming` support on that release and OS before you use the
   distribution.
3. Compare `count_sample()` with the expected sample size. Do not report
   `count()` as a sample size.

## Country (Sentry geo) limitations

- The app sends no user, IP address or country. Sentry derives
  `user.geo.country_code` on the server from the upload request.
- On mobile, the upload goes through the native Sentry SDK. A delayed upload
  (offline cache) uses the network at upload time, not at measurement time. A
  VPN or proxy changes the country.
- If Sentry does not infer an address for an event (SDK, platform or project
  IP settings), the country is empty. Count these events with
  `!has:user.geo.country_code` and report them as "unknown".
- Verified on 2026-12-08: a read-only 14-day query returned 16 Android spans
  for `user.geo.country_code:CN !has:user.id !has:user.email !has:user.ip`
  (HTTP 200). This shows that country grouping works for anonymous Android
  spans. It does not show that this metric's events have arrived, and iOS is
  not verified.

## Strict presentation

The strict value would be the time when the display showed the frame. It is
not available within this texture renderer through public APIs:

- **Android:** Flutter composites the player's `SurfaceProducer` texture on
  its raster thread into its own surface. The system compositor then shows
  that surface. The present time of that surface (for example present fences
  or `EGL_ANDROID_get_frame_timestamps`) is inside the engine and is not
  exposed to Dart or plugins. `Window.OnFrameMetricsAvailableListener` reports
  the platform view hierarchy, not the Flutter surface.
- **iOS:** the engine presents through its Metal layer. The drawable present
  time is inside the engine and is not exposed to Dart or plugins.
- Getting the strict value needs an engine change or a different rendering
  pipeline (for example a native platform view player). This change does not
  do that. The app never captures or logs screen contents. Whether to build a
  strict measurement is a product decision; it does not change what this
  metric measures.

## Release requirement

The native patch is in `picnic_app/third_party/video_player_android` and
`picnic_app/third_party/video_player_avfoundation` (see their
`PICNIC_PATCH.md`). It needs a new store binary. A Shorebird OTA patch on an
older binary sends `unsupported` results only. Releases before this change send
nothing.

## Accuracy limits

- **Estimate versus display:** after `rasterFinish`, the system compositor
  shows the frame at a later vsync. The display time is later than the value.
- **No submission signal:** public `FrameTiming` reports the raster-thread
  stage, not whether the frame reached the screen. The viewport handling
  above removes known resize cases, but the metric does not guarantee that
  pixels were submitted for every possible discard.
- **Android engine-only redraws:** when a new texture frame arrives, the
  engine can redraw the last layer tree without a new Dart frame. The video
  can be on screen before the measured frame. The value can be later than the
  first display by about one frame or more.
- **iOS signal point:** the native signal comes after the engine took the first
  pixel buffer for a frame. The measured frame is a later frame. The value can
  be later than the first display by about one frame or more.
- **Clock checks:** the begin-frame and post-frame anchors run on the UI
  thread; other callbacks in the same frame can delay them. This does not move
  the end time, which comes from the engine timing.
- **Sampling:** see "Sampling".
- **Country:** see "Country (Sentry geo) limitations".
