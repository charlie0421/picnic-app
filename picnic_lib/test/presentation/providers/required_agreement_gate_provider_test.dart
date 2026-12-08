// PICNIC-3353: 로그인한 사람은 지금 계정의 서버 상태가 두 동의를 확인할 때만 회원이다.
// 복원된 세션, 새 로그인, 계정 전환, 앱 복귀, 403 REQUIRED_AGREEMENT 를 다룬다.
import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/core/services/agreement_service.dart';
import 'package:picnic_lib/core/services/auth/auth_owner.dart';
import 'package:picnic_lib/core/services/required_agreement_signal.dart';
import 'package:picnic_lib/presentation/providers/required_agreement_gate_provider.dart';
import 'package:picnic_lib/presentation/providers/user_info_provider.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SignOutScope;

import '../../helpers/mock_supabase.dart';

const _a = '00000000-0000-4000-8000-00000000000a';
const _b = '00000000-0000-4000-8000-00000000000b';
const _t = '2026-12-01T00:00:00Z';

Map<String, dynamic> _profile(String id, {String? deletedAt}) => {
  'id': id,
  'nickname': 'n-$id',
  'star_candy': 7,
  'star_candy_bonus': 0,
  'is_admin': false,
  'is_super_admin': false,
  'deleted_at': deletedAt,
};

void agree(String id) =>
    mockRequiredAgreements[id] = {'terms': _t, 'privacy': _t};

List<Uri> statusReads() => [
  for (final u in capturedMockRequests)
    if (u.path.endsWith('/rest/v1/$agreementStatusRpcKey')) u,
];

List<Uri> submits() => [
  for (final u in capturedMockRequests)
    if (u.path.endsWith('/rest/v1/$submitAgreementRpcKey')) u,
];

/// 회원 프로필 전체를 읽은 요청(탈퇴 여부의 최소 조회는 빼고).
List<Uri> fullProfileReads() => [
  for (final u in capturedMockRequests)
    if (u.path.endsWith('/rest/v1/user_profiles') &&
        u.queryParameters['select'] != 'id,deleted_at')
      u,
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late List<MemberGateState> states;

  MemberGateState gate() => container.read(requiredAgreementGateProvider);
  RequiredAgreementGate notifier() =>
      container.read(requiredAgreementGateProvider.notifier);

  Future<void> turns([int n = 20]) async {
    for (var i = 0; i < n; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  Future<MemberGateState> settle() =>
      notifier().settle(AuthOwner.capture(container));

  void watch() {
    states = [];
    container.listen(
      requiredAgreementGateProvider,
      (_, next) => states.add(next),
      fireImmediately: true,
    );
  }

  Future<void> signIn(String id) async {
    nextSignInUserId = id;
    await supabase.auth.signInWithPassword(email: 'x@test.com', password: 'x');
  }

  setUp(() async {
    await setupMockSupabaseWithAuth({
      'user_profiles': [_profile(_a), _profile(_b)],
    }, userId: _a);
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
    RequiredAgreementPolicy.enforced = false;
    tearDownMockSupabase();
  });

  test('a guest is a guest and sends nothing', () async {
    await supabase.auth.signOut(scope: SignOutScope.local);
    capturedMockRequests.clear();
    watch();
    await turns();

    expect(gate(), isA<MemberGateGuest>());
    expect(capturedMockRequests, isEmpty);
  });

  test(
    'a restored agreed session is checking first, then a member after one status and one standing read',
    () async {
      agree(_a);
      capturedMockRequests.clear();
      watch();
      expect(states.first, isA<MemberGateChecking>());
      expect(states.first.userId, _a);

      final settled = await settle();
      expect(settled, isA<MemberGateMember>());
      expect(settled.userId, _a);
      expect(statusReads(), hasLength(1));
      expect(
        capturedMockRequests
            .where((u) => u.path.endsWith('/user_profiles'))
            .map((u) => u.queryParameters['select']),
        ['id,deleted_at'],
      );
      expect(fullProfileReads(), isEmpty);
      expect(submits(), isEmpty);
    },
  );

  test('a restored session without consent is pending and submits nothing', () async {
    watch();
    expect(await settle(), isA<MemberGatePending>());
    expect(submits(), isEmpty);
    expect(capturedMockWrites.where((r) => r.url.path.contains('user_agreement')), isEmpty);
  });

  test('a partial consent is pending', () async {
    mockRequiredAgreements[_a] = {'terms': _t, 'privacy': null};
    watch();
    expect(await settle(), isA<MemberGatePending>());
  });

  for (final (name, raw) in [
    ('agreed without times', '{"user_id":"$_a","agreed":true,"terms":null,"privacy":null}'),
    ('another account', '{"user_id":"$_b","agreed":true,"terms":"$_t","privacy":"$_t"}'),
    ('a time without a zone', '{"user_id":"$_a","agreed":true,"terms":"2026-12-01T00:00:00","privacy":"$_t"}'),
    ('a list', '[{"user_id":"$_a","agreed":true,"terms":"$_t","privacy":"$_t"}]'),
    ('not JSON', '{oops'),
  ]) {
    test('a status that is $name is unavailable, never a member', () async {
      rawTableBodies[agreementStatusRpcKey] = raw;
      watch();
      expect(await settle(), isA<MemberGateUnavailable>());
      expect(states.whereType<MemberGateMember>(), isEmpty);
    });
  }

  test('a server error on the status read is unavailable', () async {
    tableGates[agreementStatusRpcKey] = (_) => Future<int?>.value(500);
    watch();
    expect(await settle(), isA<MemberGateUnavailable>());
  });

  test('unavailable, then retry: reads again and becomes a member', () async {
    rawTableBodies[agreementStatusRpcKey] = '{oops';
    watch();
    expect(await settle(), isA<MemberGateUnavailable>());
    final before = statusReads().length;

    rawTableBodies.remove(agreementStatusRpcKey);
    agree(_a);
    notifier().retry();
    expect(gate(), isA<MemberGateChecking>());
    expect(await settle(), isA<MemberGateMember>());
    expect(statusReads().length, before + 1);
  });

  test('a failed standing read is unavailable even when the status is agreed', () async {
    agree(_a);
    rawTableBodies['user_profiles'] = '{oops';
    watch();
    expect(await settle(), isA<MemberGateUnavailable>());
  });

  test('a withdrawn account is inactive even when it agreed', () async {
    agree(_a);
    rawTableBodies['user_profiles'] =
        '[{"id":"$_a","deleted_at":"2026-01-01T00:00:00Z"}]';
    watch();
    final settled = await settle();
    expect(settled, isA<MemberGateInactive>());
    expect((settled as MemberGateInactive).reason, MemberInactiveReason.withdrawn);
  });

  test(
    'A to B while the status of A is outstanding: the late answer of A is dropped',
    () async {
      agree(_a);
      final heldA = Completer<int?>();
      tableGates[agreementStatusRpcKey] = (i) =>
          i == 0 ? heldA.future : Future<int?>.value();
      watch();
      await turns();
      expect(gate(), isA<MemberGateChecking>());

      await signIn(_b);
      await turns();
      expect(gate().userId, _b);
      heldA.complete(null);
      await turns();
      final settled = await settle();

      expect(settled, isA<MemberGatePending>());
      expect(settled.userId, _b);
      expect(
        states.where((s) => s is MemberGateMember && s.userId == _a),
        isEmpty,
        reason: 'A was agreed, but its answer came after the switch',
      );
    },
  );

  test('a member who switches to an account without consent is not a member', () async {
    agree(_a);
    watch();
    expect(await settle(), isA<MemberGateMember>());

    await signIn(_b);
    // settle 은 아직 오지 않은 인증 이벤트를 기다리지 않고 지금 세션과 맞춘다.
    final settling = settle();
    expect(gate(), isA<MemberGateChecking>());
    expect(gate().userId, _b);
    expect(await settling, isA<MemberGatePending>());
  });

  test('a token refresh keeps the member and reads nothing', () async {
    agree(_a);
    watch();
    await settle();
    final reads = statusReads().length;

    await supabase.auth.refreshSession();
    await turns();

    expect(gate(), isA<MemberGateMember>());
    expect(statusReads().length, reads);
  });

  test('a new login of the same account checks again', () async {
    agree(_a);
    watch();
    await settle();
    final reads = statusReads().length;

    await signIn(_a);
    final settling = settle();
    expect(gate(), isA<MemberGateChecking>());
    expect(await settling, isA<MemberGateMember>());
    expect(statusReads().length, reads + 1);
  });

  test('a logout is a guest', () async {
    agree(_a);
    watch();
    await settle();
    await supabase.auth.signOut(scope: SignOutScope.local);
    await turns();
    expect(gate(), isA<MemberGateGuest>());
  });

  // 앱 복귀. 이미 확인된 회원은 화면을 그대로 두고 뒤에서 다시 읽는다. 서버가 동의가
  // 없다고 하거나 탈퇴했다고 답할 때만 닫는다(2026-12-08 결정). 닫고 확인하면 앱을
  // 오갈 때마다 열려 있던 화면과 창이 사라진다.
  test(
    'foreground: a confirmed member stays a member while the server is asked again',
    () async {
      agree(_a);
      watch();
      await settle();
      final before = states.length;
      final reads = statusReads().length;
      final held = Completer<int?>();
      tableGates[agreementStatusRpcKey] = (_) => held.future;

      notifier().recheck();
      expect(gate(), isA<MemberGateMember>(), reason: 'not closed');
      await turns();
      expect(statusReads().length, reads + 1, reason: 'the server is asked');
      expect(gate(), isA<MemberGateMember>());
      held.complete(null);
      await turns();

      expect(gate(), isA<MemberGateMember>());
      expect(
        states.skip(before),
        isEmpty,
        reason: 'nothing that watches the gate is rebuilt',
      );
      expect(submits(), isEmpty);
    },
  );

  test('foreground: the server says pending, so the member is pending', () async {
    agree(_a);
    watch();
    await settle();
    mockRequiredAgreements.clear();

    notifier().recheck();
    await turns();
    expect(gate(), isA<MemberGatePending>());
  });

  test('foreground: the server says withdrawn, so the member is inactive', () async {
    agree(_a);
    watch();
    await settle();
    rawTableBodies['user_profiles'] =
        '[{"id":"$_a","deleted_at":"2026-01-01T00:00:00Z"}]';

    notifier().recheck();
    await turns();
    expect(
      gate(),
      isA<MemberGateInactive>().having(
        (s) => s.reason,
        'reason',
        MemberInactiveReason.withdrawn,
      ),
    );
  });

  test(
    'foreground: a failed read keeps the confirmed member, and the next return asks again',
    () async {
      agree(_a);
      watch();
      await settle();
      final before = states.length;
      rawTableBodies[agreementStatusRpcKey] = '{oops';

      notifier().recheck();
      await turns();
      expect(gate(), isA<MemberGateMember>());
      expect(states.skip(before), isEmpty, reason: 'no retry screen');

      // 다음 복귀에서는 서버가 동의가 없다고 답한다.
      rawTableBodies.remove(agreementStatusRpcKey);
      mockRequiredAgreements.clear();
      notifier().recheck();
      await turns();
      expect(gate(), isA<MemberGatePending>());
    },
  );

  test(
    'foreground: the answer for a member who then logged out is discarded',
    () async {
      agree(_a);
      watch();
      await settle();
      mockRequiredAgreements.clear();
      final held = Completer<int?>();
      tableGates[agreementStatusRpcKey] = (_) => held.future;

      notifier().recheck();
      await turns();
      await supabase.auth.signOut(scope: SignOutScope.local);
      await turns();
      held.complete(null);
      await turns();

      expect(gate(), isA<MemberGateGuest>());
    },
  );

  test(
    'foreground: an account whose status could not be read is closed and checked from the start',
    () async {
      agree(_a);
      rawTableBodies[agreementStatusRpcKey] = '{oops';
      watch();
      expect(await settle(), isA<MemberGateUnavailable>());

      rawTableBodies.remove(agreementStatusRpcKey);
      notifier().recheck();
      expect(gate(), isA<MemberGateChecking>());
      expect(await settle(), isA<MemberGateMember>());
    },
  );

  test('foreground: a pending member is checked again', () async {
    watch();
    await settle();
    agree(_a);

    notifier().recheck();
    expect(gate(), isA<MemberGateChecking>());
    expect(await settle(), isA<MemberGateMember>());
  });

  /// 상태 함수가 호출 계정을 거절할 때의 응답 본문(SQLSTATE 42501 → HTTP 403).
  String refusal(String message) => jsonEncode({
    'code': '42501',
    'details': null,
    'hint': null,
    'message': message,
  });

  for (final message in [
    'REQUIRED_AGREEMENT_ACCOUNT_INACTIVE',
    'REQUIRED_AGREEMENT_AUTH_REQUIRED',
  ]) {
    test(
      'foreground: the server refuses the account with $message, so the confirmed member is closed',
      () async {
        agree(_a);
        watch();
        await settle();
        // 서버의 답이다. 읽기 실패가 아니다. 프로필 행은 그대로라 탈퇴 여부 읽기는
        // 정상이라고 답한다(차단된 계정, 인증이 지워진 계정).
        rawTableErrors[agreementStatusRpcKey] = (
          status: 403,
          body: refusal(message),
        );

        notifier().recheck();
        await turns();
        expect(gate(), isA<MemberGateUnavailable>());
      },
    );
  }

  test(
    'foreground: a server error that does not refuse the account keeps the confirmed member',
    () async {
      agree(_a);
      watch();
      await settle();
      final before = states.length;
      rawTableErrors[agreementStatusRpcKey] = (
        status: 403,
        body: refusal('permission denied for function'),
      );

      notifier().recheck();
      await turns();
      expect(gate(), isA<MemberGateMember>());
      expect(states.skip(before), isEmpty);
    },
  );

  test(
    'foreground: the server says pending and the standing read fails, so the member is closed',
    () async {
      agree(_a);
      watch();
      await settle();
      // 동의가 없다는 답은 탈퇴 여부를 읽지 못했어도 서버의 답이다.
      mockRequiredAgreements.clear();
      rawTableBodies['user_profiles'] = '{oops';

      notifier().recheck();
      await turns();
      expect(gate(), isA<MemberGateUnavailable>());
    },
  );

  test(
    'foreground: the server still confirms the member and only the standing read fails, so the member stays',
    () async {
      agree(_a);
      watch();
      await settle();
      final before = states.length;
      rawTableBodies['user_profiles'] = '{oops';

      notifier().recheck();
      await turns();
      expect(gate(), isA<MemberGateMember>());
      expect(states.skip(before), isEmpty);
    },
  );

  test('a restored session that the server refuses is unavailable', () async {
    rawTableErrors[agreementStatusRpcKey] = (
      status: 403,
      body: refusal('REQUIRED_AGREEMENT_ACCOUNT_INACTIVE'),
    );
    watch();
    expect(await settle(), isA<MemberGateUnavailable>());
  });

  // 실제 서버는 탈퇴한 계정의 상태 조회를 거절한다(쓸 수 있는 프로필 행이 없다).
  // 그래서 탈퇴한 계정에게는 "거절"과 "탈퇴"가 함께 온다. 탈퇴가 먼저다. 다시 시도
  // 화면이 아니라 탈퇴 안내를 보여 준다.
  void serverAnswersForWithdrawn() {
    rawTableErrors[agreementStatusRpcKey] = (
      status: 403,
      body: refusal('REQUIRED_AGREEMENT_ACCOUNT_INACTIVE'),
    );
    rawTableBodies['user_profiles'] =
        '[{"id":"$_a","deleted_at":"2026-01-01T00:00:00Z"}]';
  }

  final isWithdrawn = isA<MemberGateInactive>().having(
    (s) => s.reason,
    'reason',
    MemberInactiveReason.withdrawn,
  );

  test(
    'a restored session of a withdrawn account, which the server also refuses, is inactive',
    () async {
      serverAnswersForWithdrawn();
      watch();
      expect(await settle(), isWithdrawn);
    },
  );

  test(
    'foreground: the member withdrew and the server also refuses the account, so the member is inactive',
    () async {
      agree(_a);
      watch();
      expect(await settle(), isA<MemberGateMember>());
      serverAnswersForWithdrawn();

      notifier().recheck();
      await turns();
      expect(gate(), isWithdrawn);
    },
  );

  // 동의 화면의 요청(저장, 탈퇴)이 실패로 끝난 뒤의 확인. 닫는 답만 반영한다. 서버에
  // 두 동의가 있어도 회원 화면을 열지 않는다. 실패한 저장 바로 뒤에 열면, 그 계정을
  // 기다리던 이동이 저장을 확인하지 못한 채 실행된다.
  group('after a failed request of the consent screen', () {
    test(
      'the server has both agreements: the account stays pending and is never a member',
      () async {
        watch();
        expect(await settle(), isA<MemberGatePending>());
        agree(_a);
        final reads = statusReads().length;

        notifier().recheckAfterFailedRequest();
        expect(gate(), isA<MemberGateChecking>());
        expect(await settle(), isA<MemberGatePending>());

        expect(statusReads(), hasLength(reads + 1));
        expect(states.whereType<MemberGateMember>(), isEmpty);
        expect(fullProfileReads(), isEmpty);
      },
    );

    test('the next check after it opens member access', () async {
      watch();
      expect(await settle(), isA<MemberGatePending>());
      agree(_a);
      notifier().recheckAfterFailedRequest();
      expect(await settle(), isA<MemberGatePending>());

      notifier().recheck();
      expect(await settle(), isA<MemberGateMember>());
    });

    // 그 확인은 서버가 두 동의를 확인해도 열지 않는다. 그 확인이 도는 동안 앱이 다시
    // 앞으로 오면 그 복귀는 보통 확인이다. 버리면 다음 복귀까지 동의 화면에 남는다.
    test(
      'a return from background while that check is outstanding starts an ordinary check, and member access opens',
      () async {
        watch();
        expect(await settle(), isA<MemberGatePending>());
        agree(_a);
        final held = Completer<int?>();
        tableGates[agreementStatusRpcKey] = (_) => held.future;
        notifier().recheckAfterFailedRequest();
        await turns();
        expect(gate(), isA<MemberGateChecking>());
        final reads = statusReads().length;

        notifier().recheck();
        await turns();
        expect(statusReads(), hasLength(reads + 1));
        held.complete(null);

        expect(await settle(), isA<MemberGateMember>());
      },
    );

    test(
      'a second failed request while that check is outstanding starts no other check',
      () async {
        watch();
        expect(await settle(), isA<MemberGatePending>());
        agree(_a);
        final held = Completer<int?>();
        tableGates[agreementStatusRpcKey] = (_) => held.future;
        notifier().recheckAfterFailedRequest();
        await turns();
        final reads = statusReads().length;

        notifier().recheckAfterFailedRequest();
        await turns();
        expect(statusReads(), hasLength(reads));
        held.complete(null);

        expect(await settle(), isA<MemberGatePending>());
        expect(states.whereType<MemberGateMember>(), isEmpty);
      },
    );

    test(
      'a return from background while an ordinary check is outstanding starts no second check',
      () async {
        final held = Completer<int?>();
        tableGates[agreementStatusRpcKey] = (_) => held.future;
        watch();
        await turns();
        expect(gate(), isA<MemberGateChecking>());
        final reads = statusReads().length;

        notifier().recheck();
        await turns();
        expect(statusReads(), hasLength(reads));
        held.complete(null);

        expect(await settle(), isA<MemberGatePending>());
      },
    );

    // 동의 대기에서의 복귀가 시작한 보통 확인이 도는 동안의 복귀도 새 확인을 시작하지
    // 않는다. 시작하면 복귀마다 확인이 처음부터 다시 돈다.
    test(
      'a return from background while the ordinary check of an earlier return is outstanding starts no second check',
      () async {
        watch();
        expect(await settle(), isA<MemberGatePending>());
        final held = Completer<int?>();
        tableGates[agreementStatusRpcKey] = (_) => held.future;
        notifier().recheck();
        await turns();
        expect(gate(), isA<MemberGateChecking>());
        final reads = statusReads().length;

        notifier().recheck();
        await turns();
        expect(statusReads(), hasLength(reads));
        held.complete(null);

        expect(await settle(), isA<MemberGatePending>());
      },
    );

    // 닫는 답만 반영하는 확인이 끝난 뒤, 그 표시는 뒤의 확인의 것이 아니다. 다른 계정이
    // 로그인해 시작한 확인이 도는 동안의 복귀는 새 확인을 시작하지 않는다.
    test(
      'that check ended and another account signs in: a return from background while its first check is outstanding starts no second check',
      () async {
        watch();
        expect(await settle(), isA<MemberGatePending>());
        notifier().recheckAfterFailedRequest();
        expect(await settle(), isA<MemberGatePending>());

        final held = Completer<int?>();
        tableGates[agreementStatusRpcKey] = (_) => held.future;
        await signIn(_b);
        await turns();
        expect(gate(), isA<MemberGateChecking>());
        expect(gate().userId, _b);
        final reads = statusReads().length;

        notifier().recheck();
        await turns();
        expect(statusReads(), hasLength(reads));
        held.complete(null);

        expect(await settle(), isA<MemberGatePending>());
      },
    );

    test('the account withdrew: inactive', () async {
      watch();
      expect(await settle(), isA<MemberGatePending>());
      serverAnswersForWithdrawn();

      notifier().recheckAfterFailedRequest();
      expect(await settle(), isWithdrawn);
    });

    test('the server refuses the account: unavailable', () async {
      watch();
      expect(await settle(), isA<MemberGatePending>());
      rawTableErrors[agreementStatusRpcKey] = (
        status: 403,
        body: refusal('REQUIRED_AGREEMENT_ACCOUNT_INACTIVE'),
      );

      notifier().recheckAfterFailedRequest();
      expect(await settle(), isA<MemberGateUnavailable>());
    });

    test('the status cannot be read: unavailable', () async {
      watch();
      expect(await settle(), isA<MemberGatePending>());
      tableGates[agreementStatusRpcKey] = (_) => Future<int?>.value(500);

      notifier().recheckAfterFailedRequest();
      expect(await settle(), isA<MemberGateUnavailable>());
    });

    test('there is still no consent: pending', () async {
      watch();
      expect(await settle(), isA<MemberGatePending>());

      notifier().recheckAfterFailedRequest();
      expect(gate(), isA<MemberGateChecking>());
      expect(await settle(), isA<MemberGatePending>());
    });

    test(
      'a status that cannot be read stays unavailable: nothing is read',
      () async {
        tableGates[agreementStatusRpcKey] = (_) => Future<int?>.value(500);
        watch();
        expect(await settle(), isA<MemberGateUnavailable>());
        tableGates.clear();
        agree(_a);
        final reads = statusReads().length;

        notifier().recheckAfterFailedRequest();
        await turns();

        expect(gate(), isA<MemberGateUnavailable>());
        expect(statusReads(), hasLength(reads));
      },
    );
  });

  // 확인된 회원을 다시 읽을 때는 두 읽기(동의 상태, 탈퇴 여부)를 함께 보낸다. 화면은
  // 열려 있다. 먼저 온 답이 "아니다"이면 다른 읽기(최대 30초)를 기다리지 않고 닫는다.
  group('foreground: the first negative answer closes the member', () {
    late Completer<int?> held;

    Future<void> confirmedMember() async {
      agree(_a);
      watch();
      expect(await settle(), isA<MemberGateMember>());
      held = Completer<int?>();
    }

    test(
      'no consent while the standing read is outstanding: closed at once, then pending',
      () async {
        await confirmedMember();
        mockRequiredAgreements.clear();
        tableGates['user_profiles'] = (_) => held.future;

        notifier().recheck();
        await turns();
        expect(gate(), isA<MemberGateChecking>(), reason: 'closed already');

        held.complete(null);
        await turns();
        expect(gate(), isA<MemberGatePending>());
      },
    );

    test(
      'a refusal while the standing read is outstanding: closed at once, then unavailable',
      () async {
        await confirmedMember();
        rawTableErrors[agreementStatusRpcKey] = (
          status: 403,
          body: refusal('REQUIRED_AGREEMENT_AUTH_REQUIRED'),
        );
        tableGates['user_profiles'] = (_) => held.future;

        notifier().recheck();
        await turns();
        expect(gate(), isA<MemberGateChecking>(), reason: 'closed already');

        held.complete(null);
        await turns();
        expect(gate(), isA<MemberGateUnavailable>());
      },
    );

    test(
      'no consent, and then the standing read fails: unavailable, consent is not asked',
      () async {
        await confirmedMember();
        mockRequiredAgreements.clear();
        tableGates['user_profiles'] = (_) => held.future;

        notifier().recheck();
        await turns();
        expect(gate(), isA<MemberGateChecking>());

        held.complete(500);
        await turns();
        expect(gate(), isA<MemberGateUnavailable>());
      },
    );

    test(
      'withdrawn while the status read is outstanding: inactive at once',
      () async {
        await confirmedMember();
        rawTableBodies['user_profiles'] =
            '[{"id":"$_a","deleted_at":"2026-01-01T00:00:00Z"}]';
        tableGates[agreementStatusRpcKey] = (_) => held.future;

        notifier().recheck();
        await turns();
        expect(gate(), isWithdrawn, reason: 'closed already');

        held.complete(null);
        await turns();
        expect(gate(), isWithdrawn);
      },
    );

    test(
      'withdrawn, and then the server also refuses the account: inactive throughout',
      () async {
        await confirmedMember();
        final before = states.length;
        serverAnswersForWithdrawn();
        tableGates[agreementStatusRpcKey] = (_) => held.future;

        notifier().recheck();
        await turns();
        expect(gate(), isWithdrawn);

        held.complete(null);
        await turns();
        expect(gate(), isWithdrawn);
        expect(
          states.skip(before),
          everyElement(isWithdrawn),
          reason: 'the withdrawal notice is not replaced by a loading screen',
        );
      },
    );

    test(
      'a login screen that waits for the gate gets the final state, not the closed one',
      () async {
        await confirmedMember();
        mockRequiredAgreements.clear();
        tableGates['user_profiles'] = (_) => held.future;

        notifier().recheck();
        await turns();
        expect(gate(), isA<MemberGateChecking>());
        final settled = settle();
        held.complete(null);

        expect(await settled, isA<MemberGatePending>());
      },
    );

    test(
      'a member answer while the standing read is outstanding keeps the member',
      () async {
        await confirmedMember();
        final before = states.length;
        tableGates['user_profiles'] = (_) => held.future;

        notifier().recheck();
        await turns();
        expect(gate(), isA<MemberGateMember>());

        held.complete(null);
        await turns();
        expect(gate(), isA<MemberGateMember>());
        expect(states.skip(before), isEmpty);
      },
    );

    test(
      'a status read that fails while the standing read is outstanding keeps the member',
      () async {
        await confirmedMember();
        final before = states.length;
        rawTableBodies[agreementStatusRpcKey] = '{oops';
        tableGates['user_profiles'] = (_) => held.future;

        notifier().recheck();
        await turns();
        expect(gate(), isA<MemberGateMember>());

        held.complete(null);
        await turns();
        expect(gate(), isA<MemberGateMember>());
        expect(states.skip(before), isEmpty);
      },
    );

    test(
      'an active standing while the status read is outstanding keeps the member',
      () async {
        await confirmedMember();
        final before = states.length;
        tableGates[agreementStatusRpcKey] = (_) => held.future;

        notifier().recheck();
        await turns();
        expect(gate(), isA<MemberGateMember>());

        held.complete(null);
        await turns();
        expect(gate(), isA<MemberGateMember>());
        expect(states.skip(before), isEmpty);
      },
    );

    test(
      'no consent for a member who then logged out closes nothing',
      () async {
        await confirmedMember();
        mockRequiredAgreements.clear();
        final status = Completer<int?>();
        tableGates[agreementStatusRpcKey] = (_) => status.future;
        tableGates['user_profiles'] = (_) => held.future;

        notifier().recheck();
        await turns();
        await supabase.auth.signOut(scope: SignOutScope.local);
        await turns();
        expect(gate(), isA<MemberGateGuest>());
        status.complete(null);
        await turns();

        expect(gate(), isA<MemberGateGuest>(), reason: 'not closed for a guest');
        held.complete(null);
        await turns();
        expect(gate(), isA<MemberGateGuest>());
      },
    );

    test(
      'a late "no consent" of an earlier check does not close a member who agreed again',
      () async {
        await confirmedMember();
        // 서버가 동의를 확인하지 않는다. 복귀의 상태 읽기(0번째)만 붙잡는다.
        mockRequiredAgreements.clear();
        tableGates[agreementStatusRpcKey] =
            (index) => index == 0 ? held.future : Future<int?>.value();
        notifier().recheck();
        await turns();
        expect(gate(), isA<MemberGateMember>(), reason: 'the read is outstanding');

        // 보호된 요청이 거절된다. 새 확인이 동의 대기로 끝난다.
        RequiredAgreementSignals.report(
          RequiredAgreementRejection(
            userId: _a,
            sessionId: authSessionIdOf(supabase.auth.currentSession),
            epoch: RequiredAgreementSignals.epoch,
          ),
        );
        await turns();
        expect(gate(), isA<MemberGatePending>());

        // 회원이 다시 동의했고, 동의 화면이 저장을 확인했다.
        final confirmed = RequiredAgreementStatus.parse({
          'user_id': _a,
          'agreed': true,
          'terms': _t,
          'privacy': _t,
        })!;
        expect(
          notifier().confirmAgreed(AuthOwner.capture(container), confirmed),
          isTrue,
        );
        final before = states.length;

        // 처음 읽기의 답이 이제 온다. 다시 동의하기 전의 답이다.
        held.complete(null);
        await turns();

        expect(gate(), isA<MemberGateMember>());
        expect(states.skip(before), isEmpty);
      },
    );
  });

  group('REQUIRED_AGREEMENT', () {
    RequiredAgreementRejection current({
      String userId = _a,
      String? sessionId,
      int? epoch,
    }) => RequiredAgreementRejection(
      userId: userId,
      sessionId:
          sessionId ?? authSessionIdOf(supabase.auth.currentSession),
      epoch: epoch ?? RequiredAgreementSignals.epoch,
    );

    test('a rejection of the current login closes member access and reads again', () async {
      agree(_a);
      watch();
      await settle();
      final reads = statusReads().length;
      mockRequiredAgreements.clear();

      RequiredAgreementSignals.report(current());
      await turns();

      expect(states.whereType<MemberGateChecking>().length, 2);
      expect(gate(), isA<MemberGatePending>());
      expect(statusReads().length, reads + 1);
      expect(submits(), isEmpty, reason: 'nothing is replayed or submitted');
    });

    final stale = <String, RequiredAgreementRejection Function()>{
      'an older epoch': () =>
          current(epoch: RequiredAgreementSignals.epoch - 1),
      'another account': () => current(userId: _b),
      'another login': () => current(sessionId: 'another-session'),
    };
    for (final MapEntry(key: name, value: make) in stale.entries) {
      test('a rejection from $name is ignored', () async {
        agree(_a);
        watch();
        await settle();
        final reads = statusReads().length;

        RequiredAgreementSignals.report(make());
        await turns();

        expect(gate(), isA<MemberGateMember>());
        expect(statusReads().length, reads);
      });
    }

    test(
      'a rejection of a request sent before a sign-out and sign-in of the same account is ignored',
      () async {
        agree(_a);
        watch();
        await settle();
        final old = current();

        await supabase.auth.signOut(scope: SignOutScope.local);
        await turns();
        await signIn(_a);
        expect(await settle(), isA<MemberGateMember>());
        final reads = statusReads().length;

        RequiredAgreementSignals.report(old);
        await turns();

        expect(gate(), isA<MemberGateMember>());
        expect(statusReads().length, reads);
      },
    );

    test(
      'a rejection without a login id from before a re-login of the same account is ignored',
      () async {
        // 토큰에 session_id 가 없으면 로그인 비교를 할 수 없다. 그때는 세대만 막는다.
        agree(_a);
        watch();
        await settle();
        final old = RequiredAgreementRejection(
          userId: _a,
          sessionId: null,
          epoch: RequiredAgreementSignals.epoch,
        );

        await supabase.auth.signOut(scope: SignOutScope.local);
        await turns();
        await signIn(_a);
        expect(await settle(), isA<MemberGateMember>());
        final reads = statusReads().length;

        RequiredAgreementSignals.report(old);
        await turns();

        expect(gate(), isA<MemberGateMember>());
        expect(statusReads().length, reads);
      },
    );

    test('a rejection without a login id from the current epoch closes access', () async {
      agree(_a);
      watch();
      await settle();
      mockRequiredAgreements.clear();

      RequiredAgreementSignals.report(
        RequiredAgreementRejection(
          userId: _a,
          sessionId: null,
          epoch: RequiredAgreementSignals.epoch,
        ),
      );
      await turns();

      expect(gate(), isA<MemberGatePending>());
    });
  });

  group('confirmAgreed', () {
    RequiredAgreementStatus memberStatus(String id) =>
        RequiredAgreementStatus.parse({
          'user_id': id,
          'agreed': true,
          'terms': _t,
          'privacy': _t,
        })!;

    test('opens member access for the pending owner', () async {
      watch();
      await settle();
      final owner = AuthOwner.capture(container);

      expect(notifier().confirmAgreed(owner, memberStatus(_a)), isTrue);
      expect(gate(), isA<MemberGateMember>());
    });

    test('does nothing for an owner that has ended', () async {
      watch();
      await settle();
      final stale = AuthOwner.capture(container);
      await signIn(_b);
      await settle();

      expect(notifier().confirmAgreed(stale, memberStatus(_a)), isFalse);
      expect(gate().userId, _b);
      expect(gate(), isNot(isA<MemberGateMember>()));
    });

    test('does nothing with the status of another account', () async {
      watch();
      await settle();
      final owner = AuthOwner.capture(container);

      expect(notifier().confirmAgreed(owner, memberStatus(_b)), isFalse);
      expect(gate(), isA<MemberGatePending>());
    });
  });

  group('enforced UserInfo', () {
    setUp(() async {
      // 프로필 전체 조회는 .single() 이고 모의 서버는 id 로 거르지 않는다. 한
      // 계정의 행만 둔다. 계정을 바꾸는 테스트는 rawTableBodies 로 바꾼다.
      container.dispose();
      await setupMockSupabaseWithAuth({
        'user_profiles': [_profile(_a)],
      }, userId: _a);
      container = ProviderContainer();
      RequiredAgreementPolicy.enforced = true;
    });

    test('reads no member profile before the member is confirmed', () async {
      watch();
      container.listen(userInfoProvider, (_, _) {});
      expect(await settle(), isA<MemberGatePending>());
      await turns();

      expect(container.read(userInfoProvider).value, isNull);
      expect(
        await container.read(userInfoProvider.notifier).getUserProfiles(),
        isNull,
      );
      expect(fullProfileReads(), isEmpty);
    });

    test('reads the profile once the member is confirmed', () async {
      agree(_a);
      watch();
      container.listen(userInfoProvider, (_, _) {});
      expect(await settle(), isA<MemberGateMember>());
      await turns();

      final profile = await container.read(userInfoProvider.future);
      expect(profile?.id, _a);
      expect(fullProfileReads(), isNotEmpty);
    });

    test('drops the profile of A when B signs in without consent', () async {
      agree(_a);
      watch();
      container.listen(userInfoProvider, (_, _) {});
      await settle();
      expect((await container.read(userInfoProvider.future))?.id, _a);
      final readsOfA = fullProfileReads().length;

      rawTableBodies['user_profiles'] = jsonEncode([_profile(_b)]);
      await signIn(_b);
      await settle();
      await turns();

      expect(container.read(userInfoProvider).value, isNull);
      expect(fullProfileReads().length, readsOfA, reason: 'nothing is read for B');
    });
  });
}
