import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:picnic_lib/core/config/environment.dart';
import 'package:picnic_lib/data/models/vote/vote.dart';
import 'package:picnic_lib/presentation/common/share_section.dart';
import 'package:picnic_lib/presentation/widgets/vote/voting/voting_complete.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../../../helpers/fake_share_platform.dart';
import '../../../../helpers/mock_data.dart';
import '../../../../helpers/mock_supabase.dart';
import '../../../../helpers/test_app.dart';
import '../../../../helpers/test_environment.dart';

/// The vote complete dialog can close (system back) while a link share
/// waits for Branch. The share ends later and must not touch the closed
/// dialog.
void main() {
  final platform = installFakeSharePlatform();

  setUpAll(() {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  setUp(() {
    platform.reset();
    setupMockSupabase({});
    initTestEnvironment();
    initTestColors();
    Environment.initTestConfig({
      'app': {
        'web_domain': 'https://www.picnic.fan',
        'app_link_prefix': 'https://applink.picnic.fan',
        'download_link': 'https://download.example/app',
      },
      'api_keys': {'branch': 'key'},
    });
  });

  tearDown(tearDownMockSupabase);

  Future<void> pumpFrames(WidgetTester tester) async {
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('a link share that ends after the dialog closed does not '
      'touch the dialog', (tester) async {
    tester.view.physicalSize = const Size(1125, 2436);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    // The dialog has images and timers that the test does not load.
    final errors = <FlutterErrorDetails>[];
    final original = FlutterError.onError;
    FlutterError.onError = (details) {
      final text = details.exception.toString();
      if (text.contains('overflowed') ||
          text.contains('LateInitializationError') ||
          text.contains('Unable to load asset')) {
        return;
      }
      errors.add(details);
    };

    try {
      final VoteModel vote = MockData.vote(id: 1, titleKo: '테스트 투표');
      final VoteItemModel item = MockData.voteItem(
        artist: MockData.artist(
          nameKo: '지민',
          artistGroup: MockData.artistGroup(nameKo: 'BTS'),
        ),
      );
      await tester.pumpWidget(
        buildTestApp(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showVotingCompleteDialog(
                context: context,
                voteModel: vote,
                voteItemModel: item,
                result: {
                  'addedVoteTotal': 10,
                  'votePickId': 'test-pick-id',
                  'updatedAt': DateTime.now().toIso8601String(),
                  'existingVoteTotal': 100,
                  'updatedVoteTotal': 110,
                },
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      final gate = Completer<void>();
      final shareButton = find
          .descendant(
            of: find.byType(ShareSection),
            matching: find.byType(ElevatedButton),
          )
          .last;
      await tester.ensureVisible(shareButton);
      await tester.pump();
      // The share asks Branch in the zone of the tap.
      await http.runWithClient(
        () => tester.tap(shareButton),
        () => MockClient((request) async {
          await gate.future;
          return http.Response('{"url":"https://applink.picnic.fan/a"}', 200);
        }),
      );
      // The dialog animates without end, so frames are pumped one by one.
      await pumpFrames(tester);
      await tester.tap(find.byKey(const ValueKey('vote-share-mode-link')));
      await pumpFrames(tester);

      // System back closes the dialog while Branch is slow.
      await tester.binding.handlePopRoute();
      await pumpFrames(tester);
      expect(find.byType(VotingCompleteDialog), findsNothing);

      gate.complete();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      expect(platform.shares, hasLength(1));
      expect(tester.takeException(), isNull);
      expect(errors, isEmpty);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 31));
    } finally {
      FlutterError.onError = original;
    }
  });
}
