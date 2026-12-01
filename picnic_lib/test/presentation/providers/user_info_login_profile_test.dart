// PICNIC-3353 · 로그인 직후의 프로필 조회(readLoginProfile). UserInfo 가 다시 빌드되는
// main 의 동작과 함께 쓰일 때의 계약을 고정한다.
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/core/services/auth/auth_owner.dart';
import 'package:picnic_lib/presentation/providers/user_info_provider.dart';

import '../../helpers/mock_supabase.dart';

const _a = '00000000-0000-4000-8000-00000000000a';

Map<String, dynamic> _row(String nickname) => {
  'id': _a,
  'nickname': nickname,
  'star_candy': 0,
  'star_candy_bonus': 0,
  'is_admin': false,
  'is_super_admin': false,
  'user_agreement': null,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;

  setUp(() async {
    await setupMockSupabaseWithAuth({
      'user_profiles': [_row('first')],
    }, userId: _a);
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
    tearDownMockSupabase();
  });

  Future<void> pause(int ms) =>
      Future<void>.delayed(Duration(milliseconds: ms));

  test('publishes the profile of the current owner', () async {
    container.listen(userInfoProvider, (_, _) {});
    await container.read(userInfoProvider.future);
    rawTableBodies['user_profiles'] = '[{"id":"$_a","nickname":"second"}]';
    final owner = AuthOwner.capture(container);

    final read = await container
        .read(userInfoProvider.notifier)
        .readLoginProfile(owner);

    expect(read.ok, isTrue);
    expect(container.read(userInfoProvider).value?.nickname, 'second');
  });

  test(
    'a late response does not replace what a newer build has published',
    () async {
      container.listen(userInfoProvider, (_, _) {});
      await container.read(userInfoProvider.future);
      final owner = AuthOwner.capture(container);
      rawTableBodies['user_profiles'] = '[{"id":"$_a","nickname":"late"}]';
      tableResponseDelays['user_profiles'] = const Duration(milliseconds: 200);
      final reading = container
          .read(userInfoProvider.notifier)
          .readLoginProfile(owner);
      while (capturedMockRequests
              .where((u) => u.path.endsWith('/user_profiles'))
              .length <
          2) {
        await pause(5);
      }

      // 같은 계정으로 다시 빌드된다. 이 빌드의 프로필이 더 새것이다.
      tableResponseDelays.clear();
      rawTableBodies.clear();
      container.invalidate(userInfoProvider);
      await container.read(userInfoProvider.future);
      expect(container.read(userInfoProvider).value?.nickname, 'first');
      final read = await reading;

      expect(read.ok, isTrue);
      expect(
        read.profile?.nickname,
        'late',
        reason: 'the login still gets its own answer',
      );
      expect(container.read(userInfoProvider).value?.nickname, 'first');
    },
  );

  test(
    'a response after the scope is gone publishes nothing and throws nothing',
    () async {
      container.listen(userInfoProvider, (_, _) {});
      await container.read(userInfoProvider.future);
      final owner = AuthOwner.capture(container);
      tableResponseDelays['user_profiles'] = const Duration(milliseconds: 100);
      final reading = container
          .read(userInfoProvider.notifier)
          .readLoginProfile(owner);
      await pause(20);
      container.dispose();

      expect((await reading).profile?.id, _a);
      container = ProviderContainer();
    },
  );

  test('a request that does not answer is a failure after 30 seconds', () {
    fakeAsync((async) {
      final owner = AuthOwner.capture(container);
      tableResponseDelays['user_profiles'] = const Duration(minutes: 5);
      bool? ok;
      container
          .read(userInfoProvider.notifier)
          .readLoginProfile(owner)
          .then((r) => ok = r.ok);
      async.elapse(const Duration(seconds: 29));
      expect(ok, isNull);
      async.elapse(const Duration(seconds: 2));
      expect(ok, isFalse);
      async.elapse(const Duration(minutes: 6));
    });
  });
}
