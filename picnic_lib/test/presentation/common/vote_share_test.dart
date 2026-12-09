import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  _Run startShare(WidgetTester tester, {http.Client Function()? client}) {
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
            onStart: () => events.add('start'),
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
  }) async {
    final run = startShare(tester, client: client);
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

  group('shareVote, image share', () {
    testWidgets('sends the capture with the same text as before', (
      tester,
    ) async {
      final temp = Directory.systemTemp.createTempSync('vote-share-test-');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        _pathProviderChannel,
        (call) async =>
            call.method == 'getTemporaryDirectory' ? temp.path : null,
      );
      addTearDown(() {
        messenger.setMockMethodCallHandler(_pathProviderChannel, null);
        if (temp.existsSync()) temp.deleteSync(recursive: true);
      });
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
