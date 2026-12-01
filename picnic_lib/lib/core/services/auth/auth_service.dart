import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:picnic_lib/core/errors/auth_exception.dart';
import 'package:picnic_lib/core/services/auth/auth_service_helper.dart';
import 'package:picnic_lib/core/services/auth/social_login/apple_login.dart';
import 'package:picnic_lib/core/services/auth/social_login/google_login.dart';
import 'package:picnic_lib/core/services/auth/social_login/kakao_login.dart';
import 'package:picnic_lib/core/services/device_manager.dart';
import 'package:picnic_lib/core/services/network_connectivity_service.dart';
import 'package:picnic_lib/core/services/secure_storage_service.dart';
import 'package:picnic_lib/core/utils/logger.dart';
import 'package:picnic_lib/data/models/common/social_login_result.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supa;
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class SocialLogin {
  Future<SocialLoginResult> login();

  Future<void> logout();
}

class AuthTimeouts {
  const AuthTimeouts({
    this.networkCheck = const Duration(seconds: 5),
    this.sessionRecovery = const Duration(seconds: 10),
    this.tokenRefresh = const Duration(seconds: 8),
    this.tokenExpiration = const Duration(hours: 1),
  });

  final Duration networkCheck;
  final Duration sessionRecovery;
  final Duration tokenRefresh;
  final Duration tokenExpiration;
}

class AuthService {
  final SecureStorageService _storageService;
  final NetworkConnectivityService _networkService;
  final Map<supa.OAuthProvider, SocialLogin> _loginProviders;

  static const _timeouts = AuthTimeouts();
  final _sessionController = StreamController<Session?>.broadcast();

  AuthService({
    SecureStorageService? storageService,
    NetworkConnectivityService? networkService,
    Map<supa.OAuthProvider, SocialLogin>? loginProviders,
  }) : _storageService = storageService ?? SecureStorageService(),
       _networkService = networkService ?? NetworkConnectivityService(),
       _loginProviders = loginProviders ?? _createDefaultLoginProviders();

  /// 테스트에서 소셜 로그인을 대신한다. 테스트 뒤에 null 로 되돌린다.
  @visibleForTesting
  static Map<supa.OAuthProvider, SocialLogin>? testLoginProviders;

  static Map<supa.OAuthProvider, SocialLogin> _createDefaultLoginProviders() =>
      testLoginProviders ??
      {
        // Google 로그인 재활성화 - 플랫폼별 권장 설정 적용
        supa.OAuthProvider.google: GoogleLogin(),
        supa.OAuthProvider.apple: AppleLogin(),
        supa.OAuthProvider.kakao: KakaoLogin(),
      };

  /// [onSignedIn] 은 세션이 생긴 직후, 다른 일을 기다리기 전에 불린다. 이 로그인의
  /// 계정을 잡아 두는 데 쓴다. 뒤의 작업을 기다리는 동안 계정이 바뀔 수 있다.
  Future<supa.User?> signInWithProvider(
    supa.OAuthProvider provider, {
    void Function()? onSignedIn,
  }) async {
    try {
      if (await DeviceManager.isDeviceBanned()) {
        throw PicnicAuthExceptions.deviceBanned();
      }

      final socialLogin = _loginProviders[provider];
      if (socialLogin == null) {
        throw PicnicAuthExceptions.unsupportedProvider(provider.name);
      }

      if (!await _networkService.checkOnlineStatus()) {
        throw PicnicAuthExceptions.network();
      }

      final result = await socialLogin.login();
      if (result.idToken == null) {
        throw PicnicAuthExceptions.invalidToken();
      }

      final response = await supabase.auth.signInWithIdToken(
        provider: provider,
        idToken: result.idToken!,
      );

      if (response.session == null || response.user == null) {
        throw PicnicAuthExceptions.invalidToken();
      }
      onSignedIn?.call();

      await DeviceManager.registerDevice(response.user!.id);

      await _saveAndNotifySession(response.session!);

      // 세션 동기화 대기 - 시뮬레이터에서 메모리 동기화가 늦을 수 있음
      await Future.delayed(const Duration(milliseconds: 100));

      // 국가 추적 (로그인 직후)
      await _trackCountry('login');
      return response.user;
    } catch (e, s) {
      logger.e('Error during sign in:', error: e, stackTrace: s);
      rethrow;
    }
  }

  Future<bool> recoverSession() async {
    try {
      // 1. Supabase SDK가 이미 세션을 복원했는지 확인 (SharedPreferences 기반)
      final sdkSession = supabase.auth.currentSession;
      if (sdkSession != null && !_isSessionExpired(sdkSession)) {
        logger.i('Supabase SDK already restored session for user: ${supabase.auth.currentUser?.id}');
        // SecureStorage도 동기화 (백업용)
        await _storageService.saveSession(sdkSession);
        _sessionController.add(sdkSession);
        await DeviceManager.updateLastSeen();
        return true;
      }

      if (!await _networkService.checkOnlineStatus()) {
        logger.w('Cannot recover session - offline');
        return false;
      }

      // 2. SDK 세션이 만료된 경우 refresh 시도
      if (sdkSession != null && _isSessionExpired(sdkSession)) {
        logger.i('SDK session expired, attempting refresh');
        return await _refreshSession();
      }

      // 3. SDK에 세션이 없으면 SecureStorage에서 복원 시도 (폴백)
      final storedSession = await _storageService.getSession();
      if (storedSession == null) {
        logger.w('No stored session found in SDK or SecureStorage');
        return false;
      }

      if (_isSessionExpired(storedSession)) {
        logger.i('Stored session expired, attempting refresh');
        return await _refreshSession();
      }

      // SecureStorage 세션으로 복구 시도
      try {
        final response = await supabase.auth
            .recoverSession(jsonEncode(storedSession))
            .timeout(_timeouts.sessionRecovery);

        if (response.session != null) {
          await DeviceManager.updateLastSeen();
          await _saveAndNotifySession(response.session!);
          return true;
        }
      } catch (e, s) {
        logger.e(
          'Session recovery from SecureStorage failed, trying refresh',
          error: e,
          stackTrace: s,
        );
      }

      // 복구 실패시 refresh 시도
      return await _refreshSession();
    } catch (e, s) {
      logger.e('Session recovery failed', error: e, stackTrace: s);
      await _handleAuthError(e);
      return false;
    }
  }

  bool _isSessionExpired(Session session) {
    return AuthServiceHelper.isSessionExpired(session.expiresAt!);
  }

  Future<bool> refreshSession() async {
    try {
      if (!await _networkService.checkOnlineStatus()) {
        logger.w('Cannot refresh session - offline');
        return false;
      }

      final session = await _storageService.getSession();
      if (session == null) {
        logger.w('No stored session found');
        return false;
      }

      // 리프레시 토큰이 없으면 에러를 발생시키지 않고 조용히 스킵
      final refreshToken = session.refreshToken;
      if (refreshToken == null || refreshToken.isEmpty) {
        logger.w('No refresh token available - skipping refresh');
        return false;
      }

      final response = await supabase.auth.refreshSession().timeout(
        _timeouts.tokenRefresh,
      );

      if (response.session != null) {
        await _saveAndNotifySession(response.session!);
        await DeviceManager.updateLastSeen();
        // 국가 추적 (토큰 갱신 직후)
        await _trackCountry('token_refresh');
        return true;
      }

      return false;
    } catch (e, s) {
      // 세션 누락(400)과 같은 케이스는 사용자 흐름상 정상적인 상황일 수 있으므로 경고만 남기고 종료
      if (e is AuthException && e.statusCode == "400") {
        logger.w('Refresh skipped due to missing auth session (400)');
        return false;
      }

      logger.e('Error refreshing session', error: e, stackTrace: s);
      await _handleAuthError(e);
      return false;
    }
  }

  // Private refresh method for internal use
  Future<bool> _refreshSession() => refreshSession();

  /// 지금 세션만 로그아웃한다. 세션은 이 함수를 부른 턴에 지워진다. 그 뒤에 다른
  /// 계정이 로그인했으면 남은 정리를 하지 않는다.
  Future<void> signOutCurrentSession() async {
    final session = supabase.auth.currentSession;
    if (session == null) return;
    final signedOut = supabase.auth.signOut();
    try {
      await signedOut;
    } catch (e, s) {
      logger.w('Sign out request failed', error: e, stackTrace: s);
    }
    if (supabase.auth.currentSession != null) return;
    await _storageService.clearSession();
    _sessionController.add(null);
    if (supabase.auth.currentSession != null) return;
    try {
      await _logoutFromProvider(_getProviderFromSession(session));
    } catch (e, s) {
      logger.w('Social provider logout failed', error: e, stackTrace: s);
    }
  }

  Future<void> signOut() async {
    // Best-effort logout: 소셜 provider logout 이 unknown 에러로 실패해도
    // local auth state 는 항상 정리한다. provider logout 자체는 idempotent
    // 하므로 silent fail 이 사용자 UX 에 더 좋고, unknown 에러는 PicnicAuth
    // Exceptions.unknown 으로 wrap 되어 Sentry 에 노이즈로 쌓였음
    // (PICNIC-APP-4XS: GoogleLogin.logout unknown — 7u/9e).
    try {
      final session = await _storageService.getSession();
      if (session != null) {
        final provider = _getProviderFromSession(session);
        try {
          await _logoutFromProvider(provider);
        } catch (e, s) {
          logger.w(
            'Social provider logout failed (proceeding with local cleanup)',
            error: e,
            stackTrace: s,
          );
        }
        await DeviceManager.updateLastSeen();
      }
    } finally {
      await _clearAuthState();
    }
  }

  Future<void> _logoutFromProvider(supa.OAuthProvider provider) async {
    final socialLogin = _loginProviders[provider];
    if (socialLogin != null) {
      await socialLogin.logout();
      logger.i('Social provider logout successful: ${provider.name}');
    }
  }

  supa.OAuthProvider _getProviderFromSession(Session session) {
    try {
      final jwt = session.accessToken;
      final parts = jwt.split('.');
      if (parts.length != 3) throw const FormatException('Invalid JWT format');

      final payload = String.fromCharCodes(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final data = jsonDecode(payload);

      final provider = data['provider'] as String?;
      return _parseProvider(provider);
    } catch (e, s) {
      logger.e(
        'Error extracting provider from session',
        error: e,
        stackTrace: s,
      );
      return supa.OAuthProvider.google; // 기본값 반환
    }
  }

  supa.OAuthProvider _parseProvider(String? provider) {
    return AuthServiceHelper.parseProvider(provider);
  }

  Future<void> _handleAuthError(dynamic error) async {
    logger.e('Handling auth error: $error');
    if (_shouldClearSession(error)) {
      await _clearAuthState();
    }
  }

  bool _shouldClearSession(dynamic error) {
    return AuthServiceHelper.shouldClearSession(error);
  }

  Future<void> _saveAndNotifySession(Session session) async {
    await _storageService.saveSession(session);
    _sessionController.add(session);
  }

  // Edge Function 호출로 접속 국가 기록
  Future<void> _trackCountry(String source) async {
    try {
      if (supabase.auth.currentUser == null) return;
      await supabase.functions.invoke(
        'track-country',
        body: {'source': source},
      );
    } catch (e, s) {
      logger.w('track-country invoke failed: $e', stackTrace: s);
    }
  }

  Future<void> _clearAuthState() async {
    await supabase.auth.signOut();
    await _storageService.clearSession();
    _sessionController.add(null);
    logger.i('Auth state cleared');
  }

  Stream<Session?> get sessionStream => _sessionController.stream;

  Future<void> dispose() async {
    await _sessionController.close();
  }
}
