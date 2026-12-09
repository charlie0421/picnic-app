import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/core/config/environment.dart';
import 'package:picnic_lib/core/utils/vote_share_util.dart';
import 'package:share_plus/share_plus.dart';

import '../../helpers/fake_share_platform.dart';
import '../../helpers/test_app.dart';

/// A share with an image attached loses its text in some messengers
/// (KakaoTalk on Android keeps only the image), and the vote link is in that
/// text. A link share sends text only, so the link always arrives.
void main() {
  final platform = installFakeSharePlatform();

  setUp(() {
    platform.reset();
    Environment.initTestConfig({
      'app': {'download_link': 'https://download.example/app'},
    });
  });

  group('linkShareText', () {
    test('puts the link on its own line after the message', () {
      expect(ShareUtils.linkShareText('제목', 'https://a/b'), '제목\nhttps://a/b');
    });

    test('a blank message leaves only the link', () {
      for (final blank in ['', '   ', '\n']) {
        expect(
          ShareUtils.linkShareText(blank, 'https://a/b'),
          'https://a/b',
          reason: '"$blank"',
        );
      }
    });

    // The first line is the same message as in the image share.
    test('keeps the message as it is', () {
      expect(
        ShareUtils.linkShareText(' 제목 ', 'https://a/b'),
        ' 제목 \nhttps://a/b',
      );
    });
  });

  group('shareLink', () {
    test('sends the message and the link as text, without a file', () async {
      await ShareUtils.shareLink(message: '제목', link: 'https://a/b');

      final params = platform.shares.single;
      expect(params.text, '제목\nhttps://a/b');
      expect(params.subject, '제목');
      expect(params.files, isNull);
      expect(params.uri, isNull);
    });

    test('sends the message as the subject as it is', () async {
      await ShareUtils.shareLink(message: ' 제목 ', link: 'https://a/b');

      expect(platform.shares.single.subject, ' 제목 ');
    });

    // On an iPad, the share sheet is a popover. Without a position, the share
    // fails.
    test('gives the share sheet its position', () async {
      const origin = Rect.fromLTWH(10, 20, 30, 40);
      await ShareUtils.shareLink(
        message: '제목',
        link: 'https://a/b',
        sharePositionOrigin: origin,
      );

      expect(platform.shares.single.sharePositionOrigin, origin);
    });

    test('uses the download link when there is no link', () async {
      await ShareUtils.shareLink(message: '제목');

      expect(platform.shares.single.text, '제목\nhttps://download.example/app');
    });

    test('a blank message sends the link without a subject', () async {
      await ShareUtils.shareLink(message: ' ', link: 'https://a/b');

      final params = platform.shares.single;
      expect(params.text, 'https://a/b');
      expect(params.subject, isNull);
    });

    test('answers true when the user picked a share target', () async {
      platform.result = const ShareResult('target', ShareResultStatus.success);

      expect(
        await ShareUtils.shareLink(message: '제목', link: 'https://a/b'),
        isTrue,
      );
    });

    test('answers false when the user closed the share sheet', () async {
      platform.result = const ShareResult('', ShareResultStatus.dismissed);

      expect(
        await ShareUtils.shareLink(message: '제목', link: 'https://a/b'),
        isFalse,
      );
    });

    test('answers false when the share sheet throws', () async {
      platform.error = PlatformException(code: 'share-failed');

      expect(
        await ShareUtils.shareLink(message: '제목', link: 'https://a/b'),
        isFalse,
      );
      expect(platform.shares, hasLength(1));
    });

    testWidgets('shows the failure dialog when the share sheet throws', (
      tester,
    ) async {
      initTestEnvironment();
      await tester.pumpWidget(buildTestApp(const SizedBox()));
      platform.error = PlatformException(code: 'share-failed');

      final shared = await ShareUtils.shareLink(
        message: '제목',
        link: 'https://a/b',
      );
      await tester.pumpAndSettle();

      expect(shared, isFalse);
      expect(find.text('작업 수행 중 오류가 발생했습니다.'), findsOneWidget);
    });
  });
}
