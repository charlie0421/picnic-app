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
    String? login;

    setUp(() {
      sessions = StreamController<Map<dynamic, dynamic>>.broadcast();
      opened = [];
      account = null;
      login = null;
      service = BranchLinkService(sessionEvents: () => sessions.stream)
        ..accountOf = (() => account)
        ..sessionOf = () => login;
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

    test(
      'logs out and signs in again before the queue looks: the waiting links are dropped, a later link is kept',
      () async {
        account = 'a';
        login = 'login-1';
        final owner = service.attachHandler((url) async => opened.add(url));
        service.hold('https://x/qna/42');

        // 같은 계정이 로그아웃했다가 다시 로그인했다. 그 사이에 줄은 계정을 한 번도 보지
        // 못했다(프레임이 없었다). 계정은 같고 로그인만 다르다.
        login = 'login-2';
        service.hold('https://x/vote/3');
        service.setHandlerReady(owner, true);
        await turns();

        expect(opened, ['https://x/vote/3']);
      },
    );

    test(
      'signs in again while the first link is opening: the next one is dropped',
      () async {
        account = 'a';
        login = 'login-1';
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

        login = 'login-2';
        first.complete();
        await turns();

        expect(opened, ['https://x/vote/1']);
      },
    );

    test('keeps its login: the link opens once', () async {
      // 토큰 갱신은 로그인을 바꾸지 않는다.
      account = 'a';
      login = 'login-1';
      final owner = service.attachHandler((url) async => opened.add(url));
      service.hold('https://x/qna/42');
      service.setHandlerReady(owner, false);

      service.setHandlerReady(owner, true);
      await turns();

      expect(opened, ['https://x/qna/42']);
    });

    test(
      'a login that could not be told apart at first is the same login: the link is kept',
      () async {
        // 토큰에 세션 ID 가 없으면 로그인을 구분할 수 없다. 그때는 계정만 본다.
        account = 'a';
        final owner = service.attachHandler((url) async => opened.add(url));
        service.hold('https://x/qna/42');

        login = 'login-1';
        service.setHandlerReady(owner, false);
        login = null;
        service.setHandlerReady(owner, false);
        login = 'login-1';
        service.setHandlerReady(owner, true);
        await turns();

        expect(opened, ['https://x/qna/42']);
      },
    );

    test(
      'the login became known while the link waited, and then it is another login: the link is dropped',
      () async {
        account = 'a';
        final owner = service.attachHandler((url) async => opened.add(url));
        service.hold('https://x/qna/42');

        login = 'login-1';
        service.setHandlerReady(owner, false);
        login = 'login-2';
        service.setHandlerReady(owner, true);
        await turns();

        expect(opened, isEmpty);
      },
    );
  });

  group('the app is asked again at the moment a link is opened', () {
    late StreamController<Map<dynamic, dynamic>> sessions;
    late List<String> opened;
    late BranchLinkService service;
    late bool open;

    setUp(() {
      sessions = StreamController<Map<dynamic, dynamic>>.broadcast();
      opened = [];
      open = true;
      service = BranchLinkService(sessionEvents: () => sessions.stream);
    });

    tearDown(() async {
      await service.dispose();
      await sessions.close();
    });

    Future<void> turns() async {
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
    }

    test(
      'a link held after the app closed waits although the last report said ready, and opens at the next report',
      () async {
        final owner = service.attachHandler(
          (url) async => opened.add(url),
          canOpen: () => open,
        );
        service.setHandlerReady(owner, true);

        // 앱은 준비 상태를 프레임 끝에 알린다. 그 전에 회원 확인이 닫혔고, 그 사이에
        // 알림 탭이 링크를 세웠다.
        open = false;
        service.hold('https://x/qna/42');
        await turns();
        expect(opened, isEmpty);

        // 다시 열렸다. 앱은 같은 값(준비됨)을 다시 알린다.
        open = true;
        service.setHandlerReady(owner, true);
        await turns();
        expect(opened, ['https://x/qna/42']);
      },
    );

    test('a Branch link that arrives in the same window waits too', () async {
      final owner = service.attachHandler(
        (url) async => opened.add(url),
        canOpen: () => open,
      );
      service.setHandlerReady(owner, true);
      await service.start();

      open = false;
      sessions.add({
        '+clicked_branch_link': true,
        r'$desktop_url': 'https://x/vote/1',
      });
      await turns();
      expect(opened, isEmpty);

      open = true;
      service.setHandlerReady(owner, true);
      await turns();
      expect(opened, ['https://x/vote/1']);
    });

    test(
      'the app closes while the first link is opening: the next one waits',
      () async {
        final first = Completer<void>();
        final owner = service.attachHandler((url) async {
          opened.add(url);
          if (url.endsWith('/1')) await first.future;
        }, canOpen: () => open);
        service
          ..hold('https://x/vote/1')
          ..hold('https://x/vote/2')
          ..setHandlerReady(owner, true);
        await turns();
        expect(opened, ['https://x/vote/1']);

        open = false;
        first.complete();
        await turns();
        expect(opened, ['https://x/vote/1']);

        open = true;
        service.setHandlerReady(owner, true);
        await turns();
        expect(opened, ['https://x/vote/1', 'https://x/vote/2']);
      },
    );

    test('the app is not asked while the handler is not ready', () async {
      var asked = 0;
      service.attachHandler(
        (url) async => opened.add(url),
        canOpen: () {
          asked++;
          return true;
        },
      );
      service.hold('https://x/vote/1');
      await turns();

      // 앱은 포털이 준비되기 전에는 회원 확인을 읽지 않는다.
      expect(asked, 0);
      expect(opened, isEmpty);
    });

    test('a new handler does not inherit the answer of the old one', () async {
      final old = service.attachHandler(
        (url) async => opened.add('old:$url'),
        canOpen: () => false,
      );
      service.setHandlerReady(old, true);
      service.detachHandler(old);

      final owner = service.attachHandler(
        (url) async => opened.add('new:$url'),
      );
      service.setHandlerReady(owner, true);
      service.hold('https://x/vote/1');
      await turns();

      expect(opened, ['new:https://x/vote/1']);
    });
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
