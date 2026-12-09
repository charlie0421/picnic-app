import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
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
    // Uri.origin throws for these; a share must not stop.
    '//www.picnic.fan',
    'ftp://www.picnic.fan',
    'https:///vote',
    'https://www.picnic.fan:8443',
    ':::',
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

  test('the Branch request carries the address as its desktop URL', () async {
    Environment.initTestConfig({
      'app': {
        'web_domain': 'https://www.picnic.fan',
        'app_link_prefix': 'https://applink.picnic.fan',
      },
      'api_keys': {'branch': 'key'},
    });
    final bodies = <Map<String, dynamic>>[];
    final link = await http.runWithClient(
      () => createShareLink('title', voteShareUrl(348)),
      () => MockClient((request) async {
        bodies.add(jsonDecode(request.body) as Map<String, dynamic>);
        return http.Response('{"url":"https://applink.picnic.fan/x"}', 200);
      }),
    );

    expect(link, 'https://applink.picnic.fan/x');
    expect(
      (bodies.single['data'] as Map)[r'$desktop_url'],
      'https://www.picnic.fan/vote/detail/348',
    );
  });

  // A messenger builds its preview card from the link's Open Graph title.
  // Without `$og_title`, Branch takes the title of the web page, and that
  // title does not name the vote.
  group('preview title', () {
    Future<Map<String, dynamic>> branchData(
      Future<String?> Function() request,
    ) async {
      Environment.initTestConfig({
        'api_keys': {'branch': 'key'},
      });
      final bodies = <Map<String, dynamic>>[];
      await http.runWithClient(
        request,
        () => MockClient((request) async {
          bodies.add(jsonDecode(request.body) as Map<String, dynamic>);
          return http.Response('{"url":"https://applink.picnic.fan/x"}', 200);
        }),
      );
      return bodies.single['data'] as Map<String, dynamic>;
    }

    test('the Branch request carries the trimmed preview title', () async {
      final data = await branchData(
        () => createShareLink('title', 'https://a/b', ogTitle: ' 제목 '),
      );
      expect(data[r'$og_title'], '제목');
    });

    test('a request without a preview title has no og title key', () async {
      final data = await branchData(
        () => createShareLink('title', 'https://a/b'),
      );
      expect(data.containsKey(r'$og_title'), isFalse);
    });

    test('a blank preview title is not sent', () async {
      for (final blank in ['', '   ', '\n\t']) {
        final data = await branchData(
          () => createShareLink('title', 'https://a/b', ogTitle: blank),
        );
        expect(data.containsKey(r'$og_title'), isFalse, reason: '"$blank"');
      }
    });
  });

  // A share handler that builds the address or the link itself can send
  // desktop browsers to the Branch host again. Each handler gives its vote to
  // shareVote, and shareVote builds the link in one place. Comments do not
  // count as a use.
  for (final entry in {
    'pages/vote/vote_detail_page.dart': 'widget.voteId',
    'widgets/vote/home_featured_vote_card.dart': 'widget.vote.id',
    'widgets/vote/list/vote_info_card.dart': 'widget.vote.id',
    'widgets/vote/voting/voting_complete.dart': 'widget.voteModel.id',
  }.entries) {
    test('${entry.key} shares through shareVote(voteId: ${entry.value})', () {
      final source = _code(File('lib/presentation/${entry.key}'));
      final calls = 'shareVote('.allMatches(source).toList();
      expect(calls, hasLength(1));
      expect(
        _arguments(
          source,
          calls.single.end,
        ).map((argument) => argument.replaceAll(RegExp(r'\s+'), '')),
        contains('voteId:${entry.value}'),
      );
      for (final direct in [
        'createShareLink(',
        'voteShareUrl(',
        'ShareUtils.shareToSocial(',
        'ShareUtils.shareLink(',
      ]) {
        expect(source.contains(direct), isFalse, reason: direct);
      }
    });
  }

  test('shareVote builds its one link from voteShareUrl(voteId)', () {
    final source = _code(File('lib/presentation/common/vote_share.dart'));
    final calls = 'createShareLink('.allMatches(source).toList();
    expect(calls, hasLength(1));
    final arguments = _arguments(source, calls.single.end);
    expect(arguments[1].replaceAll(RegExp(r'\s+'), ''), 'voteShareUrl(voteId)');
  });

  test('only shareVote uses voteShareUrl', () {
    // Any use of the name: a call (also with space before the parenthesis)
    // or a tear-off.
    final use = RegExp(r'(?<![\w$])voteShareUrl(?![\w$])');
    final users = <String>[
      for (final entity in Directory('lib').listSync(recursive: true))
        if (entity is File &&
            entity.path.endsWith('.dart') &&
            use.hasMatch(_code(entity)))
          entity.uri.pathSegments.join('/'),
    ]..sort();
    expect(users, [
      'lib/core/utils/deeplink.dart',
      'lib/presentation/common/vote_share.dart',
    ]);
  });

  test('no other file builds a vote share address', () {
    final offenders = <String>[
      for (final entity in Directory('lib').listSync(recursive: true))
        if (entity is File &&
            entity.path.endsWith('.dart') &&
            entity.uri.pathSegments.join('/') !=
                'lib/core/utils/deeplink.dart' &&
            _code(entity).contains('appLinkPrefix') &&
            _code(entity).contains('/vote/detail'))
          entity.uri.pathSegments.join('/'),
    ];
    expect(offenders, isEmpty);
  });
}

String _code(File file) => file
    .readAsStringSync()
    .replaceAll(RegExp(r'/\*.*?\*/', dotAll: true), '')
    .replaceAll(RegExp(r'^\s*//.*$', multiLine: true), '');

/// The top-level arguments of the call whose `(` ends at [start].
List<String> _arguments(String source, int start) {
  final arguments = <String>[];
  var depth = 0;
  var from = start;
  for (var i = start; i < source.length; i++) {
    final c = source[i];
    if ('([{'.contains(c)) depth++;
    if (')]}'.contains(c) && depth-- == 0) {
      arguments.add(source.substring(from, i));
      break;
    }
    if (c == ',' && depth == 0) {
      arguments.add(source.substring(from, i));
      from = i + 1;
    }
  }
  return arguments.where((a) => a.trim().isNotEmpty).toList();
}
