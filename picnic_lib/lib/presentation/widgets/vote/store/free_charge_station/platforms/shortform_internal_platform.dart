// import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:picnic_lib/core/errors/anti_abuse_exception.dart';
import 'package:picnic_lib/core/services/device_manager.dart';
import 'package:picnic_lib/core/utils/rate_limited_handler.dart';
import 'package:picnic_lib/presentation/widgets/anti_abuse/rate_limited_dialog.dart';
import 'package:picnic_lib/presentation/widgets/vote/store/free_charge_station/ad_platform.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:video_player/video_player.dart';
import 'package:picnic_lib/core/config/environment.dart';
import 'package:picnic_lib/data/models/ad/ad_reward_status.dart';
import 'package:picnic_lib/presentation/providers/ad_reward_provider.dart';
import 'package:picnic_lib/presentation/providers/ad_reward_recovery_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:picnic_lib/presentation/widgets/vote/store/free_charge_station/platforms/ad_shortform_fullscreen_page.dart';
import 'package:picnic_lib/presentation/widgets/vote/store/free_charge_station/platforms/internal_shortform_reward_session.dart';
import 'package:picnic_lib/presentation/widgets/vote/store/free_charge_station/platforms/internal_shortform_reward_flow.dart';
import 'package:picnic_lib/presentation/widgets/vote/store/free_charge_station/platforms/ad_first_frame_attempt.dart';

/// 한 번에 하나의 광고 세션만 열리게 하는 재진입 래치.
///
/// [run] 은 **동기적으로** 잠근다. `showAd()` 는 `await` 없이 발사되고 그 안의
/// 첫 `await`(`safelyExecute` 의 `checkLogin`)까지만 동기이므로, 그 사이에 들어온
/// 두 번째 탭을 막으려면 잠금이 첫 await 앞에 있어야 한다.
///
/// 래치는 광고 세션이 끝날 때까지(라우트가 pop 될 때까지) 유지된다 —
/// 발급 토큰을 인스턴스 필드로 들고 있는 동안 두 번째 발급이 그것을 덮어쓰지
/// 못하게 하는 것이 목적이기 때문이다.
///
/// 지금은 쇼트폼만 쓰지만 다른 플랫폼도 같은 형태의 이중 진입을 갖고 있다면
/// [AdPlatform] 으로 올릴 수 있다.
@visibleForTesting
class AdSessionGuard {
  bool _open = false;

  /// 광고 세션이 진행 중인가.
  bool get isOpen => _open;

  /// [body] 를 실행했으면 true, 이미 세션이 열려 있어 무시했으면 false.
  ///
  /// [body] 가 던지면 래치를 풀고 그대로 전파한다 — 물린 채로 남으면 사용자가
  /// 광고를 영영 열지 못한다.
  Future<bool> run(Future<void> Function() body) async {
    if (_open) return false;
    _open = true;
    try {
      await body();
    } finally {
      _open = false;
    }
    return true;
  }
}

class ShortformInternalPlatform extends AdPlatform {
  ShortformInternalPlatform(
    super.ref,
    super.context,
    super.id,
    AnimationController super.animationController,
  );

  // 임시 HLS 마스터 URL 치환(ads/* 경로용) - ads 경로에서 파일명(UUID)을 추출해 동적 구성
  static const String _cloudfrontBase =
      'https://d2jrkjksiktw4e.cloudfront.net/picnic/videos/output';
  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
  );

  @visibleForTesting
  String rewriteVideoUrlIfNeeded(String? url) {
    if (url == null || url.isEmpty) return '';
    final normalized = url.split('?').first.split('#').first;

    // 1) ads/* 경로 → UUID 추출 후 CloudFront master.m3u8로 치환
    final hasAds =
        normalized.startsWith('ads/') || normalized.contains('/ads/');
    if (hasAds) {
      final segments = normalized
          .split('/')
          .where((s) => s.isNotEmpty)
          .toList();
      String? id;
      for (final s in segments) {
        final part = s.contains('.') ? s.substring(0, s.lastIndexOf('.')) : s;
        if (_uuidPattern.hasMatch(part)) {
          id = part;
          break;
        }
      }
      id ??= () {
        final last = segments.isNotEmpty ? segments.last : '';
        return last.contains('.')
            ? last.substring(0, last.lastIndexOf('.'))
            : last;
      }();
      if (id.isEmpty) return url; // 추출 실패 시 원본 유지
      return '$_cloudfrontBase/$id/master.m3u8';
    }

    // 2) /videos/output/* 경로 → 받은 값의 ID를 기준으로 CloudFront master.m3u8 구성
    final pathOnly = () {
      final uri = Uri.tryParse(normalized);
      return uri?.path.isNotEmpty == true ? uri!.path : normalized;
    }();
    if (pathOnly.contains(RegExp(r'/videos/output/'))) {
      final segs = pathOnly.split('/').where((s) => s.isNotEmpty).toList();
      final idx = segs.indexWhere((s) => s == 'videos');
      if (idx != -1 && idx + 2 < segs.length && segs[idx + 1] == 'output') {
        var idSeg = segs[idx + 2];
        idSeg = idSeg.contains('.')
            ? idSeg.substring(0, idSeg.lastIndexOf('.'))
            : idSeg;
        if (idSeg.isNotEmpty) {
          return '$_cloudfrontBase/$idSeg/master.m3u8';
        }
      }
    }

    // 그 외에는 원본 유지
    return url;
  }

  /// 광고 세션 재진입 래치. 아래 토큰 필드가 세션 간에 공유되므로,
  /// 한 번에 한 세션만 열려야 토큰이 섞이지 않는다.
  final _session = AdSessionGuard();

  String? _viewToken;
  String? _moreToken;
  String? _videoUrl;
  String? _ctaUrl;
  VideoPlayerController? _controller;
  bool _viewCalled = false;
  final _rewardSession = InternalShortformRewardSession();

  @override
  Future<void> initialize() async {
    // 별도 초기화 없음
  }

  @override
  Future<void> showAd() async {
    // 연타로 라우트가 둘 열리면 두 세션이 아래 `_viewToken`/`_moreToken` 을
    // 공유해, 나중에 끝난 발급이 앞선 라우트의 토큰을 덮어쓴다. 그러면 시청·
    // 클릭이 화면에 보이는 광고가 아닌 다른 impression 에 귀속된다 (PICNIC-2551).
    final started = await _session.run(runAdSession);
    if (!started) {
      logInfo('showAd ignored: a shortform ad session is already open');
    }
  }

  /// 광고 세션 본체 — [showAd] 의 래치 안에서만 실행된다.
  ///
  /// 별도 메서드인 이유는 테스트 seam 이다. 이게 없으면 재진입 방지를
  /// 검증하려고 네트워크(`checkAdsLimit`)·Navigator·비디오 플레이어를 전부
  /// 세워야 하고, 결국 [AdSessionGuard] 만 단위 테스트하게 된다 — 그러면
  /// `showAd()` 가 가드를 **거치지 않도록** 바뀌어도 테스트가 통과한다.
  @visibleForTesting
  Future<void> runAdSession() async {
    // 탭 → 첫 프레임 측정은 가드를 통과한 시도마다 하나. 시작 시각은 로그인·
    // 한도 사전 확인과 발급 요청보다 먼저 잡는다(여기까지 탭과 같은 동기 구간).
    final attempt = _firstFrame = createFirstFrameAttempt();
    var opened = false;
    try {
      await safelyExecute(() async {
        opened = true;
        try {
          startButtonAnimation();
          // 사전 발급은 생략하고 라우트 진입 시점에 최신 토큰 발급
          stopAllAnimations();
          await _play(attempt);
        } catch (_) {
          attempt?.finish(AdFirstFrameOutcome.error);
          rethrow;
        }
      }); // checkAdsLimit 수행 (기본값)
    } finally {
      // 화면이 이미 결과를 냈으면 무시된다. 사전 확인에서 멈췄으면 광고가
      // 열리지 않은 것이고, 열렸다면 화면이 닫힌 것이다(사유가 없으면
      // `route_removed`). 앱 생명주기는 측정 객체가 탭 시점부터 직접 본다.
      if (opened) {
        attempt?.finishOnDispose();
      } else {
        attempt?.finish(preflightOutcomeFor(lastPreflightStatus));
      }
      if (identical(_firstFrame, attempt)) _firstFrame = null;
    }
  }

  /// 광고가 열리지 않은 사전 확인의 측정 결과.
  ///
  /// 실제 거절(로그인 안 함, 서버 비활성, 시간·일일 한도)만
  /// `preflight_rejected` 다. 한도 확인 요청 실패, 판정하지 못한 경우(화면
  /// 사라짐·밀려남), 기록이 없는 경우는 `preflight_failed` 로 따로 센다.
  @visibleForTesting
  static AdFirstFrameOutcome preflightOutcomeFor(AdPreflightStatus? status) =>
      switch (status) {
        AdPreflightStatus.loginRequired ||
        AdPreflightStatus.disabled ||
        AdPreflightStatus.limitExceeded =>
          AdFirstFrameOutcome.preflightRejected,
        AdPreflightStatus.checkFailed ||
        AdPreflightStatus.inactive ||
        AdPreflightStatus.passed ||
        null => AdFirstFrameOutcome.preflightFailed,
      };

  /// 탭 → 첫 프레임 측정 생성(테스트 seam). 앱이 계측을 켜지 않았으면
  /// ([AdFirstFrameTelemetry.enabled], ttja) null — 아무것도 기록하지 않는다.
  @visibleForTesting
  AdFirstFrameAttempt? Function() createFirstFrameAttempt = () =>
      AdFirstFrameTelemetry.enabled ? AdFirstFrameAttempt() : null;

  /// 진행 중인 시도의 측정. 발급 단계의 anti-abuse 차단을 기록하는 데 쓴다.
  AdFirstFrameAttempt? _firstFrame;

  Future<void> _play(AdFirstFrameAttempt? attempt) async {
    try {
      await Navigator.of(context).push(
        PageRouteBuilder(
          opaque: true,
          pageBuilder: (_, _, _) => AdShortformFullscreenPage(
            videoUrl: _videoUrl ?? '',
            ctaUrl: _ctaUrl,
            // ad_request 를 보낸 구좌의 GA4 컨텍스트를 그대로 넘겨,
            // ad_impression / ad_cta_click / earn_virtual_currency 가 같은
            // 카테고리·재화로 기록되게 한다.
            ga4: ga4AdContext,
            onViewComplete: _callView,
            onCtaClick: _reportMoreClick,
            onWalletRewardPresented: _acknowledgeWalletRewardPresented,
            firstFrameAttempt: attempt,
            loadAd: () async {
              // 라우트 진입 시점에 최신 광고/토큰 발급 (만료 최소화)
              logInfo('loadAd: issuing new tokens');
              return _issueAdTokensFromRoute();
            },
          ),
          transitionsBuilder: (_, a, _, child) =>
              FadeTransition(opacity: a, child: child),
        ),
      );
    } catch (e, s) {
      logError('play failed', error: e, stackTrace: s);
      rethrow;
    }
  }

  /// loadAd 경로 — anti-abuse 매핑 + token 추출 책임을 한 군데로 모음.
  /// anti-abuse 차단 시 fullscreen 라우트를 닫고 부모 context 에서 dialog 노출 후
  /// `blocked: true` 인 빈 결과를 반환한다. 그 외 실패(예: server 오류)는 rethrow 되어
  /// fullscreen 의 _initializeFlow 가 에러 다이얼로그를 띄운다. blocked 플래그로
  /// "anti-abuse 가 이미 pop 예약" vs "그냥 실패/빈값" 을 구분해 무한펄스를 막는다.
  Future<({String videoUrl, String? ctaUrl, bool blocked})>
  _issueAdTokensFromRoute() async {
    final ownerUserId = supabase.auth.currentUser?.id;
    if (ownerUserId == null) {
      throw StateError('Authenticated user required for ad reward issue');
    }
    final supabaseUrl = Environment.supabaseUrl;
    final token = supabase.auth.currentSession?.accessToken ?? '';
    // Attach X-Device-Id for anti-abuse device-cohort signal.
    // Graceful: if retrieval fails the request proceeds without the header.
    final Map<String, String> issueHeaders = {'Authorization': 'Bearer $token'};
    try {
      final deviceId = await DeviceManager.getDeviceId();
      issueHeaders['X-Device-Id'] = deviceId;
    } catch (e) {
      logWarning(
        'Could not retrieve device ID for ad-shortform-issue header: $e',
      );
    }
    try {
      final issueClient = SupabaseClient(
        supabaseUrl,
        Environment.supabaseAnonKey,
      );
      final result = await InternalShortformIssueFlow(
        currentOwner: () => supabase.auth.currentUser?.id,
        invokeIssue: () async => (await issueClient.functions.invoke(
          'ad-shortform-issue',
          headers: issueHeaders,
        )).data,
        persist: (owner, reference) => _rewardSession.bindIssued(
          owner: owner,
          issuedReference: reference,
          persist: ref.read(pendingAdRewardStoreProvider).add,
        ),
        rewriteVideoUrl: rewriteVideoUrlIfNeeded,
      ).issue();
      _videoUrl = result.videoUrl;
      _ctaUrl = result.ctaUrl;
      logInfo('issued (route) video_url: ${_videoUrl ?? ''}');
      _viewToken = result.viewToken;
      _moreToken = result.moreToken;
      return (videoUrl: _videoUrl ?? '', ctaUrl: _ctaUrl, blocked: false);
    } catch (e) {
      final aa = mapToAntiAbuseException(e);
      if (aa is AntiAbuseException) {
        logWarning('ad-shortform-issue blocked: channel=${aa.channel}');
        // 라우트를 닫기 전에 기록해야 dispose 의 '취소'가 먼저 잡히지 않는다.
        _firstFrame?.finish(AdFirstFrameOutcome.blocked);
        _showRateLimitedAndCloseRoute(aa);
        // anti-abuse 차단: route pop + rate-limited dialog 는 여기서 처리됨.
        // blocked:true 로 fullscreen 이 중복 에러 다이얼로그를 띄우지 않게 한다.
        return (videoUrl: '', ctaUrl: null, blocked: true);
      }
      // anti-abuse 가 아닌 실패는 rethrow → fullscreen 이 에러 다이얼로그 + pop.
      rethrow;
    }
  }

  /// fullscreen 라우트 close + 부모 context 에서 anti-abuse 다이얼로그 표시.
  void _showRateLimitedAndCloseRoute(AntiAbuseException restriction) {
    if (context.mounted) {
      Navigator.of(context, rootNavigator: true).maybePop();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        showRateLimitedDialog(
          context,
          channel: restriction.channel,
          rawCode: restriction.rawCode,
        );
      }
    });
  }

  void _onProgress() {
    final v = _controller;
    if (v == null) return;
    if (!_viewCalled &&
        v.value.isInitialized &&
        v.value.position >= v.value.duration) {
      _viewCalled = true;
      _callView();
    }
  }

  Future<InternalShortformViewResponse> _callView() async {
    if (_rewardSession.reference == null) {
      throw StateError('No issued impression for view callback');
    }
    if ((_viewToken ?? '').isEmpty) {
      throw StateError('No issued view token');
    }
    return buildViewRecoveryFlow(
      InternalShortformViewFlow(
        session: _rewardSession,
        currentOwner: () => supabase.auth.currentUser?.id,
        invokeCallback: () async => (await supabase.functions.invoke(
          'callback-ad-shortform-view',
          body: {'token': _viewToken},
        )).data,
        parse: ref.read(adRewardRepositoryProvider).parseInternalViewResponse,
      ),
    ).report();
  }

  /// 시청 콜백의 결과를 보상 파이프라인에 연결한다.
  ///
  /// `callback-ad-shortform-view` 는 네트워크 왕복이고, 그 동안 사용자가 광고를
  /// 닫으면 이 플랫폼을 만든 Consumer 가 사라진다. [AdPlatform.ref] 는
  /// `WidgetRef` 라 그 뒤의 `read` 는 던지며, 통계 경로는 그 예외를 삼킨다 —
  /// 서버가 이미 확정한 GRANTED 가 조용히 사라지는 자리였다.
  ///
  /// 그래서 keepAlive 인 [adRewardRecoveryProvider] 의 notifier 를 **왕복을
  /// 시작하기 전에** 한 번 잡아 둔다. 잡아 둔 뒤로는 콜백이 언제 돌아오든
  /// `WidgetRef` 를 다시 읽지 않는다.
  @visibleForTesting
  InternalShortformViewRecoveryFlow buildViewRecoveryFlow(
    InternalShortformViewFlow view,
  ) {
    // 왕복을 시작하기 전에, Consumer 가 아직 살아 있는 지금 잡는다.
    final recovery = ref.read(adRewardRecoveryProvider.notifier);
    return InternalShortformViewRecoveryFlow(
      view: view,
      poll: (ownerUserId, reference) =>
          recovery.poll(ownerUserId: ownerUserId, reference: reference),
      // 서버가 이미 지급을 확정해 돌려준 시청 건. 영수증이 뜨기 전에, 그리고
      // 사용자가 광고를 바로 닫아 route 가 사라져도 통계에 남긴다.
      onGrantConfirmed: (ownerUserId, status) => recovery.recordConfirmedGrant(
        ownerUserId: ownerUserId,
        status: status,
      ),
      onPollError: (error, stackTrace) {
        logError(
          'Internal reward polling failed',
          error: error,
          stackTrace: stackTrace,
        );
      },
    );
  }

  /// '더보기' 이동 시점에 클릭을 서버에 남긴다 — 어드민 캠페인 리포트의
  /// `more_clicks`(= `ad_impressions.more_completed_at`) 가 이 호출로만 채워진다.
  /// 보상과 무관한 통계라 실패해도 로그만 남기고 광고 흐름은 그대로 둔다.
  ///
  /// 성공 여부를 돌려줘야 [AdCtaClickReporter] 가 실패한 기록을 재시도할 수 있다.
  Future<bool> _reportMoreClick() async {
    return InternalShortformMoreClickFlow(
      moreToken: _moreToken,
      issuedOwner: _rewardSession.ownerUserId,
      currentOwner: () => supabase.auth.currentUser?.id,
      invokeCallback: (token) async => (await supabase.functions.invoke(
        'callback-ad-shortform-more',
        body: {'token': token},
      )).data,
      onError: (error, stackTrace) {
        logWarning('Internal shortform more-click report failed: $error');
      },
    ).report();
  }

  Future<void> _acknowledgeWalletRewardPresented(
    AdRewardStatusModel status,
  ) async {
    final ownerUserId = _rewardSession.ownerUserId;
    if (ownerUserId == null) {
      throw StateError('No issued owner for ad reward acknowledgement');
    }
    await ref
        .read(adRewardRecoveryProvider.notifier)
        .acknowledgePresented(ownerUserId: ownerUserId, status: status);
  }

  @override
  Future<void> handleError(error, StackTrace? stackTrace) async {
    logError('internal shortform error', error: error, stackTrace: stackTrace);
  }

  @override
  void dispose() {
    try {
      _controller?.removeListener(_onProgress);
      _controller?.dispose();
    } catch (_) {}
    super.dispose();
  }
}
