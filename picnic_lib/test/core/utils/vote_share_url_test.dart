import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/core/config/environment.dart';
import 'package:picnic_lib/core/utils/deeplink.dart';

/// A shared vote link carries one destination for two readers. The app reads
/// the path `/vote/detail/{id}`; a desktop browser opens the whole URL.
/// The Branch host drops a path that is not a short link, so a desktop browser
/// ended on the vote list.
void main() {
  void config({required String web, required String appLink}) {
    Environment.initTestConfig({
      'app': {'web_domain': web, 'app_link_prefix': appLink},
    });
  }

  test('sends a desktop browser to the web host that has the redirect', () {
    config(
      web: 'https://www.picnic.fan',
      appLink: 'https://applink.picnic.fan',
    );
    expect(voteShareUrl(348), 'https://www.picnic.fan/vote/detail/348');
  });

  test('keeps the path that the app reads', () {
    config(
      web: 'https://www.picnic.fan',
      appLink: 'https://applink.picnic.fan',
    );
    expect(Uri.parse(voteShareUrl(348)).pathSegments, [
      'vote',
      'detail',
      '348',
    ]);
  });

  // ttja.net answers 404 for /vote/detail/{id}; its Branch host still opens
  // the home page. These apps keep the Branch host.
  for (final web in [
    'https://ttja.net',
    'https://www.ttja.net',
    'https://www.picnic.fan.evil.test',
    'https://picnic.fan',
    'http://www.picnic.fan',
    'www.picnic.fan',
    'test.example.com',
    '',
  ]) {
    test('keeps the app link host for web domain "$web"', () {
      config(web: web, appLink: 'https://applink.ttja.net');
      expect(voteShareUrl(7), 'https://applink.ttja.net/vote/detail/7');
    });
  }

  test('a trailing slash or path in the web domain does not break the URL', () {
    for (final web in [
      'https://www.picnic.fan/',
      'https://www.picnic.fan/ko',
    ]) {
      config(web: web, appLink: 'https://applink.picnic.fan');
      expect(voteShareUrl(5), 'https://www.picnic.fan/vote/detail/5');
    }
  });

  test('every vote share uses voteShareUrl', () {
    // A share handler that builds the address itself sends desktop browsers
    // to the Branch host again.
    final offenders = <String>[];
    var users = 0;
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (entity.path.endsWith('core/utils/deeplink.dart')) continue;
      final source = entity.readAsStringSync();
      if (RegExp(r'appLinkPrefix\}?/vote/detail').hasMatch(source)) {
        offenders.add(entity.path);
      }
      users += 'voteShareUrl('.allMatches(source).length;
    }
    expect(offenders, isEmpty);
    expect(users, 4);
  });
}
