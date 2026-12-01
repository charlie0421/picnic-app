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
import 'package:picnic_lib/core/services/auth/auth_service.dart';
import 'package:picnic_lib/presentation/widgets/anti_abuse/rate_limited_dialog.dart';
import 'package:picnic_lib/core/utils/logger.dart';
import 'package:picnic_lib/core/utils/ui.dart';
import 'package:picnic_lib/l10n/app_localizations.dart';
import 'package:picnic_lib/presentation/common/custom_pagination.dart';
import 'package:picnic_lib/presentation/common/navigator_key.dart';
import 'package:picnic_lib/presentation/dialogs/simple_dialog.dart';
import 'package:picnic_lib/presentation/pages/signup/agreement_terms_page.dart';
import 'package:picnic_lib/presentation/providers/app_setting_provider.dart';
import 'package:picnic_lib/presentation/providers/navigation_provider.dart';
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

  /// 이 화면의 경로가 열려 있는가. 닫히는 애니메이션 중에는 mounted 여도 아니다.
  bool get _isOnScreen =>
      mounted && (ModalRoute.of(context)?.isActive ?? false);

  /// 동의 화면을 연다.
  ///
  /// 로그인 시트는 인증 전에 이미 닫혔다. 여기서 또 닫으면 동의 화면을 담을 가입
  /// 화면이 닫혀 동의 화면이 보이지 않는다(PICNIC-3353).
  void _openAgreement(NavigatorState navigator) {
    final onScreen = _isOnScreen;
    final hostedBySignUp =
        onScreen &&
        context.findAncestorWidgetOfExactType<SignUpScreen>() != null;
    final replaceSelf =
        onScreen && (ModalRoute.of(context)?.isCurrent ?? false);

    _container.read(navigationInfoProvider.notifier)
      ..setResetStackSignUp()
      ..setCurrentSignUpPage(const AgreementTermsPage());
    if (hostedBySignUp) return;

    // 가입 화면 밖에서 열린 로그인 화면(커뮤니티 홈)이거나, 로그인을 기다리는
    // 동안 사용자가 화면을 떠났다. 동의 화면을 담을 가입 화면을 새로 연다.
    if (replaceSelf) {
      navigator.pushReplacementNamed(SignUpScreen.routeName);
    } else {
      navigator.pushNamed(SignUpScreen.routeName);
    }
  }

  Future<void> _handleSuccessfulLogin([String? provider]) async {
    try {
      // 로그인 성공 시 사용한 provider 저장
      if (provider != null) {
        const storage = FlutterSecureStorage();
        await storage.write(key: 'last_provider', value: provider);
        // 상태 즉시 업데이트
        if (mounted) {
          setState(() {
            lastProvider = provider;
          });
        }
      }

      await _executeWithLoading(() async {
        // 세션 동기화 대기 - 시뮬레이터에서 특히 중요
        // Supabase 세션이 메모리에 완전히 저장될 때까지 재시도
        User? user;
        for (int retry = 0; retry < 5; retry++) {
          user = supabase.auth.currentUser;
          if (user != null) break;
          logger.d('Waiting for session sync... attempt ${retry + 1}');
          await Future.delayed(const Duration(milliseconds: 200));
        }

        if (user == null) {
          logger.e('Failed to get current user after retries');
          throw Exception('Failed to get current user');
        }

        final userProfile = await _container
            .read(userInfoProvider.notifier)
            .getUserProfiles();

        // Navigator 컨텍스트 사전 확인
        final navContext = navigatorKey.currentContext;
        if (navContext == null || !navContext.mounted) {
          logger.w('Navigator context is not available after login');
          return;
        }

        final action = LoginPageHelper.determinePostLoginAction(
          profileExists: userProfile != null,
          isDeleted: userProfile?.deletedAt != null,
          hasAgreement: userProfile?.userAgreement != null,
        );

        final needsAgreement =
            action == PostLoginAction.navigateToAgreement ||
            action == PostLoginAction.navigateToAgreementNoRecord;

        // 화면을 떠난 뒤에는 동의 화면만 연다. 아래의 닫기는 다른 화면을 닫는다.
        if (!needsAgreement && !_isOnScreen) return;

        switch (action) {
          case PostLoginAction.navigateToAgreement:
          case PostLoginAction.navigateToAgreementNoRecord:
            _openAgreement(Navigator.of(navContext));
          case PostLoginAction.showDeletedAccountDialog:
            showSimpleDialog(
              content: AppLocalizations.of(navContext).error_message_withdrawal,
              onOk: () {
                ref.read(userInfoProvider.notifier).logout();
                final ctx = navigatorKey.currentContext;
                if (ctx != null && ctx.mounted && Navigator.of(ctx).canPop()) {
                  Navigator.of(ctx).pop();
                }
              },
            );
          case PostLoginAction.navigateToMyPage:
            ref.read(navigationInfoProvider.notifier).setResetStackMyPage();
            // 이중 pop을 안전하게 처리 - 약간의 딜레이로 race condition 방지
            if (navContext.mounted && Navigator.of(navContext).canPop()) {
              Navigator.of(navContext).pop();
              // 두 번째 pop 전에 프레임 대기
              await Future.delayed(const Duration(milliseconds: 50));
              final ctx2 = navigatorKey.currentContext;
              if (ctx2 != null && ctx2.mounted && Navigator.of(ctx2).canPop()) {
                Navigator.of(ctx2).pop();
              }
            }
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
                      final user = await _authService.signInWithProvider(
                        OAuthProvider.apple,
                      );
                      if (user != null) {
                        await _handleSuccessfulLogin('apple');
                      }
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
                    final user = await _authService.signInWithProvider(
                      OAuthProvider.google,
                    );
                    if (user != null) {
                      await _handleSuccessfulLogin('google');
                    }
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
                      final user = await _authService.signInWithProvider(
                        OAuthProvider.kakao,
                      );
                      if (user != null) {
                        await _handleSuccessfulLogin('kakao');
                      }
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
