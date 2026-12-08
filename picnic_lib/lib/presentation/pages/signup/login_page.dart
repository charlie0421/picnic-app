import 'package:bubble_box/bubble_box.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:picnic_lib/core/config/environment.dart';
import 'package:picnic_lib/presentation/pages/signup/login_page_helper.dart';
import 'package:picnic_lib/core/constatns/constants.dart';
import 'package:picnic_lib/core/errors/anti_abuse_exception.dart';
import 'package:picnic_lib/core/errors/auth_exception.dart';
import 'package:picnic_lib/core/services/auth/auth_owner.dart';
import 'package:picnic_lib/core/services/auth/auth_service.dart';
import 'package:picnic_lib/presentation/widgets/anti_abuse/rate_limited_dialog.dart';
import 'package:picnic_lib/core/utils/logger.dart';
import 'package:picnic_lib/core/utils/ui.dart';
import 'package:picnic_lib/l10n/app_localizations.dart';
import 'package:picnic_lib/presentation/common/custom_pagination.dart';
import 'package:picnic_lib/presentation/common/navigator_key.dart';
import 'package:picnic_lib/presentation/dialogs/simple_dialog.dart';
import 'package:picnic_lib/presentation/pages/signup/agreement_terms_page.dart';
import 'package:picnic_lib/presentation/pages/signup/sign_up_host.dart';
import 'package:picnic_lib/presentation/providers/app_setting_provider.dart';
import 'package:picnic_lib/presentation/providers/navigation_provider.dart';
import 'package:picnic_lib/presentation/providers/required_agreement_gate_provider.dart';
import 'package:picnic_lib/presentation/providers/user_info_provider.dart';
import 'package:picnic_lib/presentation/screens/signup/signup_screen.dart';
import 'package:picnic_lib/presentation/widgets/ui/loading_overlay_widgets.dart';
import 'package:picnic_lib/presentation/widgets/ui/pulse_loading_indicator.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:picnic_lib/ui/common_gradient.dart';
import 'package:picnic_lib/ui/style.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:universal_platform/universal_platform.dart';

class LoginPage extends ConsumerStatefulWidget {
  static const String routeName = '/login';

  const LoginPage({super.key});

  @override
  createState() => _LoginScreenState();
}

/// 로그인을 시작한 경로. 로그인을 기다리는 동안 위젯이 없어져도 경로를 잃지 않는다.
class _LoginOrigin {
  const _LoginOrigin(this.route, {required this.inSignUpScreen});

  final ModalRoute<dynamic> route;
  final bool inSignUpScreen;
}

class _LoginScreenState extends ConsumerState<LoginPage> {
  final AuthService _authService = AuthService();
  final GlobalKey<LoadingOverlayState> _loadingKey =
      GlobalKey<LoadingOverlayState>();

  String? lastProvider;

  // 로그인을 기다리는 동안 사용자가 이 화면을 떠나면 ref 를 쓸 수 없다.
  late final ProviderContainer _container;

  @override
  void initState() {
    super.initState();
    _container = ProviderScope.containerOf(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        const storage = FlutterSecureStorage();
        final provider = await storage.read(key: 'last_provider');
        if (mounted) {
          setState(() {
            lastProvider = provider;
          });
        }
      } catch (e) {
        // Android Keystore 키 무효화 시 BAD_DECRYPT 발생 가능
        logger.w('SecureStorage read failed (last_provider): $e');
      }
    });
  }

  /// 로그인 프로세스 중 로딩 상태를 안전하게 관리하는 유틸리티 메서드
  Future<T> _executeWithLoading<T>(Future<T> Function() operation) async {
    final alreadyVisible = _loadingKey.currentState?.isLoading ?? false;
    if (!alreadyVisible) {
      _loadingKey.currentState?.show();
    }
    try {
      return await operation();
    } finally {
      if (!alreadyVisible) {
        _loadingKey.currentState?.hide();
      }
    }
  }

  void _showLoginLoadingOverlay() {
    if (!(_loadingKey.currentState?.isLoading ?? false)) {
      _loadingKey.currentState?.show();
    }
  }

  void _hideLoginLoadingOverlay() {
    if (_loadingKey.currentState?.isLoading ?? false) {
      _loadingKey.currentState?.hide();
    }
  }

  /// Anti-abuse signup channel 차단 dialog. precheck 가 429 던질 때 호출.
  /// 로딩 오버레이 정리 + RateLimitedDialog 표시.
  Future<void> _handleSignupAntiAbuse(AntiAbuseException e) async {
    _hideLoginLoadingOverlay();
    final ctx = navigatorKey.currentContext;
    if (ctx != null && ctx.mounted) {
      await showRateLimitedDialog(ctx, channel: e.channel);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      key: _loadingKey,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      loadingWidget: const LargePulseLoadingIndicator(),
      child: Container(
        decoration: BoxDecoration(gradient: commonGradient),
        child: Center(
          child: Container(
            color: voteMainColor,
            constraints: BoxConstraints(
              maxWidth: UniversalPlatform.isWeb
                  ? Constants.webWidth
                  : getPlatformScreenSize(context).width,
            ),
            child: Scaffold(
              body: SafeArea(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Material(
                          color: AppColors.grey200,
                          elevation: 3,
                          shadowColor: AppColors.grey900.withValues(
                            alpha: 0.18,
                          ),
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () {
                              if (Navigator.of(context).canPop()) {
                                Navigator.of(context).pop();
                              }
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
                      Expanded(child: _buildSwiper()),
                      const SizedBox(height: 24),
                      _buildLanguageSelector(context, ref),
                      const SizedBox(height: 24),
                      _buildLoginButton(context, ref),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSwiper() {
    return Swiper(
      itemCount: 2,
      autoplay: true,
      pagination: SwiperPagination(builder: CustomPaginationBuilder()),
      itemBuilder: (BuildContext context, int index) {
        final lang = Localizations.localeOf(context).languageCode;
        final paths = LoginPageHelper.swiperImageAssetPaths(
          languageCode: lang,
          index: index,
        );
        final candidate = paths.candidate;
        final fallback = paths.fallback;
        return Image.asset(
          candidate,
          errorBuilder: (context, error, stackTrace) {
            return Image.asset(fallback);
          },
        );
      },
    );
  }

  Widget _buildLanguageSelector(BuildContext context, ref) {
    final appSettingState = ref.watch(appSettingProvider);
    final appSettingNotifier = ref.read(appSettingProvider.notifier);
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          useSafeArea: true,
          isScrollControlled: true,
          showDragHandle: true,
          backgroundColor: AppColors.grey00,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          builder: (context) {
            final entries = languageMap.entries.toList();
            final selectedCode = Localizations.localeOf(context).languageCode;
            final maxHeight = MediaQuery.of(context).size.height * 0.7;
            return ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: entries.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, color: AppColors.grey100),
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  final isSelected = selectedCode == entry.key;
                  return ListTile(
                    onTap: () {
                      if (appSettingState.language == entry.key) {
                        Navigator.of(context).pop();
                        return;
                      }
                      appSettingNotifier.setLanguage(entry.key);
                      Navigator.of(context).pop();
                    },
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    title: Text(
                      entry.value,
                      style: getTextStyle(
                        AppTypo.body16M,
                        isSelected ? AppColors.primary500 : AppColors.grey800,
                      ),
                    ),
                    trailing: isSelected
                        ? Icon(Icons.check, color: AppColors.primary500)
                        : null,
                  );
                },
              ),
            );
          },
        );
      },
      child: Container(
        height: 48,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.primary500, width: 1.5),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SvgPicture.asset(
              package: 'picnic_lib',
              'assets/icons/global_style=line.svg',
              colorFilter: ColorFilter.mode(
                AppColors.primary500,
                BlendMode.srcIn,
              ),
              width: 20.w,
              height: 20,
            ),
            SizedBox(width: 20.w),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  languageLabel(appSettingState.language),
                  style: getTextStyle(AppTypo.body16M, AppColors.grey900),
                ),
              ),
            ),
            Transform.rotate(
              angle: 1.57,
              child: SvgPicture.asset(
                package: 'picnic_lib',
                'assets/icons/play_style=fill.svg',
                colorFilter: const ColorFilter.mode(
                  AppColors.grey900,
                  BlendMode.srcIn,
                ),
                width: 20.w,
                height: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginButton(BuildContext context, WidgetRef ref) {
    return ElevatedButtonTheme(
      data: ElevatedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.all(AppColors.primary500),
          foregroundColor: WidgetStateProperty.all(AppColors.grey00),
          textStyle: WidgetStateProperty.all(
            getTextStyle(AppTypo.title18SB, AppColors.grey00),
          ),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
              side: BorderSide(
                color: AppColors.secondary500,
                width: 1,
                strokeAlign: BorderSide.strokeAlignInside,
              ),
            ),
          ),
        ),
      ),
      // A 48 minimum, not a fixed 48 (PICNIC-2746): at 2.6x the 18px label
      // alone is 56px tall, so a fixed height clipped it in every language.
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: double.infinity,
          minHeight: 48,
        ),
        child: ElevatedButton(
          onPressed: () {
            showModalBottomSheet(
              context: context,
              useSafeArea: true,
              showDragHandle: true,
              backgroundColor: AppColors.grey00,
              builder: (ctx) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
                  child: _buildLoginOptions(ctx, ref),
                );
              },
            );
          },
          child: Text(AppLocalizations.of(context).button_login),
        ),
      ),
    );
  }

  Widget _buildLoginOptions(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (LoginPageHelper.shouldShowAppleLogin(
            isIOS: isIOS(),
            isWeb: kIsWeb,
          ))
            _buildAppleLogin(context),
          _buildGoogleLogin(context),
          _buildKakaoLogin(context),
        ],
      ),
    );
  }

  /// 최근 로그인 방식의 표시용 저장. 실패해도 로그인과 동의 확인은 계속한다.
  Future<void> _rememberProvider(String provider) async {
    try {
      const storage = FlutterSecureStorage();
      await storage.write(key: 'last_provider', value: provider);
    } catch (e) {
      logger.w('SecureStorage write failed (last_provider): $e');
    }
    if (mounted) setState(() => lastProvider = provider);
  }

  /// [owner] 의 동의 화면을 지금 보이는 화면 위에 연다.
  ///
  /// 로그인 시트는 인증 전에 이미 닫혔다. 여기서 또 닫으면 동의 화면을 담을 가입
  /// 화면이 닫혀 동의 화면이 보이지 않는다(PICNIC-3353). 로그인을 시작한 경로
  /// [origin] 이 가장 위의 가입 화면일 때만 그대로 쓰고, 아니면 가입 화면을 새로 연
  /// 뒤 [origin] 을 없앤다. 다른 로그인이 이 위젯을 없앴어도 경로는 남아 있다.
  void _openAgreement(
    NavigatorState navigator,
    AuthOwner owner,
    _LoginOrigin? origin,
  ) {
    final route = origin?.route;
    final isTop =
        route != null &&
        route.isCurrent &&
        identical(route.navigator, navigator);
    final reuseHost = isTop && origin!.inSignUpScreen;

    final page = AgreementTermsPage(key: ObjectKey(owner), owner: owner);
    _container.read(navigationInfoProvider.notifier)
      ..setResetStackSignUp()
      ..setCurrentSignUpPage(page);

    final Route<dynamic> host;
    if (reuseHost) {
      host = route;
    } else {
      host = MaterialPageRoute<void>(
        settings: const RouteSettings(name: SignUpScreen.routeName),
        builder: (_) => const SignUpScreen(),
      );
      if (isTop) {
        navigator.pushReplacement(host);
      } else {
        navigator.push(host);
        if (route != null && route.isActive) {
          route.navigator?.removeRoute(route);
        }
      }
    }
    closeWithOwner(owner, host);
    // 동의하지 않고 나가면 다음 가입은 로그인 화면에서 시작한다.
    host.popped.whenComplete(() => resetSignUpOf(_container, owner));
  }

  /// 이미 동의한 사용자의 로그인을 끝낸다. 로그인을 시작한 경로만 닫는다. 시트는 인증
  /// 전에 이미 닫혔으므로 그 아래의 화면(상세 화면 등)은 닫지 않는다.
  void _closeForAgreedUser(_LoginOrigin? origin) {
    _container.read(navigationInfoProvider.notifier).setResetStackMyPage();
    closeSignUpHost(origin?.route);
  }

  /// 프로필 조회가 실패했다고 알리고 다시 시도할지 묻는다.
  Future<bool> _askRetry(AuthOwner owner) async {
    final navContext = navigatorKey.currentContext;
    if (navContext == null || !navContext.mounted) return false;
    final l10n = AppLocalizations.of(navContext);
    Route<dynamic>? dialog;
    void answerWith(bool retry) {
      if (ownsTop(owner, dialog)) dialog!.navigator!.pop(retry);
    }

    final answer = showDialog<bool>(
      context: navContext,
      useRootNavigator: false,
      builder: (context) => AlertDialog(
        title: Text(l10n.error_title),
        content: Text(l10n.message_error_occurred),
        actions: [
          TextButton(
            onPressed: () => answerWith(false),
            child: Text(l10n.dialog_button_cancel),
          ),
          TextButton(
            onPressed: () => answerWith(true),
            child: Text(l10n.label_retry),
          ),
        ],
      ),
    );
    dialog = topRouteOf(Navigator.of(navContext));
    closeWithOwner(owner, dialog);
    return await answer ?? false;
  }

  /// 네이티브 로그인을 하고, 로그인한 계정의 동의를 확인한다.
  Future<void> _signInNatively(OAuthProvider provider) async {
    final route = mounted ? ModalRoute.of(context) : null;
    final origin = route == null
        ? null
        : _LoginOrigin(
            route,
            inSignUpScreen:
                context.findAncestorWidgetOfExactType<SignUpScreen>() != null,
          );
    AuthOwner? owner;
    final user = await _authService.signInWithProvider(
      provider,
      onSignedIn: (session) =>
          owner = AuthOwner.capture(_container, session: session),
    );
    if (user != null) {
      await _handleSuccessfulLogin(owner, origin, provider.name);
    }
  }

  /// [owner] 는 네이티브 로그인이 만든 세션의 소유자다. 동의 확인과 동의 화면은 끝까지
  /// 이 소유자의 것이다. 도중에 계정이나 로그인이 바뀌면 아무것도 하지 않는다.
  Future<void> _handleSuccessfulLogin(
    AuthOwner? owner,
    _LoginOrigin? origin,
    String provider,
  ) async {
    try {
      await _rememberProvider(provider);

      await _executeWithLoading(() async {
        final userId = owner?.userId;
        if (owner == null || userId == null) {
          // 로그인을 기다리는 동안 이 화면의 ProviderScope 가 폐기됐다.
          logger.w('The login has no owner');
          return;
        }
        if (!await owner.stillCurrent() || !owner.isCurrent) {
          logger.w('The account changed before the login was finished');
          return;
        }

        // 동의 여부는 서버의 필수 동의 상태로, 탈퇴 여부는 id·deleted_at 만 읽어
        // 판단한다. 동의 전에는 회원 프로필 전체를 읽지 않는다(PICNIC-3353).
        final gate = _container.read(requiredAgreementGateProvider.notifier);
        var standing = await gate.settle(owner);
        if (!await owner.stillCurrent() || !owner.isCurrent) {
          logger.w('The account changed while the agreement was read');
          return;
        }
        // 실패한 조회로는 동의·탈퇴 여부를 모른다. 동의를 묻지 않고 다시 읽는다.
        // 그만두면 로그인은 그대로이고, 앱의 동의 확인 화면이 다시 시도를 맡는다.
        while (standing is MemberGateUnavailable &&
            standing.userId == owner.userId) {
          if (!await _askRetry(owner)) return;
          if (!await owner.stillCurrent() || !owner.isCurrent) return;
          gate.retry();
          standing = await gate.settle(owner);
          if (!await owner.stillCurrent() || !owner.isCurrent) return;
        }
        if (standing.userId != owner.userId) return;
        final hasAgreement = isConfirmedMember(standing, owner.userId);
        final isDeleted =
            standing is MemberGateInactive &&
            standing.reason == MemberInactiveReason.withdrawn;
        if (!hasAgreement && !isDeleted && standing is! MemberGatePending) {
          return;
        }

        // Navigator 컨텍스트 사전 확인
        final navContext = navigatorKey.currentContext;
        if (navContext == null || !navContext.mounted) {
          logger.w('Navigator context is not available after login');
          return;
        }

        final userInfo = _container.read(userInfoProvider.notifier);
        final action = LoginPageHelper.determinePostLoginAction(
          profileExists: true,
          isDeleted: isDeleted,
          hasAgreement: hasAgreement,
        );

        switch (action) {
          case PostLoginAction.navigateToAgreement:
          case PostLoginAction.navigateToAgreementNoRecord:
            _openAgreement(Navigator.of(navContext), owner, origin);
          case PostLoginAction.showDeletedAccountDialog:
            Route<dynamic>? dialog;
            showSimpleDialog(
              content: AppLocalizations.of(navContext).error_message_withdrawal,
              onOk: () {
                if (!ownsTop(owner, dialog)) return;
                userInfo.logout();
                dialog!.navigator?.pop();
              },
            );
            dialog = topRouteOf(Navigator.of(navContext));
            closeWithOwner(owner, dialog);
          case PostLoginAction.navigateToMyPage:
            _closeForAgreedUser(origin);
        }
      });
    } catch (e, s) {
      logger.e('Login flow error', error: e, stackTrace: s);
      _hideLoginLoadingOverlay();
      final navContext = navigatorKey.currentContext;
      if (navContext != null && navContext.mounted) {
        showSimpleDialog(
          type: DialogType.error,
          title: AppLocalizations.of(navContext).error_title,
          content: AppLocalizations.of(navContext).error_message_login_failed,
          onOk: () {
            final ctx = navigatorKey.currentContext;
            if (ctx != null && ctx.mounted && Navigator.of(ctx).canPop()) {
              Navigator.of(ctx).pop();
            }
          },
        );
      }
      // rethrow 제거 - 에러 다이얼로그로 이미 사용자에게 알림
    }
  }

  Widget _buildAppleLogin(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            GestureDetector(
              onTap: () async {
                try {
                  // 바텀시트가 열린 상태에서 인증 UI를 띄우면 겹침/흰 화면 이슈가 발생할 수 있어 먼저 닫습니다.
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                    await Future.delayed(const Duration(milliseconds: 150));
                  }
                  if (kIsWeb) {
                    await _executeWithLoading(() async {
                      await supabase.auth.signInWithOAuth(
                        OAuthProvider.apple,
                        redirectTo: LoginPageHelper.oauthRedirectUrl(
                          webDomain: Environment.webDomain,
                        ),
                      );
                    });
                  } else {
                    _showLoginLoadingOverlay();
                    try {
                      await _signInNatively(OAuthProvider.apple);
                    } finally {
                      _hideLoginLoadingOverlay();
                    }
                  }
                } on AntiAbuseException catch (e) {
                  await _handleSignupAntiAbuse(e);
                  return;
                } on PicnicAuthException catch (e) {
                  if (e.code == 'canceled') {
                    _hideLoginLoadingOverlay();
                    return; // 사용자가 취소한 경우 아무것도 하지 않음
                  }

                  if (navigatorKey.currentContext != null) {
                    _hideLoginLoadingOverlay();
                    showSimpleDialog(
                      type: DialogType.error,
                      title: AppLocalizations.of(
                        navigatorKey.currentContext!,
                      ).error_title,
                      content: e.message,
                      onOk: () {
                        Navigator.of(navigatorKey.currentContext!).pop();
                      },
                    );
                  }
                } catch (e, s) {
                  logger.e('Error signing in with Apple: $e', stackTrace: s);
                  _hideLoginLoadingOverlay();
                  if (navigatorKey.currentContext != null) {
                    showSimpleDialog(
                      type: DialogType.error,
                      title: AppLocalizations.of(
                        navigatorKey.currentContext!,
                      ).error_title,
                      content: AppLocalizations.of(
                        navigatorKey.currentContext!,
                      ).error_message_login_failed,
                      onOk: () {
                        Navigator.of(navigatorKey.currentContext!).pop();
                      },
                    );
                  }
                  rethrow;
                }
              },
              child: Center(
                child: Container(
                  width: 240,
                  height: 44,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.grey400, width: 1),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.black,
                  ),
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        package: 'picnic_lib',
                        'assets/icons/login/apple.svg',
                        width: 20.w,
                        height: 20,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'Login with Apple',
                        style: getTextStyle(AppTypo.body14M, AppColors.grey00),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (lastProvider == 'apple') const LastProvider(),
          ],
        );
      },
    );
  }

  Widget _buildGoogleLogin(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            GestureDetector(
              onTap: () async {
                try {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                    await Future.delayed(const Duration(milliseconds: 150));
                  }
                  _showLoginLoadingOverlay();
                  try {
                    await _signInNatively(OAuthProvider.google);
                  } finally {
                    _hideLoginLoadingOverlay();
                  }
                } on AntiAbuseException catch (e) {
                  await _handleSignupAntiAbuse(e);
                  return;
                } on PicnicAuthException catch (e) {
                  if (e.code == 'canceled') {
                    return; // 사용자가 취소한 경우 아무것도 하지 않음
                  }

                  if (navigatorKey.currentContext != null) {
                    showSimpleDialog(
                      type: DialogType.error,
                      title: AppLocalizations.of(
                        navigatorKey.currentContext!,
                      ).error_title,
                      content: e.message,
                      onOk: () {
                        Navigator.of(navigatorKey.currentContext!).pop();
                      },
                    );
                  }
                } catch (e, s) {
                  logger.e('Error signing in with Google: $e', stackTrace: s);
                  if (navigatorKey.currentContext != null) {
                    showSimpleDialog(
                      type: DialogType.error,
                      title: AppLocalizations.of(
                        navigatorKey.currentContext!,
                      ).error_title,
                      content: AppLocalizations.of(
                        navigatorKey.currentContext!,
                      ).error_message_login_failed,
                      onOk: () {
                        Navigator.of(navigatorKey.currentContext!).pop();
                      },
                    );
                  }
                  rethrow;
                }
              },
              child: Center(
                child: Container(
                  width: 240,
                  height: 44,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.grey400, width: 1),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.white,
                  ),
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Image.asset(
                        package: 'picnic_lib',
                        'assets/icons/login/google.png',
                        width: 20.w,
                        height: 20,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'Login with Google',
                        style: getTextStyle(AppTypo.body14M, AppColors.grey800),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (lastProvider == 'google') const LastProvider(),
          ],
        );
      },
    );
  }

  Widget _buildKakaoLogin(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            GestureDetector(
              onTap: () async {
                try {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                    await Future.delayed(const Duration(milliseconds: 150));
                  }
                  if (kIsWeb) {
                    await _executeWithLoading(() async {
                      await supabase.auth.signInWithOAuth(
                        OAuthProvider.kakao,
                        redirectTo: LoginPageHelper.oauthRedirectUrl(
                          webDomain: Environment.webDomain,
                        ),
                        scopes: 'account_email profile_image profile_nickname',
                      );
                    });
                  } else {
                    _showLoginLoadingOverlay();
                    try {
                      await _signInNatively(OAuthProvider.kakao);
                    } finally {
                      _hideLoginLoadingOverlay();
                    }
                  }
                } on AntiAbuseException catch (e) {
                  await _handleSignupAntiAbuse(e);
                  return;
                } on PicnicAuthException catch (e) {
                  if (e.code == 'canceled') {
                    _hideLoginLoadingOverlay();
                    return; // 사용자가 취소한 경우 아무것도 하지 않음
                  }
                  if (navigatorKey.currentContext != null) {
                    _hideLoginLoadingOverlay();
                    showSimpleDialog(
                      type: DialogType.error,
                      title: AppLocalizations.of(
                        navigatorKey.currentContext!,
                      ).error_title,
                      content: e.message,
                      onOk: () {
                        Navigator.of(navigatorKey.currentContext!).pop();
                      },
                    );
                  }
                } catch (e, s) {
                  logger.e('Error signing in with Kakao: $e', stackTrace: s);
                  _hideLoginLoadingOverlay();
                  if (navigatorKey.currentContext != null) {
                    showSimpleDialog(
                      type: DialogType.error,
                      title: AppLocalizations.of(
                        navigatorKey.currentContext!,
                      ).error_title,
                      content: AppLocalizations.of(
                        navigatorKey.currentContext!,
                      ).error_message_login_failed,
                      onOk: () {
                        Navigator.of(navigatorKey.currentContext!).pop();
                      },
                    );
                  }
                  rethrow;
                }
              },
              child: Center(
                child: Container(
                  width: 240,
                  height: 44,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.grey400, width: 1),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.yellow,
                  ),
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Image.asset(
                        package: 'picnic_lib',
                        'assets/icons/login/kakao.png',
                        width: 20.w,
                        height: 20,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'Login with Kakao',
                        style: getTextStyle(AppTypo.body14M, AppColors.grey800),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (lastProvider == 'kakao') const LastProvider(),
          ],
        );
      },
    );
  }
}

class LastProvider extends StatelessWidget {
  const LastProvider({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 10,
      bottom: 10,
      left: 10.w,
      child: BubbleBox(
        shape: BubbleShapeBorder(
          border: BubbleBoxBorder(
            color: AppColors.primary500,
            width: 1.5,
            style: BubbleBoxBorderStyle.dashed,
          ),
          position: const BubblePosition.center(0),
          direction: BubbleDirection.right,
        ),
        backgroundColor: AppColors.secondary500,
        child: Center(
          child: Text(
            AppLocalizations.of(context).label_last_provider,
            style: getTextStyle(AppTypo.caption10SB, AppColors.primary500),
          ),
        ),
      ),
    );
  }
}
