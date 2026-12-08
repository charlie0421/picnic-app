import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:picnic_lib/core/services/agreement_service.dart';
import 'package:picnic_lib/core/services/auth/auth_owner.dart';
import 'package:picnic_lib/core/utils/date.dart';
import 'package:picnic_lib/data/models/policy.dart';
import 'package:picnic_lib/l10n/app_localizations.dart';
import 'package:picnic_lib/presentation/common/navigator_key.dart';
import 'package:picnic_lib/presentation/dialogs/simple_dialog.dart';
import 'package:picnic_lib/presentation/pages/signup/sign_up_host.dart';
import 'package:picnic_lib/presentation/providers/policy_provider.dart';
import 'package:picnic_lib/presentation/providers/required_agreement_gate_provider.dart';
import 'package:picnic_lib/presentation/providers/user_info_provider.dart';
import 'package:picnic_lib/presentation/widgets/ui/pulse_loading_indicator.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:picnic_lib/ui/style.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthState, SupabaseClient;

/// 로그인한 사람이 회원 화면을 쓰기 전에 필수 동의를 확인한다 (PICNIC-3353).
///
/// 앱의 내비게이터 바깥(`MaterialApp.builder`)에 둔다. 로그인했지만 지금 계정이
/// 서버에서 회원으로 확인되지 않았으면 [child](내비게이터와 그 아래 모든 화면)를
/// 만들지 않고 이 화면만 보여 준다. 그래서 회원 화면·provider·내비게이션이 한
/// 프레임도 붙지 않는다. 로그인하지 않은 사람과 확인된 회원에게는 [child] 를
/// 그대로 보여 준다.
///
/// 회원 화면이 닫혀도 포털의 페이지 기록(navigationInfoProvider)은 남는다. 동의를
/// 마치면 내비게이터가 다시 만들어지고, 사람이 보던 투표 상세 같은 화면으로
/// 돌아간다. 하던 투표나 결제를 다시 보내지는 않는다.
class RequiredAgreementGateView extends ConsumerStatefulWidget {
  const RequiredAgreementGateView({
    super.key,
    required this.enabled,
    required this.child,
  });

  /// 앱이 포털을 보여 줄 준비가 됐는가. 아니면(시작 화면, 오류, 강제 업데이트)
  /// 이 위젯은 아무것도 막지 않는다.
  final bool enabled;
  final Widget child;

  @override
  ConsumerState<RequiredAgreementGateView> createState() =>
      _RequiredAgreementGateViewState();
}

class _RequiredAgreementGateViewState
    extends ConsumerState<RequiredAgreementGateView>
    with WidgetsBindingObserver {
  late final ProviderContainer _container;
  GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  /// 지금 화면이 보여 주는 계정. 바뀌면 동의 단계를 처음부터 시작한다.
  String? _shownUser;

  /// 지금 화면이 보여 주는 로그인. 같은 계정이 로그아웃했다가 다시 로그인해도 동의
  /// 단계를 처음부터 시작한다. 이전 로그인의 요청이 건 잠금은 새 로그인을 막지 않는다.
  AuthLogin? _shownLogin;

  /// 0: 이용약관, 1: 개인정보. 각 단계에서 동의를 따로 누른다.
  final ValueNotifier<int> _step = ValueNotifier<int>(0);
  final ValueNotifier<bool> _busy = ValueNotifier<bool>(false);

  /// 잠금을 건 저장·탈퇴 요청의 번호. 계정이 바뀌면 올린다. 이전 계정의 늦은 응답이
  /// 새 계정의 잠금을 풀지 못하게 한다.
  int _busyOp = 0;

  int _lock() {
    _busy.value = true;
    return ++_busyOp;
  }

  /// [op] 가 지금 잠금을 건 요청일 때만 푼다.
  void _unlock(int op) {
    if (op == _busyOp) _busy.value = false;
  }

  /// 응답을 기다리느라 복귀 확인을 건너뛴 요청의 번호.
  int? _resumeSkippedDuring;

  /// [op] 가 상태를 정하지 못하고 끝났다(실패). 그 응답을 기다리느라 건너뛴 복귀
  /// 확인이 있으면 지금 한다. 건너뛴 확인을 잊으면, 기다리는 동안 탈퇴했거나 정지된
  /// 계정이 다음 복귀 때까지 동의 화면에 남는다.
  ///
  /// 이 확인은 닫는 답만 반영한다. 서버에 두 동의가 있어도 회원 화면을 열지 않는다.
  /// 실패한 저장은 기다리던 이동을 실행하지 않는다.
  void _recheckIfSkippedDuring(int op) {
    if (_resumeSkippedDuring != op) return;
    _resumeSkippedDuring = null;
    if (!widget.enabled) return;
    ref.read(requiredAgreementGateProvider.notifier).recheckAfterFailedRequest();
  }

  /// 이용약관에 동의한 계정과 로그인. 개인정보 동의는 이 소유자가 그대로일 때만
  /// 저장한다.
  AuthOwner? _consentOwner;

  bool _gated = false;

  @override
  void initState() {
    super.initState();
    _container = ProviderScope.containerOf(context, listen: false);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_authEvents?.cancel());
    _step.dispose();
    _busy.dispose();
    super.dispose();
  }

  /// 인증 이벤트를 provider 를 거치지 않고 직접 받는다. 계정이 바뀌면 이 화면을
  /// 바로 다시 그려, 다음 프레임에 이전 계정의 회원 화면을 닫는다.
  StreamSubscription<AuthState>? _authEvents;

  /// 마지막으로 그린 때의 로그인 계정.
  String? _builtForLive;

  void _listenAuth() {
    if (_authEvents != null) return;
    final SupabaseClient client;
    try {
      client = supabase;
    } on StateError {
      return;
    }
    _authEvents = client.auth.onAuthStateChange.listen(
      (_) => _onAuthChanged(),
      // 인증 오류에는 세션 정보가 담길 수 있다. 기록하지 않고 지금 세션과 맞춘다.
      onError: (Object _, StackTrace _) => _onAuthChanged(),
    );
  }

  void _onAuthChanged() {
    if (!mounted || !widget.enabled) return;
    if (_liveUserId() != _builtForLive) setState(() {});
  }

  /// 앱이 화면에서 사라졌다(hidden·paused). 다시 앞으로 오면 서버 상태를 다시
  /// 읽는다. 확인된 회원의 화면은 그대로 두고, 서버가 아니라고 답할 때만 닫는다.
  /// 권한 창·제어 센터 같은 inactive 만으로는 다시 읽지 않는다.
  ///
  /// 이 화면이 보낸 동의 저장이나 탈퇴의 응답을 기다리는 동안에는 다시 읽지 않는다.
  /// 서버가 이미 저장했으면 그 읽기가 저장의 응답과 확인보다 먼저 앱을 열고, 저장의
  /// 결과는 그 뒤에 온다. 그 요청의 결과가 상태를 정한다. 그 요청이 실패로 끝나면
  /// 그때 다시 읽는다([_recheckIfSkippedDuring]).
  bool _wasBackgrounded = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        _wasBackgrounded = true;
      case AppLifecycleState.resumed:
        final recheck = _wasBackgrounded;
        _wasBackgrounded = false;
        if (!recheck || !widget.enabled) break;
        if (_busy.value) {
          _resumeSkippedDuring = _busyOp;
          break;
        }
        ref.read(requiredAgreementGateProvider.notifier).recheck();
      case AppLifecycleState.inactive || AppLifecycleState.detached:
        break;
    }
  }

  /// 앱 내비게이터가 없는 동안의 뒤로 가기. 창을 먼저 닫고, 개인정보 단계면
  /// 이용약관 단계로 돌아간다. 회원 화면은 열지 않는다.
  @override
  Future<bool> didPopRoute() async {
    if (!_gated) return false;
    final navigator = _navigatorKey.currentState;
    if (navigator != null && await navigator.maybePop()) return true;
    if (!mounted || !_gated) return false;
    if (_step.value == 1 && !_busy.value) {
      _step.value = 0;
      return true;
    }
    return false;
  }

  static String? _liveUserId() => liveAuthUserId();

  bool _reattachScheduled = false;

  /// provider 가 Supabase 클라이언트보다 먼저 만들어졌으면 다음 프레임에 다시
  /// 만든다. 그 전까지는 확인 중으로 보여 준다.
  void _reattachIfDetached() {
    if (_reattachScheduled ||
        ref.read(requiredAgreementGateProvider.notifier).attached ||
        _liveUserId() == null) {
      return;
    }
    _reattachScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _reattachScheduled = false;
      if (!mounted) return;
      if (!ref.read(requiredAgreementGateProvider.notifier).attached) {
        ref.invalidate(requiredAgreementGateProvider);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // 시작 화면에서는 provider 를 만들지 않는다. Supabase 가 준비되기 전에
    // 만들어지면 세션을 관측하지 못한다.
    if (!widget.enabled) {
      _gated = false;
      return widget.child;
    }
    final gate = ref.watch(requiredAgreementGateProvider);
    _reattachIfDetached();
    _listenAuth();
    // 세션은 바뀌었지만 이벤트가 아직 오지 않았으면 지금 세션을 따른다. 이전
    // 계정의 확인으로 새 계정의 회원 화면을 열지 않는다.
    final live = _liveUserId();
    _builtForLive = live;
    final shown = gate.userId == live
        ? gate
        : live == null
        ? const MemberGateGuest()
        : MemberGateChecking(live);
    if (isMemberGateOpen(shown, live)) {
      _gated = false;
      // 열렸다. 같은 로그인에서 다시 닫히면 동의를 이용약관 단계부터 새로 받는다.
      // 앞선 회차에 누른 이용약관 동의를 다음 회차에 쓰지 않는다.
      _step.value = 0;
      _consentOwner = null;
      return widget.child;
    }
    _gated = true;
    final login = liveAuthLogin();
    if (_shownUser != live || !isSameAuthLogin(_shownLogin, login)) {
      _shownUser = live;
      _shownLogin = login;
      _navigatorKey = GlobalKey<NavigatorState>();
      _step.value = 0;
      _busyOp++;
      _busy.value = false;
      _consentOwner = null;
    }
    return Navigator(
      key: _navigatorKey,
      onGenerateRoute: (_) => MaterialPageRoute<void>(
        builder: (_) => Consumer(
          builder: (context, ref, _) => _GateBody(
            state: _effective(ref.watch(requiredAgreementGateProvider)),
            step: _step,
            busy: _busy,
            onRetry: () =>
                ref.read(requiredAgreementGateProvider.notifier).retry(),
            onLogout: _logout,
            onAgreeTerms: _agreeTerms,
            onAgreePrivacy: _submit,
            onWithdraw: _confirmWithdrawal,
          ),
        ),
      ),
    );
  }

  /// 경로 안에서 다시 그릴 때도 지금 세션 기준의 상태를 쓴다.
  MemberGateState _effective(MemberGateState gate) {
    final live = _liveUserId();
    if (gate.userId == live) return gate;
    return live == null ? const MemberGateGuest() : MemberGateChecking(live);
  }

  /// 게이트가 지금 계정의 동의를 기다리는 상태인가. 동의 화면의 버튼은 이 상태에서만
  /// 그린다. 다른 상태에서 온 누름은 상태가 바뀌기 전에 그린 프레임이나, 그때 열어 둔
  /// 창의 것이다.
  bool _waitsForConsent() =>
      _effective(ref.read(requiredAgreementGateProvider)) is MemberGatePending;

  void _agreeTerms() {
    if (_busy.value) return;
    final owner = AuthOwner.capture(_container);
    if (owner.userId == null || owner.userId != _shownUser) return;
    _consentOwner = owner;
    _step.value = 1;
  }

  Future<void> _submit() async {
    final owner = _consentOwner;
    if (_busy.value) return;
    if (owner == null || !owner.isCurrent || owner.userId != _shownUser) {
      // 이용약관에 동의한 로그인이 아니다. 처음부터 다시 묻는다.
      _consentOwner = null;
      _step.value = 0;
      return;
    }
    // 게이트가 이 계정의 동의를 기다리는 상태일 때만 저장한다. 복귀가 확인을 시작한
    // 직후에는, 다음 프레임을 그리기 전까지 이전 프레임의 동의 버튼이 화면에 남아
    // 있다. 그 버튼으로 저장하면, 이미 시작한 확인이 서버에 저장된 동의를 읽고 저장의
    // 응답과 재확인보다 먼저 앱을 연다. 확인이 끝나 동의 화면이 다시 나오면 그때
    // 누른다.
    if (!_waitsForConsent()) return;
    final op = _lock();
    final outcome = await submitAgreement(owner);
    if (!mounted) return;
    _unlock(op);
    if (!owner.isCurrent) return;
    switch (outcome.result) {
      case AgreementResult.stored:
        final confirmed = ref
            .read(requiredAgreementGateProvider.notifier)
            .confirmAgreed(owner, outcome.status!);
        if (confirmed) _announceStored(owner, outcome.storedAt);
      case AgreementResult.failed:
        _showNotice(
          (l) => l.title_dialog_error,
          (l) => l.message_agreement_fail,
        );
        _recheckIfSkippedDuring(op);
      case AgreementResult.accountChanged:
        break;
    }
  }

  /// 회원 화면이 다시 열린 뒤 처음 동의한 서버 시각을 알린다.
  void _announceStored(AuthOwner owner, DateTime? storedAt) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final navigator = navigatorKey.currentState;
      final context = navigatorKey.currentContext;
      if (navigator == null || context == null || !owner.isCurrent) return;
      final l10n = AppLocalizations.of(context);
      Route<dynamic>? dialog;
      showSimpleDialog(
        title: l10n.title_dialog_success,
        contentWidget: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.message_agreement_success,
              style: getTextStyle(AppTypo.body16R, AppColors.grey900),
            ),
            const SizedBox(height: 10),
            Text(
              formatDateTimeSeconds(storedAt),
              style: getTextStyle(AppTypo.caption10SB, AppColors.grey500),
            ),
          ],
        ),
        onOk: () {
          if (ownsTop(owner, dialog)) dialog!.navigator?.pop();
        },
      );
      dialog = topRouteOf(navigator);
      closeWithOwner(owner, dialog);
    });
  }

  void _showNotice(
    String Function(AppLocalizations) title,
    String Function(AppLocalizations) content,
  ) {
    final context = _navigatorKey.currentContext;
    if (context == null) return;
    unawaited(
      showDialog<void>(
        context: context,
        builder: (dialogContext) {
          final l10n = AppLocalizations.of(dialogContext);
          return AlertDialog(
            title: Text(title(l10n)),
            content: Text(content(l10n)),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l10n.dialog_button_ok),
              ),
            ],
          );
        },
      ),
    );
  }

  void _logout() {
    if (_busy.value) return;
    final owner = AuthOwner.capture(_container);
    if (owner.userId == null || owner.userId != _shownUser) return;
    _container.read(userInfoProvider.notifier).logout();
  }

  Future<void> _confirmWithdrawal() async {
    // 탈퇴는 동의 화면에만 있다. 게이트가 동의를 기다리는 상태가 아니면 창을 열지
    // 않는다([_waitsForConsent]).
    if (_busy.value || !_waitsForConsent()) return;
    final owner = AuthOwner.capture(_container);
    final navigator = _navigatorKey.currentState;
    final context = _navigatorKey.currentContext;
    if (owner.userId == null ||
        owner.userId != _shownUser ||
        navigator == null ||
        context == null) {
      return;
    }
    // 창의 버튼은 이 소유자의 이 창이 아직 맨 위일 때만 닫는다. 저절로 닫힌 창의 늦은
    // 누름(접근성 동작 등)이 다른 화면을 닫지 않게 한다. 소유자가 끝나면 창만 닫는다.
    Route<dynamic>? dialog;
    void answer(bool value) {
      if (ownsTop(owner, dialog)) dialog!.navigator?.pop(value);
    }

    final result = showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final l10n = AppLocalizations.of(dialogContext);
        return AlertDialog(
          title: Text(l10n.dialog_withdraw_title),
          content: Text(l10n.dialog_withdraw_message),
          actions: [
            TextButton(
              onPressed: () => answer(false),
              child: Text(l10n.dialog_button_cancel),
            ),
            TextButton(
              onPressed: () => answer(true),
              child: Text(l10n.dialog_withdraw_button_ok),
            ),
          ],
        );
      },
    );
    dialog = topRouteOf(navigator);
    closeWithOwner(owner, dialog);
    final confirmed = await result;
    // 확인을 누른 때 게이트가 동의 화면에 있지 않으면(복귀가 시작한 확인 중, 확인
    // 실패, 탈퇴 안내) 탈퇴하지 않는다. 그 화면들에는 탈퇴가 없다. 창이 열린 채로 동의
    // 화면이 다시 나온 뒤에 누른 확인은 탈퇴한다.
    if (confirmed != true ||
        !mounted ||
        !owner.isCurrent ||
        _busy.value ||
        !_waitsForConsent()) {
      return;
    }
    final op = _lock();
    final deleted = await deleteOwnAccount(owner);
    if (!mounted) return;
    _unlock(op);
    if (!owner.isCurrent) return;
    if (!deleted) {
      _showNotice((l) => l.error_title, (l) => l.withdrawal_failed);
      _recheckIfSkippedDuring(op);
      return;
    }
    _container.read(userInfoProvider.notifier).logout();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = navigatorKey.currentContext;
      if (context == null) return;
      showSimpleDialog(content: AppLocalizations.of(context).withdrawal_success);
    });
  }
}

class _GateBody extends StatelessWidget {
  const _GateBody({
    required this.state,
    required this.step,
    required this.busy,
    required this.onRetry,
    required this.onLogout,
    required this.onAgreeTerms,
    required this.onAgreePrivacy,
    required this.onWithdraw,
  });

  final MemberGateState state;
  final ValueNotifier<int> step;
  final ValueNotifier<bool> busy;
  final VoidCallback onRetry;
  final VoidCallback onLogout;
  final VoidCallback onAgreeTerms;
  final VoidCallback onAgreePrivacy;
  final VoidCallback onWithdraw;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final Widget body = switch (state) {
      MemberGatePending() => _Consent(
        step: step,
        busy: busy,
        onAgreeTerms: onAgreeTerms,
        onAgreePrivacy: onAgreePrivacy,
        onLogout: onLogout,
        onWithdraw: onWithdraw,
      ),
      MemberGateUnavailable() => _Notice(
        key: const ValueKey('member-gate-unavailable'),
        message: l10n.message_error_occurred,
        actions: [
          ElevatedButton(onPressed: onRetry, child: Text(l10n.label_retry)),
          TextButton(
            onPressed: onLogout,
            child: Text(l10n.label_mypage_logout),
          ),
        ],
      ),
      MemberGateInactive(:final reason) => _Notice(
        key: const ValueKey('member-gate-inactive'),
        message: reason == MemberInactiveReason.withdrawn
            ? l10n.error_message_withdrawal
            : l10n.message_error_occurred,
        actions: [
          ElevatedButton(
            onPressed: onLogout,
            child: Text(l10n.label_mypage_logout),
          ),
        ],
      ),
      MemberGateChecking() ||
      MemberGateGuest() ||
      MemberGateMember() => const Center(
        key: ValueKey('member-gate-checking'),
        child: LargePulseLoadingIndicator(),
      ),
    };
    return Scaffold(
      backgroundColor: AppColors.grey00,
      body: SafeArea(child: body),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({super.key, required this.message, required this.actions});

  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: getTextStyle(AppTypo.body16R, AppColors.grey900),
            ),
            const SizedBox(height: 24),
            ...actions,
          ],
        ),
      ),
    );
  }
}

class _Consent extends ConsumerWidget {
  const _Consent({
    required this.step,
    required this.busy,
    required this.onAgreeTerms,
    required this.onAgreePrivacy,
    required this.onLogout,
    required this.onWithdraw,
  });

  final ValueNotifier<int> step;
  final ValueNotifier<bool> busy;
  final VoidCallback onAgreeTerms;
  final VoidCallback onAgreePrivacy;
  final VoidCallback onLogout;
  final VoidCallback onWithdraw;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final policy = ref.watch(asyncPolicyProvider);
    return ValueListenableBuilder<bool>(
      valueListenable: busy,
      builder: (context, isBusy, _) => ValueListenableBuilder<int>(
        valueListenable: step,
        builder: (context, current, _) {
          final privacy = current == 1;
          return Stack(
            children: [
              Column(
                key: ValueKey(privacy ? 'member-gate-privacy' : 'member-gate-terms'),
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 48,
                          child: privacy
                              ? IconButton(
                                  tooltip: MaterialLocalizations.of(
                                    context,
                                  ).backButtonTooltip,
                                  onPressed: isBusy
                                      ? null
                                      : () => step.value = 0,
                                  icon: const Icon(Icons.arrow_back),
                                )
                              : null,
                        ),
                        Expanded(
                          child: Text(
                            privacy
                                ? l10n.label_agreement_privacy
                                : l10n.label_agreement_terms,
                            textAlign: TextAlign.center,
                            style: getTextStyle(
                              AppTypo.body16B,
                              AppColors.grey900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Container(
                      color: AppColors.grey100,
                      padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                      child: policy.when(
                        data: (PolicyModel data) => Markdown(
                          data: _text(context, data, privacy: privacy),
                        ),
                        error: (_, _) => _Notice(
                          message: l10n.message_error_occurred,
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  ref.invalidate(asyncPolicyProvider),
                              child: Text(l10n.label_retry),
                            ),
                          ],
                        ),
                        loading: () =>
                            const Center(child: LargePulseLoadingIndicator()),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: ElevatedButton(
                      onPressed: isBusy || !policy.hasValue
                          ? null
                          : privacy
                          ? onAgreePrivacy
                          : onAgreeTerms,
                      child: Text(
                        l10n.label_button_agreement,
                        style: getTextStyle(AppTypo.body16B, AppColors.grey00),
                      ),
                    ),
                  ),
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      TextButton(
                        onPressed: isBusy ? null : onLogout,
                        child: Text(l10n.label_mypage_logout),
                      ),
                      TextButton(
                        onPressed: isBusy ? null : onWithdraw,
                        child: Text(l10n.label_mypage_withdrawal),
                      ),
                    ],
                  ),
                ],
              ),
              if (isBusy) ...[
                const ModalBarrier(dismissible: false, color: Colors.black26),
                const Center(child: LargePulseLoadingIndicator()),
              ],
            ],
          );
        },
      ),
    );
  }

  static String _text(
    BuildContext context,
    PolicyModel data, {
    required bool privacy,
  }) {
    final ko = Localizations.localeOf(context).languageCode == 'ko';
    if (privacy) return ko ? data.privacyKo.content : data.privacyEn.content;
    return ko ? data.termsKo.content : data.termsEn.content;
  }
}
