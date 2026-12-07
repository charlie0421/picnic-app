import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/core/services/branch_link_service.dart';

void main() {
  test('buffers distinct links until handler and Portal are ready', () async {
    final sessions = StreamController<Map<dynamic, dynamic>>.broadcast();
    final opened = <String>[];
    final service = BranchLinkService(sessionEvents: () => sessions.stream);
    await service.start();
    sessions
      ..add({'+clicked_branch_link': true, r'$desktop_url': 'https://x/vote/1'})
      ..add({
        '+clicked_branch_link': true,
        r'$desktop_url': 'https://x/vote/2',
      });
    await Future<void>.delayed(Duration.zero);

    final owner = service.attachHandler((url) async => opened.add(url));
    expect(opened, isEmpty);
    service.setHandlerReady(owner, true);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(opened, ['https://x/vote/1', 'https://x/vote/2']);
    await service.dispose();
    await sessions.close();
  });

  test('deduplicates queued and in-flight identical callbacks', () async {
    final sessions = StreamController<Map<dynamic, dynamic>>.broadcast();
    final release = Completer<void>();
    var opens = 0;
    final service = BranchLinkService(sessionEvents: () => sessions.stream);
    final owner = service.attachHandler((_) async {
      opens++;
      await release.future;
    });
    service.setHandlerReady(owner, true);
    await service.start();
    final event = {
      '+clicked_branch_link': true,
      r'$desktop_url': 'https://x/vote/1',
    };
    sessions
      ..add(event)
      ..add(event)
      ..add(event);
    await Future<void>.delayed(Duration.zero);
    expect(opens, 1);
    release.complete();
    await Future<void>.delayed(Duration.zero);
    await service.dispose();
    await sessions.close();
  });

  test('detach drops past links and invalidates an active handler', () async {
    final sessions = StreamController<Map<dynamic, dynamic>>.broadcast();
    final opened = <String>[];
    final service = BranchLinkService(sessionEvents: () => sessions.stream);
    final owner = service.attachHandler((url) async => opened.add(url));
    await service.start();
    sessions.add({
      '+clicked_branch_link': true,
      r'$desktop_url': 'https://x/vote/old',
    });
    await Future<void>.delayed(Duration.zero);
    service.detachHandler(owner);
    final replacement = service.attachHandler((url) async => opened.add(url));
    service.setHandlerReady(replacement, true);
    await Future<void>.delayed(Duration.zero);
    expect(opened, isEmpty);
    await service.dispose();
    await sessions.close();
  });

  test(
    'holds a link the app received itself until the handler is ready',
    () async {
      final sessions = StreamController<Map<dynamic, dynamic>>.broadcast();
      final opened = <String>[];
      final service = BranchLinkService(sessionEvents: () => sessions.stream);
      final owner = service.attachHandler((url) async => opened.add(url));

      // 알림 탭처럼 Branch 를 거치지 않은 링크. 같은 링크를 두 번 받아도 한 번만 선다.
      service
        ..hold('https://x/qna/42')
        ..hold('https://x/qna/42');
      await Future<void>.delayed(Duration.zero);
      expect(opened, isEmpty, reason: 'the handler is not ready');

      service.setHandlerReady(owner, true);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(opened, ['https://x/qna/42']);
      await service.dispose();
      await sessions.close();
    },
  );

  group('the account a link waited under', () {
    late StreamController<Map<dynamic, dynamic>> sessions;
    late List<String> opened;
    late BranchLinkService service;
    String? account;

    setUp(() {
      sessions = StreamController<Map<dynamic, dynamic>>.broadcast();
      opened = [];
      account = null;
      service = BranchLinkService(sessionEvents: () => sessions.stream)
        ..accountOf = () => account;
    });

    tearDown(() async {
      await service.dispose();
      await sessions.close();
    });

    Future<void> turns() async {
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
    }

    void branchLink(String url) =>
        sessions.add({'+clicked_branch_link': true, r'$desktop_url': url});

    test(
      'logs out: the waiting links are dropped, a later link is kept',
      () async {
        account = 'a';
        final owner = service.attachHandler((url) async => opened.add(url));
        await service.start();
        branchLink('https://x/vote/1');
        await turns();
        service.hold('https://x/qna/42');

        account = null;
        service.hold('https://x/vote/3');
        service.setHandlerReady(owner, true);
        await turns();

        expect(opened, ['https://x/vote/3']);
      },
    );

    test(
      'is replaced by another account: the waiting links are dropped',
      () async {
        account = 'a';
        final owner = service.attachHandler((url) async => opened.add(url));
        service.hold('https://x/qna/42');

        account = 'b';
        service.setHandlerReady(owner, true);
        await turns();

        expect(opened, isEmpty);
      },
    );

    test(
      'a dropped link does not come back when the account signs in again',
      () async {
        account = 'a';
        final owner = service.attachHandler((url) async => opened.add(url));
        service.hold('https://x/qna/42');

        // 앱은 화면을 다시 그릴 때마다 준비 상태를 알린다. 그때 계정이 바뀐 것을 본다.
        account = null;
        service.setHandlerReady(owner, false);
        account = 'a';
        service.setHandlerReady(owner, true);
        await turns();

        expect(opened, isEmpty);
      },
    );

    test('signs in after the link arrived: the link is kept', () async {
      // 콜드 스타트: 링크가 세션 복원보다 먼저 온다.
      final owner = service.attachHandler((url) async => opened.add(url));
      await service.start();
      branchLink('https://x/vote/1');
      await turns();

      account = 'a';
      service.setHandlerReady(owner, true);
      await turns();

      expect(opened, ['https://x/vote/1']);
    });

    test('stays the same: the link opens once', () async {
      account = 'a';
      final owner = service.attachHandler((url) async => opened.add(url));
      service.hold('https://x/qna/42');
      service.setHandlerReady(owner, false);

      service.setHandlerReady(owner, true);
      await turns();

      expect(opened, ['https://x/qna/42']);
    });

    test(
      'changes while the first link is opening: the next one is dropped',
      () async {
        account = 'a';
        final first = Completer<void>();
        final owner = service.attachHandler((url) async {
          opened.add(url);
          if (url.endsWith('/1')) await first.future;
        });
        service
          ..hold('https://x/vote/1')
          ..hold('https://x/vote/2')
          ..setHandlerReady(owner, true);
        await turns();
        expect(opened, ['https://x/vote/1']);

        account = null;
        first.complete();
        await turns();

        expect(opened, ['https://x/vote/1']);
      },
    );
  });

  test('listener start can retry after SDK readiness catches up', () async {
    final sessions = StreamController<Map<dynamic, dynamic>>.broadcast();
    var sdkReady = false;
    final service = BranchLinkService(
      sessionEvents: () {
        if (!sdkReady) throw StateError('SDK is not initialized');
        return sessions.stream;
      },
    );

    await expectLater(service.start(), throwsStateError);
    sdkReady = true;
    await service.start();
    final opened = <String>[];
    final owner = service.attachHandler((url) async => opened.add(url));
    service.setHandlerReady(owner, true);
    sessions.add({
      '+clicked_branch_link': true,
      r'$desktop_url': 'https://x/vote/ready',
    });
    await Future<void>.delayed(Duration.zero);
    expect(opened, ['https://x/vote/ready']);
    await service.dispose();
    await sessions.close();
  });

  test('reattach drains new links after a stale handler completes', () async {
    final sessions = StreamController<Map<dynamic, dynamic>>.broadcast();
    final releaseOld = Completer<void>();
    final opened = <String>[];
    final service = BranchLinkService(sessionEvents: () => sessions.stream);
    final oldOwner = service.attachHandler((url) async {
      opened.add('old:$url');
      await releaseOld.future;
    });
    service.setHandlerReady(oldOwner, true);
    await service.start();
    sessions.add({
      '+clicked_branch_link': true,
      r'$desktop_url': 'https://x/vote/old',
    });
    await Future<void>.delayed(Duration.zero);

    service.detachHandler(oldOwner);
    final newOwner = service.attachHandler(
      (url) async => opened.add('new:$url'),
    );
    service.setHandlerReady(newOwner, true);
    sessions.add({
      '+clicked_branch_link': true,
      r'$desktop_url': 'https://x/vote/new',
    });
    await Future<void>.delayed(Duration.zero);
    expect(opened, ['old:https://x/vote/old']);

    releaseOld.complete();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(opened, ['old:https://x/vote/old', 'new:https://x/vote/new']);
    await service.dispose();
    await sessions.close();
  });

  test(
    'stale remount owner cannot detach or change readiness of new owner',
    () async {
      final sessions = StreamController<Map<dynamic, dynamic>>.broadcast();
      final opened = <String>[];
      final service = BranchLinkService(sessionEvents: () => sessions.stream);
      await service.start();
      final oldOwner = service.attachHandler(
        (url) async => opened.add('old:$url'),
      );
      service.setHandlerReady(oldOwner, true);

      // Phoenix inflates the replacement App before disposing the old one.
      final newOwner = service.attachHandler(
        (url) async => opened.add('new:$url'),
      );
      service.setHandlerReady(newOwner, true);
      service.detachHandler(oldOwner);
      service.setHandlerReady(oldOwner, false);

      sessions.add({
        '+clicked_branch_link': true,
        r'$desktop_url': 'https://x/vote/remounted',
      });
      await Future<void>.delayed(Duration.zero);
      expect(service.isHandlerReady, isTrue);
      expect(opened, ['new:https://x/vote/remounted']);
      await service.dispose();
      await sessions.close();
    },
  );
}
