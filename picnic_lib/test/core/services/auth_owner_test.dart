import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/core/services/auth/auth_owner.dart';
import 'package:picnic_lib/supabase_options.dart';

import '../../helpers/mock_supabase.dart';

const _a = '00000000-0000-4000-8000-00000000000a';
const _b = '00000000-0000-4000-8000-00000000000b';

void main() {
  late ProviderContainer container;

  Future<void> signIn(String id) async {
    nextSignInUserId = id;
    await supabase.auth.signInWithPassword(email: 'x@test.com', password: 'x');
  }

  setUp(() {
    setupMockSupabase({}, userId: _a);
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
    tearDownMockSupabase();
  });

  test(
    'an owner captured before its own sign-in event arrives stays current',
    () async {
      await signIn(_a);
      final a = AuthOwner.capture(container);
      AuthOwner? b;
      nextSignInUserId = _b;
      // 세션이 바뀐 바로 그 턴에 잡는다(이벤트는 아직 전달되지 않았다).
      final done = supabase.auth.onAuthStateChange.listen((_) {});
      await supabase.auth
          .signInWithPassword(email: 'x@test.com', password: 'x')
          .then((_) => b = AuthOwner.capture(container));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await done.cancel();

      expect(a.isCurrent, isFalse);
      expect(b!.userId, _b);
      expect(b!.isCurrent, isTrue);
      expect(await b!.stillCurrent(), isTrue);
    },
  );

  test('a token refresh of the same account keeps the owner', () async {
    await signIn(_a);
    final a = AuthOwner.capture(container);
    await supabase.auth.refreshSession();

    expect(a.sessionChanged, isTrue);
    expect(await a.stillCurrent(), isTrue);
  });

  test(
    'a new login of the same account without a logout is another owner',
    () async {
      await signIn(_a);
      final first = AuthOwner.capture(container);
      await signIn(_a);
      final second = AuthOwner.capture(container);

      expect(await first.stillCurrent(), isFalse);
      expect(await second.stillCurrent(), isTrue);
    },
  );

  test(
    'an owner bound to a session that is no longer the current one is not current',
    () async {
      await signIn(_a);
      final session = supabase.auth.currentSession!;
      await signIn(_a);

      expect(AuthOwner.capture(container, session: session).isCurrent, isFalse);
    },
  );

  test(
    'a logout and a new login of the same account is another owner',
    () async {
      await signIn(_a);
      final a = AuthOwner.capture(container);
      await supabase.auth.signOut();
      await signIn(_a);

      expect(await a.stillCurrent(), isFalse);
    },
  );

  test('without session ids, A to B to A is another owner', () async {
    Future<void> become(String id) =>
        supabase.auth.recoverSession(fakeSessionFor(id, withSessionId: false));
    await become(_a);
    final a = AuthOwner.capture(container);
    await become(_a);
    expect(await a.stillCurrent(), isTrue, reason: 'cannot be told apart');
    await become(_b);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    await become(_a);
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(await a.stillCurrent(), isFalse);
  });

  test('a disposed scope is never current', () async {
    await signIn(_a);
    final a = AuthOwner.capture(container);
    container.dispose();

    expect(a.isScopeDisposed, isTrue);
    expect(await a.stillCurrent(), isFalse);
    container = ProviderContainer();
  });

  group('the live login', () {
    test('nobody is signed in: there is no login', () {
      expect(liveAuthLogin(), isNull);
      expect(isSameAuthLogin(null, null), isTrue);
    });

    test('a token refresh is the same login', () async {
      await signIn(_a);
      final before = liveAuthLogin();
      await supabase.auth.refreshSession();

      expect(before!.userId, _a);
      expect(before.sessionId, isNotNull);
      expect(isSameAuthLogin(before, liveAuthLogin()), isTrue);
    });

    test('a logout is another login', () async {
      await signIn(_a);
      final before = liveAuthLogin();
      await supabase.auth.signOut();

      expect(liveAuthLogin(), isNull);
      expect(isSameAuthLogin(before, liveAuthLogin()), isFalse);
      expect(isSameAuthLogin(liveAuthLogin(), before), isFalse);
    });

    test(
      'a logout and a new login of the same account is another login',
      () async {
        await signIn(_a);
        final before = liveAuthLogin();
        await supabase.auth.signOut();
        await signIn(_a);

        expect(liveAuthLogin()!.userId, _a);
        expect(isSameAuthLogin(before, liveAuthLogin()), isFalse);
      },
    );

    test('another account is another login', () async {
      await signIn(_a);
      final before = liveAuthLogin();
      await signIn(_b);

      expect(isSameAuthLogin(before, liveAuthLogin()), isFalse);
    });

    test('without session ids, only the account is compared', () async {
      Future<void> become(String id) =>
          supabase.auth.recoverSession(fakeSessionFor(id, withSessionId: false));
      await become(_a);
      final before = liveAuthLogin();
      await become(_a);

      expect(before!.sessionId, isNull);
      expect(isSameAuthLogin(before, liveAuthLogin()), isTrue);
      await become(_b);
      expect(isSameAuthLogin(before, liveAuthLogin()), isFalse);
    });
  });

  group('whenEnded', () {
    late AuthOwner owner;
    var calls = 0;
    late void Function() cancel;

    setUp(() async {
      calls = 0;
      await signIn(_a);
      owner = AuthOwner.capture(container);
      cancel = owner.whenEnded(() => calls++);
    });

    Future<void> events() =>
        Future<void>.delayed(const Duration(milliseconds: 10));

    test('a token refresh does not end the owner', () async {
      await supabase.auth.refreshSession();
      await events();
      expect(calls, 0);
    });

    test('a logout ends it once', () async {
      await supabase.auth.signOut();
      await events();
      await signIn(_a);
      await events();
      expect(calls, 1);
    });

    test('another account ends it', () async {
      await signIn(_b);
      await events();
      expect(calls, 1);
    });

    test('a new login of the same account ends it', () async {
      await signIn(_a);
      await events();
      expect(calls, 1);
    });

    test('a cancelled wait is not called', () async {
      cancel();
      await signIn(_b);
      await events();
      expect(calls, 0);
    });

    test('a disposed scope calls nothing', () async {
      container.dispose();
      await signIn(_b);
      await events();
      expect(calls, 0);
      container = ProviderContainer();
    });

    test('an action that ends another wait does not call it twice', () async {
      var other = 0;
      late void Function() cancelOther;
      owner.whenEnded(() => cancelOther());
      cancelOther = owner.whenEnded(() => other++);
      await signIn(_b);
      await events();
      expect(calls, 1);
      expect(other, 0);
    });
  });
}
