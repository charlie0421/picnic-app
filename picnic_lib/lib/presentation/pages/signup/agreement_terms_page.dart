import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:picnic_lib/core/services/auth/auth_owner.dart';
import 'package:picnic_lib/core/utils/ui.dart';
import 'package:picnic_lib/data/models/policy.dart';
import 'package:picnic_lib/l10n/app_localizations.dart';
import 'package:picnic_lib/presentation/pages/signup/agreement_privacy_page.dart';
import 'package:picnic_lib/presentation/pages/signup/sign_up_host.dart';
import 'package:picnic_lib/presentation/providers/navigation_provider.dart';
import 'package:picnic_lib/presentation/providers/policy_provider.dart';
import 'package:picnic_lib/presentation/providers/user_info_provider.dart';
import 'package:picnic_lib/presentation/widgets/error.dart';
import 'package:picnic_lib/ui/style.dart';

class AgreementTermsPage extends ConsumerStatefulWidget {
  const AgreementTermsPage({super.key, this.owner});

  /// 이 동의 화면을 연 계정. 없으면 화면이 열린 시점의 로그인 계정이다.
  final AuthOwner? owner;

  @override
  ConsumerState<AgreementTermsPage> createState() => _AgreementTermsPageState();
}

class _AgreementTermsPageState extends ConsumerState<AgreementTermsPage> {
  late final AuthOwner _owner;

  @override
  void initState() {
    super.initState();
    _owner =
        widget.owner ??
        AuthOwner.capture(ProviderScope.containerOf(context, listen: false));
  }

  void _next() {
    if (!_owner.isCurrent) {
      // 화면을 연 계정이 아니다. 다른 계정의 동의로 이어지지 않게 닫는다.
      final host = ModalRoute.of(context);
      ref.read(navigationInfoProvider.notifier).setResetStackSignUp();
      closeSignUpHost(host);
      return;
    }
    ref
        .read(navigationInfoProvider.notifier)
        .setCurrentSignUpPage(
          AgreementPrivacyPage(key: ObjectKey(_owner), owner: _owner),
        );
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncPolicyState = ref.watch(asyncPolicyProvider);
    ref.watch(userInfoProvider);

    return asyncPolicyState.when(
      data: (PolicyModel data) => _buildTerms(data),
      error: (error, stackTrace) =>
          buildErrorView(context, error: error, stackTrace: stackTrace),
      loading: () => buildLoadingOverlay(),
    );
  }

  Widget _buildTerms(PolicyModel data) {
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
                    AppLocalizations.of(context).label_agreement_terms,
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
                  ? data.termsKo.content
                  : data.termsEn.content,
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
                onPressed: _next,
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
