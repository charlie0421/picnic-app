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

  test('a disposed scope is never current', () async {
    await signIn(_a);
    final a = AuthOwner.capture(container);
    container.dispose();

    expect(a.isScopeDisposed, isTrue);
    expect(await a.stillCurrent(), isFalse);
    container = ProviderContainer();
  });
}
