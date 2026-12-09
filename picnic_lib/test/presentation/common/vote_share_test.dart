import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:picnic_lib/core/config/environment.dart';
import 'package:picnic_lib/presentation/common/vote_share.dart';

import '../../helpers/fake_share_platform.dart';
import '../../helpers/l10n_layout_matrix.dart';
import '../../helpers/test_app.dart';

const _pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');
const _imageOption = ValueKey('vote-share-mode-image');
const _linkOption = ValueKey('vote-share-mode-link');
const _grip = ValueKey('vote-share-sheet-grip');
const _branchLink = 'https://applink.picnic.fan/abc';
const _downloadLink = 'https://download.example/app';

/// The screen that shares a vote: it owns the widget that an image share
/// captures.
class _Host extends StatelessWidget {
  const _Host({required this.captureKey});

  final GlobalKey captureKey;

  @override
  Widget build(BuildContext context) => Center(
    child: RepaintBoundary(
      key: captureKey,
      child: const SizedBox(
        width: 120,
        height: 80,
        child: ColoredBox(color: Colors.teal),
      ),
    ),
  );
}

/// One call of [shareVote] that a test started and did not wait for.
class _Run {
  bool finished = false;
  Object? error;
}

/// A vote share used to send an image with the link in its text. KakaoTalk on
/// Android keeps only the image, so the link did not arrive there. The share
/// now asks first: an image share (as before) or a link share (text only).
void main() {
  final platform = installFakeSharePlatform();
  late List<String> events;
  late List<Map<String, dynamic>> branchData;
  late GlobalKey captureKey;
  late ValueNotifier<bool> hostVisible;

  setUp(() {
    platform.reset();
    platform.onShare = (_) => events.add('share');
    events = [];
    branchData = [];
    captureKey = GlobalKey();
    hostVisible = ValueNotifier(true);
    initTestEnvironment();
    Environment.initTestConfig({
      'app': {
        'web_domain': 'https://www.picnic.fan',
        'app_link_prefix': 'https://applink.picnic.fan',
        'download_link': _downloadLink,
      },
      'api_keys': {'branch': 'key'},
    });
  });

  tearDown(() => hostVisible.dispose());

  /// Branch answers [status]. With [gate], Branch answers after the gate.
  http.Client Function() branch({int status = 200, Future<void>? gate}) =>
      () => MockClient((request) async {
        events.add('branch');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        branchData.add(body['data'] as Map<String, dynamic>);
        if (gate != null) await gate;
        return status == 200
            ? http.Response('{"url":"$_branchLink"}', 200)
            : http.Response('error', status);
      });

  Future<void> pumpHost(
    WidgetTester tester, {
    Locale locale = const Locale('ko'),
    bool longestStrings = false,
    TextScaler? textScaler,
  }) async {
    await tester.pumpWidget(
      buildTestApp(
        ValueListenableBuilder<bool>(
          valueListenable: hostVisible,
          builder: (context, visible, _) =>
              visible ? _Host(captureKey: captureKey) : const SizedBox(),
        ),
        locale: locale,
        longestStrings: longestStrings,
        textScaler: textScaler,
      ),
    );
    // The localizations of some test cases load in a later frame.
    await tester.pumpAndSettle();
  }

  /// An image share writes the capture to the temporary directory.
  void mockTemporaryDirectory() {
    final temp = Directory.systemTemp.createTempSync('vote-share-test-');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      _pathProviderChannel,
      (call) async => call.method == 'getTemporaryDirectory' ? temp.path : null,
    );
    addTearDown(() {
      messenger.setMockMethodCallHandler(_pathProviderChannel, null);
      if (temp.existsSync()) temp.deleteSync(recursive: true);
    });
  }

  /// [onStart] runs after the `onStart` event is recorded.
  _Run startShare(
    WidgetTester tester, {
    http.Client Function()? client,
    VoidCallback? onStart,
  }) {
    final context = tester.element(find.byType(_Host));
    final run = _Run();
    http
        .runWithClient(
          () => shareVote(
            context,
            voteId: 348,
            captureKey: captureKey,
            title: '제목',
            message: '문구',
            hashtag: '#태그',
            onStart: () {
              events.add('start');
              onStart?.call();
            },
            onComplete: () => events.add('complete'),
          ),
          client ?? branch(),
        )
        .then<void>(
          (_) {
            run.finished = true;
          },
          onError: (Object error) {
            run.error = error;
            run.finished = true;
          },
        );
    return run;
  }

  /// Waits for [run]. An image share does real work (the capture, the file),
  /// so [realAsync] lets that work run between frames.
  Future<void> settle(
    WidgetTester tester,
    _Run run, {
    bool realAsync = false,
  }) async {
    for (var attempt = 0; attempt < 60 && !run.finished; attempt++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (realAsync) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
      }
    }
    await tester.pumpAndSettle();
    expect(run.finished, isTrue, reason: 'the share did not finish');
  }

  Future<_Run> startAndPick(
    WidgetTester tester,
    ValueKey<String> option, {
    http.Client Function()? client,
    VoidCallback? onStart,
  }) async {
    final run = startShare(tester, client: client, onStart: onStart);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(option));
    await tester.pumpAndSettle();
    return run;
  }

  group('showVoteShareModeSheet', () {
    Future<_Picked> open(WidgetTester tester) async {
      final picked = _Picked();
      unawaited(
        showVoteShareModeSheet(tester.element(find.byType(_Host))).then((mode) {
          picked.mode = mode;
          picked.closed = true;
        }),
      );
      await tester.pumpAndSettle();
      return picked;
    }

    testWidgets('offers the image share first and the link share second', (
      tester,
    ) async {
      await pumpHost(tester);
      await open(tester);

      for (final text in [
        '이미지로 공유',
        '이미지와 글을 함께 보냅니다',
        '링크로 공유',
        '투표로 바로 가는 링크를 보냅니다',
      ]) {
        expect(find.text(text), findsOneWidget);
      }
      expect(
        tester.getTopLeft(find.byKey(_imageOption)).dy,
        lessThan(tester.getTopLeft(find.byKey(_linkOption)).dy),
      );
    });

    // A Shorebird patch carries Dart code only. The store build keeps only
    // the icon font glyphs that its own code used, so an icon that is new in
    // a patch shows as an empty box. Asset files are in the store build.
    testWidgets('draws its icons from asset files, not from the icon font', (
      tester,
    ) async {
      await pumpHost(tester);
      await open(tester);

      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(Icon),
        ),
        findsNothing,
      );
      final assets = <String>{};
      for (final option in [_imageOption, _linkOption]) {
        final svg = tester.widget<SvgPicture>(
          find.descendant(
            of: find.byKey(option),
            matching: find.byType(SvgPicture),
          ),
        );
        final loader = svg.bytesLoader as SvgAssetLoader;
        expect(loader.packageName, 'picnic_lib');
        expect(loader.assetName, startsWith('assets/icons/'));
        expect(
          File(loader.assetName).existsSync(),
          isTrue,
          reason: loader.assetName,
        );
        assets.add(loader.assetName);
      }
      expect(assets, hasLength(2));
    });

    // The icons only decorate. A screen reader reads each option as a button
    // with its title and description, as with the icon font before.
    testWidgets('a screen reader gets each option as a button, not an image', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await pumpHost(tester);
        await open(tester);

        for (final option in [_imageOption, _linkOption]) {
          final data = tester
              .getSemantics(find.byKey(option))
              .getSemanticsData();
          expect(data.flagsCollection.isButton, isTrue);
          expect(data.flagsCollection.isImage, isFalse);
        }
      } finally {
        semantics.dispose();
      }
    });

    testWidgets('the image option answers image', (tester) async {
      await pumpHost(tester);
      final picked = await open(tester);

      await tester.tap(find.byKey(_imageOption));
      await tester.pumpAndSettle();

      expect(picked.closed, isTrue);
      expect(picked.mode, VoteShareMode.image);
      expect(find.byKey(_imageOption), findsNothing);
    });

    testWidgets('the link option answers link', (tester) async {
      await pumpHost(tester);
      final picked = await open(tester);

      await tester.tap(find.byKey(_linkOption));
      await tester.pumpAndSettle();

      expect(picked.closed, isTrue);
      expect(picked.mode, VoteShareMode.link);
    });

    testWidgets('a tap outside the sheet answers null', (tester) async {
      await pumpHost(tester);
      final picked = await open(tester);

      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      expect(picked.closed, isTrue);
      expect(picked.mode, isNull);
    });

    testWidgets('a drag down on the sheet answers null', (tester) async {
      await pumpHost(tester);
      final picked = await open(tester);

      await tester.drag(find.byKey(_imageOption), const Offset(0, 400));
      await tester.pumpAndSettle();

      expect(picked.closed, isTrue);
      expect(picked.mode, isNull);
    });

    // Large text on a short screen makes the options scroll. A drag on the
    // options then scrolls them, so the grip must stay out of the scroll.
    testWidgets('a drag down on the grip closes a sheet that must scroll', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.reset);
      await pumpHost(
        tester,
        locale: const Locale('vi'),
        longestStrings: true,
        textScaler: const TextScaler.linear(2.6),
      );
      final picked = await open(tester);
      final scrollable = tester.state<ScrollableState>(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(Scrollable),
        ),
      );
      expect(scrollable.position.maxScrollExtent, greaterThan(0));

      await tester.drag(find.byKey(_grip), const Offset(0, 500));
      await tester.pumpAndSettle();

      expect(picked.closed, isTrue);
      expect(picked.mode, isNull);
    });

    testWidgets('each option is at least as high as a tap target', (
      tester,
    ) async {
      await pumpHost(tester);
      await open(tester);

      for (final option in [_imageOption, _linkOption]) {
        expect(
          tester.getSize(find.byKey(option)).height,
          greaterThanOrEqualTo(48),
        );
      }
    });

    testWidgets('the options stay above the system bar at the bottom', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      tester.view.padding = const FakeViewPadding(bottom: 34);
      tester.view.viewPadding = const FakeViewPadding(bottom: 34);
      addTearDown(tester.view.reset);
      await pumpHost(tester);
      await open(tester);

      expect(
        tester.getBottomLeft(find.byKey(_linkOption)).dy,
        lessThanOrEqualTo(844 - 34),
      );
    });

    // The phone is narrow, the text is large and the translation is long.
    for (final l10nCase in l10nLayoutCases) {
      for (final scale in [1.0, 2.0, 2.6]) {
        testWidgets('fits a 320 wide screen in $l10nCase at scale $scale', (
          tester,
        ) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = const Size(320, 568);
          addTearDown(tester.view.reset);

          late _Picked picked;
          final overflows = await collectOverflows(() async {
            await pumpHost(
              tester,
              locale: l10nCase.locale,
              longestStrings: l10nCase.longest,
              textScaler: TextScaler.linear(scale),
            );
            picked = await open(tester);
          });

          expect(overflows, isEmpty);
          expect(tester.takeException(), isNull);
          // The last option is reachable, also when the sheet must scroll.
          await tester.ensureVisible(find.byKey(_linkOption));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(_linkOption));
          await tester.pumpAndSettle();
          expect(picked.mode, VoteShareMode.link);
        });
      }
    }
  });

  group('shareVote, link share', () {
    testWidgets('sends the message and the vote link as text only', (
      tester,
    ) async {
      await pumpHost(tester);
      final run = await startAndPick(tester, _linkOption);
      await settle(tester, run);

      expect(run.error, isNull);
      final params = platform.shares.single;
      expect(params.text, '문구\n$_branchLink');
      expect(params.subject, '문구');
      expect(params.files, isNull);
    });

    // On an iPad, the share sheet is a popover. Without a position, the share
    // fails with an error.
    testWidgets('gives the share sheet the position of the screen', (
      tester,
    ) async {
      await pumpHost(tester);
      final run = await startAndPick(tester, _linkOption);
      await settle(tester, run);

      expect(
        platform.shares.single.sharePositionOrigin,
        tester.getRect(find.byType(_Host)),
      );
    });

    testWidgets('measures the position when the share starts', (tester) async {
      addTearDown(tester.view.reset);
      final gate = Completer<void>();
      await pumpHost(tester);
      final run = await startAndPick(
        tester,
        _linkOption,
        client: branch(gate: gate.future),
      );

      tester.view.physicalSize = const Size(1800, 2400);
      await tester.pump();
      gate.complete();
      await settle(tester, run);

      expect(
        tester.getRect(find.byType(_Host)),
        const Rect.fromLTWH(0, 0, 600, 800),
      );
      expect(
        platform.shares.single.sharePositionOrigin,
        tester.getRect(find.byType(_Host)),
      );
    });

    testWidgets('points at the screen center when the screen left', (
      tester,
    ) async {
      final gate = Completer<void>();
      await pumpHost(tester);
      final run = await startAndPick(
        tester,
        _linkOption,
        client: branch(gate: gate.future),
      );

      hostVisible.value = false;
      await tester.pump();
      gate.complete();
      await settle(tester, run);

      expect(
        platform.shares.single.sharePositionOrigin,
        Rect.fromCenter(center: const Offset(400, 300), width: 1, height: 1),
      );
    });

    testWidgets('the link opens the vote and names it in the preview', (
      tester,
    ) async {
      await pumpHost(tester);
      final run = await startAndPick(tester, _linkOption);
      await settle(tester, run);

      final data = branchData.single;
      expect(data[r'$desktop_url'], 'https://www.picnic.fan/vote/detail/348');
      expect(data['title'], '제목');
      expect(data[r'$og_title'], '제목');
    });

    testWidgets('shows the loading state before it asks for the link', (
      tester,
    ) async {
      await pumpHost(tester);
      final run = await startAndPick(tester, _linkOption);
      await settle(tester, run);

      expect(events, ['start', 'branch', 'share', 'complete']);
    });

    testWidgets('keeps the loading state while the link is slow', (
      tester,
    ) async {
      final gate = Completer<void>();
      await pumpHost(tester);
      final run = await startAndPick(
        tester,
        _linkOption,
        client: branch(gate: gate.future),
      );
      await tester.pump(const Duration(seconds: 3));

      expect(events, ['start', 'branch']);
      expect(run.finished, isFalse);

      gate.complete();
      await settle(tester, run);
      expect(events, ['start', 'branch', 'share', 'complete']);
    });

    testWidgets('sends the download link when Branch fails', (tester) async {
      await pumpHost(tester);
      final run = await startAndPick(
        tester,
        _linkOption,
        client: branch(status: 500),
      );
      await settle(tester, run);

      expect(run.error, isNull);
      expect(platform.shares.single.text, '문구\n$_downloadLink');
      expect(events, ['start', 'branch', 'share', 'complete']);
    });

    testWidgets('ends the loading state when the share sheet throws', (
      tester,
    ) async {
      platform.error = PlatformException(code: 'share-failed');
      await pumpHost(tester);
      final run = await startAndPick(tester, _linkOption);
      await settle(tester, run);

      expect(run.error, isNull);
      expect(events, ['start', 'branch', 'share', 'complete']);
      expect(find.text('작업 수행 중 오류가 발생했습니다.'), findsOneWidget);
    });

    testWidgets('ends the loading state when the link request has a defect', (
      tester,
    ) async {
      await pumpHost(tester);
      final run = await startAndPick(
        tester,
        _linkOption,
        client: () => MockClient((request) async {
          events.add('branch');
          throw StateError('defect');
        }),
      );
      await settle(tester, run);

      expect(run.error, isStateError);
      expect(events, ['start', 'branch', 'complete']);
      expect(platform.shares, isEmpty);
    });
  });

  group('shareVote, no share', () {
    testWidgets('a closed sheet starts nothing', (tester) async {
      await pumpHost(tester);
      final run = startShare(tester);
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      await settle(tester, run);

      expect(run.error, isNull);
      expect(events, isEmpty);
      expect(branchData, isEmpty);
      expect(platform.shares, isEmpty);
    });

    for (final option in [_imageOption, _linkOption]) {
      testWidgets('a screen that left while the sheet was open shares '
          'nothing ($option)', (tester) async {
        await pumpHost(tester);
        final run = startShare(tester);
        await tester.pumpAndSettle();

        hostVisible.value = false;
        await tester.pump();
        await tester.tap(find.byKey(option));
        await tester.pumpAndSettle();
        await settle(tester, run);

        expect(run.error, isNull);
        expect(tester.takeException(), isNull);
        expect(events, isEmpty);
        expect(branchData, isEmpty);
        expect(platform.shares, isEmpty);
      });
    }

    // The capture needs the screen. Without this stop, the share reported a
    // capture failure for a screen that the user had left.
    testWidgets('an image share stops when the screen left while the link '
        'was created', (tester) async {
      final gate = Completer<void>();
      await pumpHost(tester);
      final run = await startAndPick(
        tester,
        _imageOption,
        client: branch(gate: gate.future),
      );
      expect(events, ['branch']);

      hostVisible.value = false;
      await tester.pump();
      gate.complete();
      await settle(tester, run, realAsync: true);

      expect(run.error, isNull);
      expect(events, ['branch']);
      expect(platform.shares, isEmpty);
      expect(find.byType(Dialog), findsNothing);
    });
  });

  group('shareVote, repeated taps', () {
    // An image share asks for the link before the loading state starts, so
    // the share button can be tapped again while Branch is slow.
    testWidgets('a second tap while the link is slow starts nothing', (
      tester,
    ) async {
      final gate = Completer<void>();
      await pumpHost(tester);
      final first = await startAndPick(
        tester,
        _imageOption,
        client: branch(gate: gate.future),
      );
      expect(events, ['branch']);

      final second = startShare(tester);
      await tester.pumpAndSettle();

      expect(find.byKey(_imageOption), findsNothing);
      expect(second.finished, isTrue);
      expect(second.error, isNull);
      expect(events, ['branch']);

      // End the first share without a capture.
      hostVisible.value = false;
      await tester.pump();
      gate.complete();
      await settle(tester, first, realAsync: true);
      expect(events, ['branch']);
    });

    testWidgets('the sheet opens again after a share ended', (tester) async {
      await pumpHost(tester);
      final closed = startShare(tester);
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      await settle(tester, closed);

      final failed = await startAndPick(
        tester,
        _linkOption,
        client: () => MockClient((request) async => throw StateError('defect')),
      );
      await settle(tester, failed);
      expect(failed.error, isStateError);

      final next = await startAndPick(tester, _linkOption);
      await settle(tester, next);
      expect(platform.shares, hasLength(1));
    });
  });

  group('voteShareOrigin', () {
    /// The test view is 800x600. [mediaWidth] is the width that MediaQuery
    /// tells the box.
    Future<BuildContext> pumpBox(
      WidgetTester tester,
      double left, {
      double mediaWidth = 800,
    }) async {
      late BuildContext boxContext;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: MediaQueryData(size: Size(mediaWidth, 600)),
            child: Stack(
              children: [
                Positioned(
                  left: left,
                  top: 100,
                  width: 200,
                  height: 100,
                  child: Builder(
                    builder: (context) {
                      boxContext = context;
                      return const SizedBox.expand();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      return boxContext;
    }

    testWidgets('is the part of the box that is on the screen', (tester) async {
      final context = await pumpBox(tester, -50);

      expect(voteShareOrigin(context), const Rect.fromLTWH(0, 100, 150, 100));
    });

    // On an iPad, FixedWidthLayout tells its 600pt column a narrower
    // MediaQuery. The box position is in view coordinates, so the screen is
    // the whole view.
    testWidgets('uses the view, not a narrower MediaQuery', (tester) async {
      final context = await pumpBox(tester, 450, mediaWidth: 400);

      expect(voteShareOrigin(context), const Rect.fromLTWH(450, 100, 200, 100));
    });

    testWidgets('is the screen center when the box is off the screen', (
      tester,
    ) async {
      final context = await pumpBox(tester, -500);

      expect(
        voteShareOrigin(context),
        Rect.fromCenter(center: const Offset(400, 300), width: 1, height: 1),
      );
    });
  });

  group('shareVote, image share', () {
    // An iPad can turn while Branch is slow. A position from before the turn
    // can be outside the screen, and the share then fails.
    testWidgets('measures the position when the share starts', (tester) async {
      mockTemporaryDirectory();
      addTearDown(tester.view.reset);
      final gate = Completer<void>();
      await pumpHost(tester);
      final run = await startAndPick(
        tester,
        _imageOption,
        client: branch(gate: gate.future),
      );

      tester.view.physicalSize = const Size(1800, 2400);
      await tester.pump();
      gate.complete();
      await settle(tester, run, realAsync: true);

      expect(
        tester.getRect(find.byType(_Host)),
        const Rect.fromLTWH(0, 0, 600, 800),
      );
      expect(
        platform.shares.single.sharePositionOrigin,
        tester.getRect(find.byType(_Host)),
      );
    });

    // The capture takes a moment after the loading starts. An iPad can also
    // turn in that moment.
    testWidgets('measures the position after the capture', (tester) async {
      mockTemporaryDirectory();
      addTearDown(tester.view.reset);
      await pumpHost(tester);
      final run = await startAndPick(
        tester,
        _imageOption,
        onStart: () => tester.view.physicalSize = const Size(1800, 2400),
      );
      await settle(tester, run, realAsync: true);

      expect(run.error, isNull);
      expect(
        tester.getRect(find.byType(_Host)),
        const Rect.fromLTWH(0, 0, 600, 800),
      );
      expect(
        platform.shares.single.sharePositionOrigin,
        tester.getRect(find.byType(_Host)),
      );
    });

    testWidgets('sends the capture with the same text as before', (
      tester,
    ) async {
      mockTemporaryDirectory();
      List<int>? fileHead;
      platform.onShare = (params) {
        events.add('share');
        fileHead = File(
          params.files!.single.path,
        ).readAsBytesSync().take(4).toList();
      };

      await pumpHost(tester);
      final run = await startAndPick(tester, _imageOption);
      await settle(tester, run, realAsync: true);

      expect(run.error, isNull);
      final params = platform.shares.single;
      expect(params.files, hasLength(1));
      expect(params.text, '문구\n #태그 $_branchLink     ');
      expect(params.subject, '문구');
      expect(params.sharePositionOrigin, tester.getRect(find.byType(_Host)));
      // PNG signature: the file is the capture.
      expect(fileHead, [0x89, 0x50, 0x4E, 0x47]);
      // As before: the link first, then the loading state and the capture.
      expect(events, ['branch', 'start', 'share', 'complete']);
      expect(
        branchData.single[r'$desktop_url'],
        'https://www.picnic.fan/vote/detail/348',
      );
    });
  });
}

class _Picked {
  bool closed = false;
  VoteShareMode? mode;
}
