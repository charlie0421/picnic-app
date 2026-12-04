import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:picnic_lib/core/services/agreement_service.dart';
import 'package:picnic_lib/core/services/auth/auth_owner.dart';
import 'package:picnic_lib/core/utils/date.dart';
import 'package:picnic_lib/core/utils/ui.dart';
import 'package:picnic_lib/data/models/policy.dart';
import 'package:picnic_lib/l10n/app_localizations.dart';
import 'package:picnic_lib/presentation/common/navigator_key.dart';
import 'package:picnic_lib/presentation/dialogs/simple_dialog.dart';
import 'package:picnic_lib/presentation/pages/signup/sign_up_host.dart';
import 'package:picnic_lib/presentation/providers/navigation_provider.dart';
import 'package:picnic_lib/presentation/providers/policy_provider.dart';
import 'package:picnic_lib/presentation/providers/required_agreement_gate_provider.dart';
import 'package:picnic_lib/presentation/widgets/error.dart';
import 'package:picnic_lib/presentation/widgets/ui/pulse_loading_indicator.dart';
import 'package:picnic_lib/ui/style.dart';

class AgreementPrivacyPage extends ConsumerStatefulWidget {
  const AgreementPrivacyPage({super.key, this.owner});

  /// 이 동의 화면을 연 계정. 없으면 화면이 열린 시점의 로그인 계정이다.
  final AuthOwner? owner;

  @override
  ConsumerState<AgreementPrivacyPage> createState() =>
      _AgreementPrivacyPageState();
}

class _AgreementPrivacyPageState extends ConsumerState<AgreementPrivacyPage> {
  late final ProviderContainer _container;
  late final AuthOwner _owner;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _container = ProviderScope.containerOf(context, listen: false);
    _owner = widget.owner ?? AuthOwner.capture(_container);
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    // 결과를 처리할 때 이 화면이 없을 수 있다. 닫을 경로를 지금 잡아 둔다.
    final host = ModalRoute.of(context);
    final outcome = await submitAgreement(_owner);
    if (mounted) setState(() => _submitting = false);
    if (_owner.isScopeDisposed) return;

    // 저장하는 동안 사용자가 화면을 떠났으면 안내 없이 끝낸다.
    final onScreen = mounted && (host?.isActive ?? false);
    final status = outcome.status;
    if (outcome.result == AgreementResult.stored &&
        status != null &&
        _owner.isCurrent) {
      // 앱의 동의 확인 상태도 이 계정의 확인된 동의로 맞춘다.
      _container
          .read(requiredAgreementGateProvider.notifier)
          .confirmAgreed(_owner, status);
    }
    switch (outcome.result) {
      case AgreementResult.stored when _owner.isCurrent:
        // 이미 저장돼 있던 동의도 처음 동의한 서버 시각으로 알린다.
        if (onScreen) _showStored(host, outcome.storedAt);
      case AgreementResult.failed when _owner.isCurrent:
        if (onScreen) _showFailed();
      case AgreementResult.accountChanged ||
          AgreementResult.stored ||
          AgreementResult.failed:
        resetSignUpOf(_container, _owner);
        closeSignUpHost(host);
    }
  }

  void _showStored(ModalRoute<dynamic>? host, DateTime? storedAt) {
    Route<dynamic>? dialog;
    showSimpleDialog(
      title: AppLocalizations.of(context).title_dialog_success,
      contentWidget: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppLocalizations.of(context).message_agreement_success,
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
        if (!ownsTop(_owner, dialog)) return;
        // 결과 창을 닫고, 이 동의 화면의 경로만 닫는다.
        dialog!.navigator?.pop();
        resetSignUpOf(_container, _owner);
        closeSignUpHost(host);
      },
    );
    dialog = topRouteOf(navigatorKey.currentState);
    closeWithOwner(_owner, dialog);
  }

  void _showFailed() {
    Route<dynamic>? dialog;
    showSimpleDialog(
      title: AppLocalizations.of(context).title_dialog_error,
      content: AppLocalizations.of(context).message_agreement_fail,
      onOk: () {
        if (!ownsTop(_owner, dialog)) return;
        dialog!.navigator?.pop();
      },
    );
    dialog = topRouteOf(navigatorKey.currentState);
    closeWithOwner(_owner, dialog);
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 동의 전이므로 회원 프로필을 지켜보지 않는다(PICNIC-3353).
    final asyncPolicyState = ref.watch(asyncPolicyProvider);

    return asyncPolicyState.when(
      data: (data) => Stack(
        children: [
          _buildPrivacy(data),
          if (_submitting) ...[
            const ModalBarrier(dismissible: false, color: Colors.black26),
            const Center(child: LargePulseLoadingIndicator()),
          ],
        ],
      ),
      error: (error, stackTrace) =>
          buildErrorView(context, error: error, stackTrace: stackTrace),
      loading: () => buildLoadingOverlay(),
    );
  }

  Widget _buildPrivacy(PolicyModel data) {
    ref.watch(navigationInfoProvider);
    final navigationInfoNotifier = ref.read(navigationInfoProvider.notifier);

    return Column(
      children: [
        // A 48 minimum, and the title kept clear of the back button (left 8,
        // 42 wide) on both sides so it stays centred: a title that wrapped
        // ran under the button, and past 48 it was cut.
        ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: double.infinity,
            minHeight: 48,
          ),
          child: Stack(
            children: [
              SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 58),
                  child: Text(
                    AppLocalizations.of(context).label_agreement_privacy,
                    style: getTextStyle(AppTypo.body16B, AppColors.grey900),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              Positioned(
                left: 8,
                top: 3,
                child: Material(
                  color: AppColors.grey200,
                  elevation: 3,
                  shadowColor: AppColors.grey900.withValues(alpha: 0.18),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () {
                      navigationInfoNotifier.goBackSignUp();
                    },
                    child: SizedBox(
                      width: 42,
                      height: 42,
                      child: Center(
                        child: SvgPicture.asset(
                          package: 'picnic_lib',
                          'assets/icons/arrow_left_style=line.svg',
                          width: 20,
                          height: 20,
                          colorFilter: const ColorFilter.mode(
                            AppColors.grey900,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        Expanded(
          child: Container(
            color: AppColors.grey100,
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
            child: Markdown(
              data: Localizations.localeOf(context).languageCode == 'ko'
                  ? data.privacyKo.content
                  : data.privacyEn.content,
            ),
          ),
        ),
        SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: _submitting ? null : _submit,
                child: Text(
                  AppLocalizations.of(context).label_button_agreement,
                  style: getTextStyle(AppTypo.body16B, AppColors.grey00),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
