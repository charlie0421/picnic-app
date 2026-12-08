import 'dart:async';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:picnic_lib/core/analytics/auth_analytics_reporter.dart';
import 'package:picnic_lib/core/config/environment.dart';
import 'package:picnic_lib/core/services/account_deletion_handler.dart';
import 'package:picnic_lib/core/services/profile_image_diagnostics.dart';
import 'package:picnic_lib/core/services/purchase_diagnostics.dart';
import 'package:picnic_lib/core/services/auth/auth_owner.dart';
import 'package:picnic_lib/core/services/auth/auth_service.dart';
import 'package:picnic_lib/core/services/device_manager.dart';
import 'package:picnic_lib/core/services/network_connectivity_service.dart';
import 'package:picnic_lib/core/services/update_service.dart';
import 'package:picnic_lib/core/utils/app_initializer_helper.dart';
import 'package:picnic_lib/core/utils/deep_link_handler.dart';
import 'package:picnic_lib/core/utils/logger.dart';
import 'package:picnic_lib/core/utils/privacy_consent_manager.dart';
import 'package:picnic_lib/core/utils/shorebird_utils.dart';
import 'package:picnic_lib/core/utils/startup_readiness.dart';
import 'package:picnic_lib/core/utils/system_ui_initializer.dart';
import 'package:picnic_lib/core/services/push_token_service.dart';
import 'package:picnic_lib/core/services/branch_link_service.dart';
import 'package:picnic_lib/core/services/app_badge_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:picnic_lib/core/utils/token_refresh_manager.dart';
import 'package:picnic_lib/core/utils/ui.dart';
import 'package:picnic_lib/core/utils/virtual_machine_detector.dart';
import 'package:picnic_lib/presentation/common/navigator_key.dart';
import 'package:picnic_lib/presentation/widgets/vote/store/free_charge_station/platforms/admob_platform.dart';
import 'package:picnic_lib/presentation/widgets/vote/store/free_charge_station/platforms/ad_first_frame_sentry.dart';
import 'package:picnic_lib/presentation/providers/app_initialization_provider.dart';
import 'package:picnic_lib/presentation/providers/app_setting_provider.dart';
import 'package:picnic_lib/presentation/providers/check_update_provider.dart';
import 'package:picnic_lib/presentation/providers/global_media_query.dart';
import 'package:picnic_lib/presentation/providers/product_provider.dart';
import 'package:picnic_lib/presentation/providers/required_agreement_gate_provider.dart';
import 'package:picnic_lib/presentation/providers/user_info_provider.dart';
import 'package:picnic_lib/core/utils/firebase_analytics_utils.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tapjoy_offerwall/tapjoy_offerwall.dart';
import 'package:timezone/data/latest.dart' as tz;

class StartupCheckOperations {
  const StartupCheckOperations({
    required this.checkNetwork,
    required this.checkUpdate,
    required this.checkBan,
  });

  final Future<bool> Function() checkNetwork;
  final Future<UpdateInfo> Function({required bool forceRefresh}) checkUpdate;
  final Future<bool> Function() checkBan;
}

/// Portal 을 보여 준 뒤의 백그라운드 작업이 부르는 기기 기능(상품 정보, 배지, 알림).
///
/// 테스트는 이것만 바꾼다. 작업을 시작하는 코드와 알림 탭 핸들러는 실제 것을 쓴다.
class BackgroundTaskOperations {
  const BackgroundTaskOperations({
    required this.preloadProducts,
    required this.syncBadge,
    required this.initializePush,
  });

  final FutureOr<void> Function(WidgetRef ref) preloadProducts;
  final FutureOr<void> Function() syncBadge;
  final FutureOr<void> Function({
    required void Function(RemoteMessage) onNotificationTap,
    required void Function(String) onActionUrlTap,
  })
  initializePush;
}

class AppInitializer {
  static Future<void> initializeBasics() async {
    WidgetsFlutterBinding.ensureInitialized();
    logger.i('Widget binding initialized');
    BindingBase.debugZoneErrorsAreFatal = true;
    await initializeGlobalErrorHandling();
  }

  /// MaterialApp 초기화 대기
  static Future<void> _waitForMaterialAppInitialization(
    BuildContext context,
  ) async {
    // MaterialApp이 초기화될 때까지 잠시 대기
    await Future.delayed(const Duration(milliseconds: 200));
    logger.d('MaterialApp 초기화 대기 완료');
  }

  static Future<void> initializeEnvironment(String environment) async {
    logger.i('Initializing environment config...');
    await Environment.initConfig(environment);
    logger.i('Environment config initialized');
  }

  static Future<void> initializeSentry() async {
    logger.i('Initializing Sentry...');
    await SentryFlutter.init((options) {
      options.dsn = kIsWeb
          ? Environment.sentryWebDsn
          : Environment.sentryAppDsn;
      options.tracesSampleRate = Environment.sentryTraceSampleRate;
      options.profilesSampleRate = Environment.sentryProfileSampleRate;
      options.enableAutoSessionTracking = !kDebugMode;
      // Session replay는 Sentry 9.0.0에서 API가 변경됨 - 추후 업데이트 필요
      // options.experimental.replay.sessionSampleRate = Environment.sentrySessionSampleRate;
      // options.experimental.replay.onErrorSampleRate = Environment.sentryErrorSampleRate;
      options.debug = kDebugMode;
      options.maxBreadcrumbs = 50;
      options.attachStacktrace = true;
      options.enableAutoNativeBreadcrumbs = true;
      options.enableNativeCrashHandling = true;
      options.enableTimeToFullDisplayTracing = false;
      options.addInAppInclude('sentry-debug-meta.properties');

      // ANR 진단 강화 (PICNIC-APP-45E 등)
      // - attachThreads: ANR/crash 시점에 모든 thread stack 을 함께 캡처해
      //   main thread 가 어디서 블로킹됐는지 식별 가능하게 만든다.
      // - anrEnabled/anrTimeoutInterval 은 default true/5s 이지만, 의도를
      //   명시적으로 둬 향후 옵션 변경 가능성을 readable 하게 유지.
      options.attachThreads = true;
      options.anrEnabled = true;
      options.anrTimeoutInterval = const Duration(seconds: 5);

      // iOS AppHang threshold 를 default 2s → 3s 로 상향 (PICNIC-APP-4YV 등).
      // 4YV (46u/124e) 의 culprit 이 ChangeNotifier._removeAt, Subtype6TestCache,
      // DefaultNullableTypeTest, CallBootstrapNative 등으로 매우 분산 — 단일 코드
      // 버그가 아니라 메모리 부족 iOS 단말(예: iPhone X free_memory 60MB)의 burst
      // CPU 정체가 다양한 hot path 에서 잡힌 결과. 2s 는 iOS watchdog kill 임계
      // (~4-6s) 대비 과민 — 3s 는 사용자가 체감하는 freeze 만 추적하면서 노이즈
      // 큰 폭 감소. 4s+ 는 watchdog 와 가까워 진짜 hang 을 놓칠 위험이 있어 3s 가 균형점.
      options.appHangTimeoutInterval = const Duration(seconds: 3);

      // 네이티브 SDK 의 URLSession/OkHttp 자동 5xx 캡쳐(SentryNetworkTracker)
      // 를 끈다. 이 경로는 Flutter beforeSend 를 우회하므로 광고 SDK
      // (Pangle/AdMob/Branch 등) 의 텔레메트리 5xx 가 그대로 누적된다
      // (PICNIC-APP-9E: 8216 events / 323 users). 우리 백엔드 5xx 는
      // PostgrestException / FunctionException 같은 SDK 별 exception 으로
      // 이미 캡쳐되므로 시야 손실 없음.
      //
      // sentry_flutter 9.14+ 의 captureNativeFailedRequests 만 false 로 두어
      // Dart-side (SentryHttpClient/dio) 캡쳐 동작은 그대로 유지한다.
      options.captureNativeFailedRequests = false;

      // FlutterErrorDetails.silent 프레임워크 에러(사실상 이미지 파이프라인
      // 전용)를 리포팅할지. SDK 기본값과 같은 false 지만, "우연히 기본값"이
      // 아니라 결정이라는 걸 드러내려고 명시적으로 대입한다.
      // 근거와 트레이드오프는 상수 doc 참조.
      options.reportSilentFlutterErrors =
          AppInitializerHelper.reportSilentFlutterErrors;

      options.beforeSend = (event, hint) {
        // 결제 실패 보고는 네이티브 보강(LoadContextsIntegration) 뒤인 여기서
        // 계약(브레드크럼 없음·보고 시점 계정)을 다시 적용한다. 다른 이벤트는
        // 그대로 통과한다.
        event = PurchaseDiagnostics.sanitizeForSend(event, hint);
        // 프로필 사진 변경 보고는 같은 위치에서 닫힌 필드 목록으로 다시 만들고
        // 첨부를 뺀다. 다른 이벤트는 그대로 통과한다.
        event = ProfileImageDiagnostics.sanitizeForSend(event, hint);
        // AdMob 표시 진단도 네이티브 식별자·원문 breadcrumb 를 제거한다.
        event = AdmobPlatform.sanitizeForSend(event, hint);
        final exception = event.exceptions?.firstOrNull;
        final exceptionValue = exception?.value ?? '';
        final exceptionType = exception?.type ?? '';

        // App Hanging / ANR culprit 매칭용 — stack 의 광고 SDK frame 검출
        // (PICNIC-APP-45E/45S/56S 등의 PAG/GAD/Tapjoy/Branch 노이즈 차단).
        final stackFrameFunctions =
            exception?.stackTrace?.frames
                .map((f) => f.function ?? '')
                .toList() ??
            const <String>[];

        // system-only ANR 판별용 — stack 이 전부 system frame (inApp=false) 이면
        // 우리가 분석할 수 있는 정보가 없는 ANR (PICNIC-APP-45E 등).
        final stackFrameInApp =
            exception?.stackTrace?.frames
                .map((f) => f.inApp ?? false)
                .toList() ??
            const <bool>[];

        // Reactive ACCOUNT_DELETED handling: any Edge Function 403 with
        // code ACCOUNT_DELETED triggers a one-shot local sign-out so the
        // soft-deleted user stops generating repeated 403s on subsequent
        // provider builds. Idempotent within the app session — safe to
        // fire on every matching event.
        if (exceptionType == 'FunctionException' &&
            AccountDeletionHandler.isAccountDeleted(
              sentryValue: exceptionValue,
            )) {
          unawaited(AccountDeletionHandler.signOutForAccountDeleted());
        }

        final shouldFilter = AppInitializerHelper.shouldFilterSentryEvent(
          sentryEnabled: Environment.enableSentry,
          isDebugMode: kDebugMode,
          exceptionType: exceptionType,
          exceptionValue: exceptionValue,
          stackFrameFunctions: stackFrameFunctions,
          stackFrameInApp: stackFrameInApp,
        );

        if (shouldFilter) return null;

        // all-system ANR (PICNIC-APP-45E): 심볼화 불가한 OS 사후(AppExitInfo)
        // ANR. route/current_screen 태그로만 유의미하므로, 전량 드롭 대신
        // 볼륨 측정용 ~10% 결정론적 샘플(event id 해시 기반, 균일 분포)만
        // 유지하고 나머지는 드롭한다.
        if (AppInitializerHelper.isAllSystemAnr(
              exceptionType,
              stackFrameInApp,
            ) &&
            !AppInitializerHelper.shouldSampleKeep(
              event.eventId.toString(),
              0.10,
            )) {
          return null;
        }

        return event;
      };

      // 자체숏폼 첫 프레임 지표의 개인정보 경계. 반드시 이 콜백의 마지막에
      // 둔다: 전역 beforeSendTransaction 의 마지막 가드가 되고, 지표는 전역
      // Scope 와 분리된 Hub 로만 보낸다. 다른 트랜잭션은 바꾸지 않는다.
      AdFirstFrameSentry.install(options);
    });
    logger.i('Sentry initialized');

    // Shorebird 패치 번호를 Sentry tag 로 등록.
    // release tag(예: 1.2.27+122701) 만으로는 사용자가 OTA 패치를 적용
    // 받았는지(=어느 patch 번호인지) 구분 불가. 별도 tag 로 노출해 Sentry
    // 대시보드에서 patch 번호로 group-by/filter 가능하게 만든다.
    // SDK init 을 블로킹하지 않도록 fire-and-forget 으로 실행.
    unawaited(_tagSentryWithShorebirdPatch());
  }

  /// Reads the active Shorebird patch number and sets it as a Sentry tag.
  ///
  /// On web, Shorebird is not supported — skips silently.
  /// Failures (e.g. shorebird CLI not installed in test env) are logged
  /// but never thrown.
  static Future<void> _tagSentryWithShorebirdPatch() async {
    try {
      if (kIsWeb) return;
      final patch = await ShorebirdUtils.checkPatch();
      final patchNumber = patch?.number;
      Sentry.configureScope((scope) {
        scope.setTag(
          'shorebird.patch_number',
          patchNumber?.toString() ?? 'none',
        );
        scope.setTag('shorebird.has_patch', patchNumber != null ? 'yes' : 'no');
      });
      logger.i('🏷️ Sentry shorebird tag set: patch_number=$patchNumber');
    } catch (e, st) {
      logger.w('Sentry shorebird tag 설정 실패: $e', stackTrace: st);
    }
  }

  /// [initializeGlobalErrorHandling] 이 이미 설치됐는지. 두 번 호출하면 핸들러가
  /// 이중으로 감싸져 에러 1건당 `logger.e` 가 두 번 찍힌다.
  static bool _globalErrorHandlingInstalled = false;

  /// 테스트에서 [initializeGlobalErrorHandling] 을 다시 설치할 수 있게 하는
  /// 리셋. 프로덕션 호출처는 [initializeBasics] 하나뿐이다.
  @visibleForTesting
  static void resetGlobalErrorHandlingForTest() {
    _globalErrorHandlingInstalled = false;
  }

  /// 전역 에러 핸들러 설치. [initializeBasics] 에서 호출되므로
  /// [initializeSentry] 보다 **먼저** 실행된다. 중복 설치를 막기 위해 멱등하다
  /// (두 번째 호출은 no-op).
  ///
  /// ## 호출 순서 계약
  ///
  /// `SentryFlutter.init` 은 `FlutterErrorIntegration` 과 `OnErrorIntegration`
  /// 을 설치한다. 둘 다 init 시점의 핸들러를 보관했다가 호출하는 *체이닝*
  /// 이지만, 리포팅과 위임의 순서는 서로 반대다:
  ///
  /// * `FlutterErrorIntegration` — 먼저 리포팅하고 마지막에 위임
  ///   (`flutter_error_integration.dart` 의 `captureEvent` → `_defaultOnError`):
  ///
  ///     framework → Sentry integration (리포팅) → 이 핸들러 (진단 출력)
  ///
  /// * `OnErrorIntegration` — 먼저 위임하고, 그 반환값(`handled`)으로
  ///   mechanism 을 채운 뒤에 리포팅한다
  ///   (`on_error_integration.dart:44` → `:88`):
  ///
  ///     framework → 이 핸들러 (진단 출력) → Sentry integration (리포팅)
  ///
  /// 순서는 다르지만 역할 분담은 같다 — **리포팅은 Sentry 통합이, 로컬 진단은
  /// 이 핸들러가.** 이 핸들러가 직접 `Sentry.captureException` 을 부르지 않는
  /// 이유다.
  ///
  /// ## 왜 [FlutterError.presentError] 를 덮어쓰면 안 되는가
  ///
  /// [FlutterError.onError] 의 기본값은 [FlutterError.presentError] 다. 여기에
  /// 그냥 대입해 버리면 실패한 위젯을 지목하는 정보가 전부 사라진다 —
  /// `details.context`, `details.library`, 그리고 결정적으로
  /// `details.informationCollector` (debugCreator 위젯 체인
  /// "Row ← SizedBox ← Center ← MyScreen ← …" 를 담고 있다). 이게 없으면
  /// `RenderFlex overflowed by N pixels` 를 어느 위젯이 냈는지 특정할 수 없다.
  /// 게다가 overflow 리포팅 자체가 `RenderFlex.paint` 의 `assert` 안에 있어
  /// debug 빌드에서만 발생하므로, 콘솔이 이 정보를 볼 수 있는 유일한 경로다.
  ///
  /// ## silent 프레임워크 에러는 Sentry 로 가지 않는다 (의도)
  ///
  /// `FlutterErrorIntegration` 은 `details.silent == true` 인 에러를 건너뛴다
  /// (`flutter_error_integration.dart:35`). 이 핸들러가 직접 캡쳐하지 않으므로,
  /// silent 에러의 Sentry 이벤트도 함께 사라진다. 부수효과가 아니라 결정이며,
  /// 근거·트레이드오프·되돌리는 법은
  /// [AppInitializerHelper.reportSilentFlutterErrors] 에 적어 뒀다.
  /// (프레임워크 기본 핸들러 위임과 아래 `logger.e` 는 silent 여부와 무관하게
  /// 항상 실행된다.)
  ///
  /// ## PlatformDispatcher 경로는 이 앱에서 죽어 있다
  ///
  /// `PlatformDispatcher.onError` 는 VM 진입점(`sky_engine/lib/ui/hooks.dart`
  /// 의 `_onError` → `PlatformDispatcher._dispatchError`) 에서만 도달한다. 즉
  /// 에러가 모든 guarded zone 을 빠져나가 isolate 까지 올라왔을 때만 불린다.
  /// 그런데 `MainInitializer.initializeApp` 은 바인딩 초기화와 `runApp` 을
  /// 통째로 `runZonedGuarded` 로 감싸고, guarded zone 은 uncaught async 에러를
  /// *소비*한다 (바깥 zone 으로 재전파하지 않는다). 따라서 이 앱에서는
  /// `PlatformDispatcher.onError` 도, 그걸 감싸는 `OnErrorIntegration` 도 실제로
  /// 한 번도 불리지 않는다. 살아 있는 비동기 경로는 `MainInitializer` 의
  /// `runZonedGuarded` onError 핸들러이고, 그쪽이 `Sentry.captureException` 을
  /// 직접 호출한다 (그래서 이중 리포팅도 없다).
  ///
  /// 그럼에도 지우지 않는다. 이 메서드는 자기 호출자를 모르고, zone 래핑은
  /// `MainInitializer` 의 구현 세부이지 타입으로 강제되는 계약이 아니다. 새
  /// 진입점이 생기거나 zone 이 걷히면 이 핸들러가 그대로 정답이 되고, 특히
  /// web 은 `OnErrorIntegration` 자체가 설치되지 않으므로 아래 [kIsWeb] 캡쳐가
  /// 유일한 안전망이다. 안 불리므로 런타임 비용은 0 이고, 유일한 비용이던
  /// "죽어 있다는 사실을 아무도 모르는 것" 은 이 주석이 없앤다.
  static Future<void> initializeGlobalErrorHandling() async {
    if (_globalErrorHandlingInstalled) return;
    _globalErrorHandlingInstalled = true;

    // 기존 핸들러를 보관해 두고 감싼다.
    final previousFlutterOnError = FlutterError.onError;

    // 우리가 감싸는 대상이 프레임워크 기본 핸들러인가?
    //
    // `FlutterError.onError` 의 초기값은 `presentError` 의 *스냅샷* 이다
    // (`static FlutterExceptionHandler? onError = presentError`, 정적 필드라
    // 1회만 평가된다). 그래서 이 스냅샷을 그대로 붙들고 있으면, DevTools 가
    // structured errors 를 켜며 `FlutterError.presentError` 를
    // `_reportStructuredError` 로 바꿔치기해도(widget_inspector.dart) 반영되지
    // 않는다. 기본 핸들러를 감싼 경우에 한해 위임을 에러 발생 *시점*의
    // `FlutterError.presentError` 로 미뤄 그 스왑을 살린다. 누군가 명시적으로
    // 다른 핸들러를 꽂아 뒀다면 그건 그대로 존중한다. null(에러 출력을
    // 의도적으로 끈 경우)도 진단을 잃지 않도록 같은 갈래로 보낸다.
    final delegateToLivePresentError =
        previousFlutterOnError == null ||
        identical(previousFlutterOnError, FlutterError.presentError);

    FlutterError.onError = (details) {
      // Flutter 프레임워크 에러.
      // 1) 프레임워크 기본 진단 출력 — debug 빌드에서 에러 박스에
      //    "The relevant error-causing widget was: …" 와 위젯 생성 체인을 찍는다.
      if (delegateToLivePresentError) {
        FlutterError.presentError(details);
      } else {
        // delegateToLivePresentError 가 false 라는 것 자체가 non-null 을
        // 뜻하므로(위 `previousFlutterOnError == null ||`) 분석기가 승격한다.
        previousFlutterOnError(details);
      }

      // 2) 우리 구조화 로그.
      logger.e(
        'Flutter Error',
        error: details.exception,
        stackTrace: details.stack,
      );

      // 3) Sentry.captureException 을 여기서 호출하지 않는 것은 의도적이다.
      //    SentryFlutter.init 이 설치하는 FlutterErrorIntegration 이 이 핸들러를
      //    감싸고 있고, 이미 FlutterErrorDetails 전체(context/library/
      //    informationCollector)와 `FlutterError` mechanism 을 붙여 리포팅한다.
      //    여기서 또 캡쳐하면 mechanism/context 가 없는 빈약한 두 번째 이벤트가
      //    생기고, 그게 DeduplicationEventProcessor 경합에서 지기 때문에
      //    "안 보일 뿐" 실제로는 이중 캡쳐다.
    };

    final previousPlatformOnError = PlatformDispatcher.instance.onError;

    // 아래 핸들러는 이 앱에서 실제로 불리지 않는다 (doc 의 "PlatformDispatcher
    // 경로는 이 앱에서 죽어 있다" 참조). 미래의 진입점/zone 변경과 web 을 위한
    // 안전망으로만 남긴다.
    PlatformDispatcher.instance.onError = (error, stack) {
      // Dart Isolate 에러 (비동기 등)
      previousPlatformOnError?.call(error, stack);

      logger.e('Unhandled Asynchronous Error', error: error, stackTrace: stack);

      // FlutterError 경로와 같은 이유로 기본적으로는 캡쳐하지 않는다 —
      // OnErrorIntegration 이 이 핸들러를 감싸고 직접 리포팅한다.
      // 단 web 에서는 PlatformDispatcher.onError 가 지원되지 않아
      // OnErrorIntegration 이 아예 설치되지 않으므로, 안전망으로 남긴다.
      if (kIsWeb) {
        Sentry.captureException(error, stackTrace: stack);
      }
      return true; // 에러가 처리되었음을 알림
    };
  }

  // static Future<void> initializeMetaAudienceNetwork() async {
  //   if (!isMobile()) return;
  //   logger.i('Initializing Meta Audience Network...');
  //   FacebookAudienceNetwork.init();
  // }

  static Future<void> initializeTapjoy() async {
    if (isIOS() && Environment.tapjoyIosSdkKey == null) return;
    if (isAndroid() && Environment.tapjoyAndroidSdkKey == null) return;

    if (!isMobile()) return;

    logger.i('Initializing Tapjoy...');
    final Map<String, dynamic> optionFlags = {};
    // Tapjoy setLoggingLevel이 버전 14.2.1에서 정의되지 않음 - 일시적으로 주석 처리
    // await Tapjoy.setLoggingLevel(TJLoggingLevel.debug);
    await Tapjoy.connect(
      sdkKey: isIOS()
          ? Environment.tapjoyIosSdkKey!
          : Environment.tapjoyAndroidSdkKey!,
      options: optionFlags,
      onConnectSuccess: _onTapjoyConnectSuccess,
      onConnectFailure: _onTapjoyConnectFailure,
      onConnectWarning: _onTapjoyConnectWarning,
    );
    logger.i('Tapjoy initialized');
  }

  static Future<void> _onTapjoyConnectSuccess() async {
    logger.i('Tapjoy connected');
    Tapjoy.getPrivacyPolicy().setSubjectToGDPR(TJStatus.trueStatus);
    Tapjoy.getPrivacyPolicy().setUserConsent(TJStatus.falseStatus);
    Tapjoy.getPrivacyPolicy().setBelowConsentAge(TJStatus.unknownStatus);
    Tapjoy.getPrivacyPolicy().setUSPrivacy('1---');
    logger.i(Tapjoy.getPluginVersion());
  }

  static Future<void> _onTapjoyConnectFailure(int code, String? error) async {
    logger.e('Tapjoy connect failed: $code, $error');
  }

  static Future<void> _onTapjoyConnectWarning(int code, String? warning) async {
    logger.w('Tapjoy connect warning: $code, $warning');
  }

  static Future<void> initializeAuth() async {
    logger.i('Attempting to recover session...');
    final authService = AuthService();
    final isSessionRecovered = await authService.recoverSession().timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        logger.e('Session recovery timed out');
        return false;
      },
    );
    logger.i('Session recovery completed: $isSessionRecovered');

    // await _logStorageData();

    final tokenRefreshManager = TokenRefreshManager(authService);
    tokenRefreshManager.startPeriodicRefresh();
    logger.i('Token refresh manager started');
  }

  // static Future<void> _logStorageData() async {
  //   const storage = FlutterSecureStorage();
  //   try {
  //     final storageData = await storage.readAll();
  //     final storageDataString =
  //         storageData.entries.map((e) => '${e.key}: ${e.value}').join('\n');
  //     logger.i('보안 저장소 데이터:\n$storageDataString');
  //   } catch (e, s) {
  //     if (e is PlatformException &&
  //         (e.message?.contains('BAD_DECRYPT') == true ||
  //             e.message?.contains('error:1e000065') == true)) {
  //       logger.e('보안 저장소 복호화 오류 발생. 데이터 초기화 시도:', error: e, stackTrace: s);
  //       try {
  //         await storage.deleteAll();
  //         logger.i('보안 저장소 데이터 초기화 완료');

  //         // 새로운 보안 저장소 인스턴스 생성 시도
  //         await storage.write(key: 'test_key', value: 'test_value');
  //         await storage.delete(key: 'test_key');
  //         logger.i('새로운 보안 저장소 초기화 성공');
  //       } catch (deleteError, deleteStack) {
  //         logger.e('보안 저장소 초기화 실패:',
  //             error: deleteError, stackTrace: deleteStack);
  //         rethrow; // 상위 레벨에서 처리하도록 에러 전파
  //       }
  //     } else {
  //       logger.e('보안 저장소 읽기 실패:', error: e, stackTrace: s);
  //       rethrow;
  //     }
  //   }
  // }

  // initializeWebP() 는 제거됐다.
  //
  // 이 초기화는 WebPSupportChecker.checkSupport() 로 device_info_plus 플랫폼
  // 채널을 쳐서 OS 버전을 읽어왔지만, 그 결과(supportInfo)를 소비하는 곳은
  // 자기 자신의 로그 한 줄뿐이었다. 유일한 실사용처였던
  // PicnicCachedNetworkImage 가 CDN URL 에 f/fm 파라미터를 붙이지 않게 되면서
  // (서버가 무시하는 파라미터였고, 이 체커의 Phase 2 비동기 초기화 때문에
  // 초기 프레임과 이후 프레임이 서로 다른 캐시 키를 만들어 같은 이미지를 두 번
  // 받고 있었다) 소비처가 0 이 됐다.
  //
  // WebPSupportChecker/WebPSupportHelper 클래스 자체도 소비처가 0 이 되어
  // 함께 제거했다(picnic_cached_network_image_regression_test.dart 는
  // "위젯이 WebP 상태와 무관하게 항상 같은 URL 을 만든다" 는 사실을 이제
  // dead-param 부재 검증만으로 고정한다).

  static Future<void> initializeTimezone() async {
    logger.i('Initializing timezones...');
    tz.initializeTimeZones();
    logger.i('Timezones initialized');
  }

  static Future<void> initializePrivacyConsent() async {
    await PrivacyConsentManager.initialize();
  }

  static Future<void> logStorageData() async {
    const storage = FlutterSecureStorage();
    final storageData = await storage.readAll();

    final storageDataString = storageData.entries
        .map((e) => '${e.key}: ${e.value}')
        .join('\n');
    logger.i(storageDataString);
  }

  static Future<void> requestAppTrackingTransparency() async {
    await PrivacyConsentManager.initialize();
  }

  static Future<void> initializeAppWithSplash(
    BuildContext context,
    WidgetRef ref,
  ) async {
    try {
      final startTime = DateTime.now();
      logger.i('앱 초기화 시작: ${startTime.toString()}');

      // MaterialApp이 완전히 초기화될 때까지 대기
      await _waitForMaterialAppInitialization(context);

      // 앱 초기화 작업 수행
      final initFuture = initializeApp(navigatorKey.currentContext!, ref);

      // 최소 표시 시간 설정 (기본 2초)
      const minSplashDuration = Duration(milliseconds: 2000);

      // 초기화 완료
      await initFuture;

      // 현재까지 소요된 시간 계산
      final elapsedTime = DateTime.now().difference(startTime);
      logger.i('앱 초기화 소요 시간: ${elapsedTime.inMilliseconds}ms');

      // 최소 표시 시간보다 빨리 초기화가 완료된 경우, 차이만큼 대기
      if (elapsedTime < minSplashDuration) {
        final remainingTime = minSplashDuration - elapsedTime;
        logger.i('스플래시 화면 추가 대기 시간: ${remainingTime.inMilliseconds}ms');
        await Future.delayed(remainingTime);
      }

      logger.i('앱 초기화 및 스플래시 표시 완료');
    } catch (e, stackTrace) {
      logger.e('앱 초기화 중 오류 발생', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  static Future<void> initializeWebApp(
    BuildContext context,
    WidgetRef ref,
  ) async {
    await Future.wait([initializeApp(context, ref)]);
  }

  /// [isMobilePlatform] 과 [backgroundTaskOperations] 는 테스트가 바꾼다. 테스트를
  /// 돌리는 컴퓨터는 모바일이 아니고, 백그라운드 작업은 기기의 플러그인을 부른다.
  static Future<void> initializeApp(
    BuildContext context,
    WidgetRef ref, {
    RetryableStartupStages? startupStages,
    StartupConnectionChecks<UpdateInfo>? connectionChecks,
    StartupCheckOperations? startupCheckOperations,
    bool Function()? isActive,
    @visibleForTesting bool Function() isMobilePlatform = isMobile,
    @visibleForTesting BackgroundTaskOperations? backgroundTaskOperations,
  }) async {
    final stages = startupStages ?? RetryableStartupStages();
    bool canPublish() => context.mounted && (isActive == null || isActive());

    try {
      logger.i('앱 초기화 시작');

      if (!canPublish()) {
        logger.w('Context가 마운트되지 않아 초기화를 중단합니다.');
        return;
      }

      // MediaQuery 데이터를 안전하게 가져와서 업데이트
      try {
        final mediaQueryData = MediaQuery.maybeOf(context);
        if (mediaQueryData != null) {
          ref
              .read(globalMediaQueryProvider.notifier)
              .updateMediaQueryData(mediaQueryData);
        }
      } catch (e) {
        logger.w('MediaQuery 데이터 업데이트 중 오류: $e');
      }

      if (!canPublish()) return;

      // 필수 블로킹 초기화: 네트워크 + 업데이트 + 밴 체크
      // (결과에 따라 화면 전환이 필요하므로 Portal 표시 전에 완료)
      if (isMobilePlatform()) {
        await stages.run('app-required-mobile-checks', () async {
          await _runStartupChecks(
            ref,
            connectionChecks: connectionChecks,
            operations: startupCheckOperations,
            isActive: canPublish,
            forceRefresh: true,
          );
        });
      }

      if (!canPublish()) return;

      // Supabase 인증 상태 변경 리스너 설정 (세션 복원 이벤트를 UI에 반영)
      await stages.run('app-auth-listener', () async {
        setupSupabaseAuthListener(ref);
      });

      // 리스너 설정 전에 세션이 이미 복원된 경우, signedIn 이벤트를 놓쳤으므로
      // userInfoProvider를 invalidate하여 로그인 상태를 UI에 반영
      if (isSupabaseLoggedSafely) {
        await stages.run('app-restored-session-refresh', () async {
          logger.i('세션이 이미 복원됨 - userInfoProvider 갱신');
          ref.invalidate(userInfoProvider);
        });
      }

      await stages.run('app-initialized-state', () async {
        if (!canPublish()) return;
        ref
            .read(appInitializationProvider.notifier)
            .updateState(isInitialized: true);
      });

      // 백그라운드 초기화: Portal 표시 후 비동기로 진행
      // (메인 화면 진입을 블로킹하지 않음)
      if (isMobilePlatform()) {
        await stages.run('app-background-tasks-launch', () async {
          if (canPublish()) {
            startBackgroundTasks(ref, operations: backgroundTaskOperations);
          }
        });
      }

      logger.i('앱 초기화 완료');
    } catch (e, s) {
      logger.e('앱 초기화 중 오류 발생', error: e, stackTrace: s);
      rethrow;
    }
  }

  /// Portal 표시 후 백그라운드에서 실행되는 비필수 초기화
  ///
  /// 이 일들과 알림 탭 핸들러는 [ref] 만 쓴다. 그래서 "앱이 살아 있는가" 는 [ref] 의
  /// 주인이 살아 있는지만 본다. initializeApp 이 받은 context 와 isActive 는 보지
  /// 않는다.
  ///
  /// PICNIC 앱이 initializeApp 에 넘기는 context 는 시작 화면의 Navigator 이다. 회원
  /// 확인 화면은 확인하는 동안 그 Navigator 를 없애고, 확인 뒤에 새로 만든다
  /// (PICNIC-3353). 그래서 저장된 로그인으로 시작하면 첫 확인에서 그 context 가
  /// 사라진다. 그 context 를 보면 그 뒤의 알림 탭이 앱을 다시 시작할 때까지 모두
  /// 버려진다.
  @visibleForTesting
  static void startBackgroundTasks(
    WidgetRef ref, {
    BackgroundTaskOperations? operations,
  }) {
    final selected = operations ?? _deviceBackgroundTaskOperations;
    bool isActive() => ref.context.mounted;
    Future.microtask(() async {
      await runIndependentBackgroundTasks(
        isActive: isActive,
        preloadProducts: () => selected.preloadProducts(ref),
        syncBadge: selected.syncBadge,
        initializePush: () => selected.initializePush(
          onNotificationTap: buildPushTapHandler(ref, isActive),
          onActionUrlTap: buildActionUrlTapHandler(ref, isActive),
        ),
      );
    });
  }

  static const _deviceBackgroundTaskOperations = BackgroundTaskOperations(
    preloadProducts: _loadProducts,
    syncBadge: AppBadgeService.syncBadgeWithUnreadCount,
    initializePush: PushTokenService.initialize,
  );

  /// The handler [PushTokenService] calls for a tapped remote notification.
  @visibleForTesting
  static void Function(RemoteMessage) buildPushTapHandler(
    WidgetRef ref,
    bool Function() isActive,
  ) {
    return (RemoteMessage msg) {
      if (!isActive()) return;
      final actionUrl = msg.data['action_url'];
      if (actionUrl is! String || actionUrl.isEmpty) return;
      logger.i('[AppInitializer] Handling push notification tap: $actionUrl');
      _navigateAfterFrame(ref, actionUrl, isActive);
    };
  }

  /// The handler [PushTokenService] calls for a tapped local notification.
  @visibleForTesting
  static void Function(String) buildActionUrlTapHandler(
    WidgetRef ref,
    bool Function() isActive,
  ) {
    return (String actionUrl) {
      if (!isActive()) return;
      logger.i('[AppInitializer] Handling action URL tap: $actionUrl');
      _navigateAfterFrame(ref, actionUrl, isActive);
    };
  }

  /// Defers the deep link past the current frame and **requests** that frame.
  ///
  /// `addPostFrameCallback` only appends to the callback list; it never asks
  /// the engine for a frame. A tap that arrives while the app is idle - the
  /// normal case for a cold or background launch - would otherwise sit in the
  /// queue and the user would stay on the start screen (PICNIC-2693).
  static void _navigateAfterFrame(
    WidgetRef ref,
    String actionUrl,
    bool Function() isActive,
  ) {
    final binding = WidgetsBinding.instance;
    // 탭한 사람의 로그인. 탭은 다음 프레임 뒤에 처리되므로, 그 사이에 로그아웃하거나
    // 로그인이 바뀌면(다른 계정, 같은 계정의 새 로그인) 그 탭을 버린다. 아무도
    // 로그인하지 않았을 때의 탭은 그 뒤에 로그인한 계정에게 남는다(링크 대기 줄과 같은
    // 규칙이다. 콜드 스타트에서는 탭이 세션 복원보다 먼저 올 수 있다).
    final tappedBy = liveAuthLogin();
    binding.addPostFrameCallback((_) {
      if (!isActive()) return;
      if (tappedBy != null && !isSameAuthLogin(liveAuthLogin(), tappedBy)) {
        return;
      }
      // 로그인했지만 회원으로 확인되지 않은 계정에게는 열지 않는다(PICNIC-3353).
      // 링크 대기 줄에 세운다. 같은 계정이 확인돼 앱이 준비됐다고 알리면 한 번 열리고,
      // 그 계정이 로그아웃하거나 바뀌면 버려진다.
      if (RequiredAgreementPolicy.enforced &&
          !isMemberGateOpen(
            ref.read(requiredAgreementGateProvider),
            liveAuthUserId(),
          )) {
        BranchLinkService.instance.hold(actionUrl);
        return;
      }
      handleDeepLink(ref, actionUrl);
    });
    binding.ensureVisualUpdate();
  }

  /// Starts optional startup work independently. In particular, an OS-owned
  /// notification permission sheet is intentionally unbounded user input and
  /// must not defer product preload or badge reconciliation.
  @visibleForTesting
  static Future<void> runIndependentBackgroundTasks({
    required bool Function() isActive,
    required FutureOr<void> Function() preloadProducts,
    required FutureOr<void> Function() syncBadge,
    required FutureOr<void> Function() initializePush,
  }) async {
    if (!isActive()) return;
    final operations = <Future<void>>[
      _runBackgroundOperation(
        name: 'product preload',
        isActive: isActive,
        operation: preloadProducts,
      ),
      _runBackgroundOperation(
        name: 'badge sync',
        isActive: isActive,
        operation: syncBadge,
      ),
      _runBackgroundOperation(
        name: 'push initialization',
        isActive: isActive,
        operation: initializePush,
      ),
    ];
    await Future.wait(operations);
  }

  static Future<void> _runBackgroundOperation({
    required String name,
    required bool Function() isActive,
    required FutureOr<void> Function() operation,
  }) async {
    if (!isActive()) return;
    try {
      await operation();
      if (isActive()) logger.i('백그라운드: $name 완료');
    } catch (e, s) {
      logger.e('백그라운드 $name 오류', error: e, stackTrace: s);
    }
  }

  /// 밴 상태 체크 (VM 감지 + 디바이스 밴 확인)
  static Future<bool> _checkBanStatus(WidgetRef ref) async {
    try {
      final isVirtualDevice = await VirtualMachineDetector.detect(ref);
      final isDeviceBanned = await DeviceManager.isDeviceBanned();
      final isBanned = isVirtualDevice || isDeviceBanned;

      logger.i('디바이스 상태 - 가상머신: $isVirtualDevice, 차단: $isBanned');

      if (isBanned) {
        // Sentry 로깅은 결과에 영향 없으므로 fire-and-forget
        _logBanToSentry(isVirtualDevice);
      }

      return isBanned;
    } catch (e, s) {
      logger.e('밴 체크 중 오류 발생:', error: e, stackTrace: s);
      return false;
    }
  }

  /// 밴 감지 시 Sentry에 로깅 (비동기, fire-and-forget)
  static void _logBanToSentry(bool isVirtualDevice) {
    Future.microtask(() async {
      try {
        await Sentry.captureMessage(
          'Device banned detected',
          withScope: (scope) async {
            // 기기 id 원문은 보내지 않는다 (PICNIC-APP-5GZ).
            AppInitializerHelper.banReportTags(
              isVirtualDevice: isVirtualDevice,
            ).forEach(scope.setTag);
            try {
              final info = await DeviceInfoPlugin().androidInfo;
              scope.setContexts('device', {
                'manufacturer': info.manufacturer,
                'model': info.model,
                'hardware': info.hardware,
                'sdk': info.version.sdkInt,
                'release': info.version.release,
                'is_physical_device': info.isPhysicalDevice,
              });
            } catch (_) {}
          },
        );
      } catch (e, s) {
        logger.e('Sentry ban log failed', error: e, stackTrace: s);
      }
    });
  }

  static Future<void> _loadProducts(WidgetRef ref) async {
    try {
      await Future.wait([
        ref.read(serverProductsProvider.future),
        ref.read(storeProductsProvider.future),
      ]);
    } catch (e, s) {
      logger.e('Failed to load products', error: e, stackTrace: s);
    }
  }

  static Future<void> retryConnection(
    WidgetRef ref, {
    StartupConnectionChecks<UpdateInfo>? connectionChecks,
    StartupCheckOperations? operations,
    bool Function()? isActive,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    await _runStartupChecks(
      ref,
      connectionChecks: connectionChecks,
      operations: operations,
      isActive: isActive,
      forceRefresh: true,
      timeout: timeout,
    );
  }

  static Future<StartupConnectionResult<UpdateInfo>> _runStartupChecks(
    WidgetRef ref, {
    StartupConnectionChecks<UpdateInfo>? connectionChecks,
    StartupCheckOperations? operations,
    bool Function()? isActive,
    required bool forceRefresh,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final selectedOperations =
        operations ?? _defaultStartupCheckOperations(ref);
    final result =
        await (connectionChecks ?? StartupConnectionChecks<UpdateInfo>()).run(
          timeout: timeout,
          checkNetwork: selectedOperations.checkNetwork,
          checkUpdate: () =>
              selectedOperations.checkUpdate(forceRefresh: forceRefresh),
          checkBan: selectedOperations.checkBan,
          publish: (result) {
            if (isActive?.call() == false) return;
            ref
                .read(appInitializationProvider.notifier)
                .updateState(
                  hasNetwork: result.hasNetwork,
                  updateInfo: result.updateInfo,
                  isBanned: result.isBanned,
                );
          },
        );
    logger.i(
      'Network recovery check: online=${result.hasNetwork}, '
      'banned=${result.isBanned}, update=${result.updateInfo?.status}',
    );
    return result;
  }

  static StartupCheckOperations _defaultStartupCheckOperations(WidgetRef ref) {
    final networkService = NetworkConnectivityService();
    return StartupCheckOperations(
      checkNetwork: networkService.checkOnlineStatus,
      checkUpdate: ({required forceRefresh}) =>
          checkForUpdates(ref, forceRefresh: forceRefresh),
      checkBan: () =>
          !kDebugMode ? _checkBanStatus(ref) : Future<bool>.value(false),
    );
  }

  static Future<void> initializeSystemUI() => SystemUIInitializer.initialize();

  /// GA4 login / sign_up 발송기. 로그인 서명을 영속 저장해 앱 재시작 시
  /// 세션 복원으로 인한 중복 발송을 막는다.
  static final AuthAnalyticsReporter _authAnalyticsReporter =
      AuthAnalyticsReporter();

  /// signedIn/signedOut 전체를 한 순서로 묶는다. Stream.listen의 async 콜백은
  /// 이전 콜백 완료를 기다리지 않으므로, reporter만 직렬화해서는 그 앞의
  /// set/clearUserProperties가 다른 사용자의 이벤트와 섞인다.
  static Future<void> _authAnalyticsEventTail = Future<void>.value();
  static const Duration _authAnalyticsStepTimeout = Duration(seconds: 5);

  static Future<void> _serializeAuthAnalyticsEvent(
    Future<void> Function() action,
  ) {
    final next = _authAnalyticsEventTail.then((_) => action());
    _authAnalyticsEventTail = next.catchError((Object _) {});
    return next;
  }

  /// 현재 살아 있는 auth 리스너. `initializeApp` 은 static 메서드라
  /// (splash 재시도 / web 진입 / 초기화 재실행) 여러 번 돌 수 있고, 그때마다
  /// 리스너를 새로 붙이면 하나의 `signedIn` 이 N번 처리되어 `login` /`sign_up`
  /// 이 N번 발송된다. 항상 **정확히 하나**만 유지한다.
  static StreamSubscription<AuthState>? _authListenerSubscription;

  /// 이전 구독을 끊고 하나만 남긴다. (재설치는 새 [WidgetRef] 로 갈아끼우는
  /// 의미도 있어, 무시하지 않고 교체한다 — 이전 ref 는 이미 폐기됐을 수 있다.)
  @visibleForTesting
  static void resetSupabaseAuthListenerForTest() {
    unawaited(_authListenerSubscription?.cancel());
    _authListenerSubscription = null;
    _authAnalyticsEventTail = Future<void>.value();
  }

  static void setupSupabaseAuthListener(WidgetRef ref) {
    unawaited(_authListenerSubscription?.cancel());
    _authListenerSubscription = supabase.auth.onAuthStateChange.listen((
      data,
    ) async {
      // Sentry scope 의 계정 id 를 이벤트 순서대로 **첫 await 전에** 맞춘다.
      // 로그아웃이면 지우고, 계정 전환이면 새 계정으로 바꾼다 (PICNIC-2743).
      unawaited(PurchaseDiagnostics.bindUserFromAuthState(data));
      try {
        if (data.event == AuthChangeEvent.signedIn) {
          await handleSignedIn(
            data,
            ensureProfileLoaded: () async {
              final userInfoState = ref.read(userInfoProvider);
              final shouldFetchProfile = userInfoState.maybeWhen(
                loading: () => false,
                data: (profile) => profile == null,
                orElse: () => true,
              );

              if (shouldFetchProfile) {
                await ref.read(userInfoProvider.notifier).getUserProfiles();
              } else {
                logger.i('프로필 데이터가 이미 로드되어 중복 호출을 생략합니다.');
              }
            },
            readUserRole: () {
              final p = ref.read(userInfoProvider).value;
              if (p == null) return null;
              return p.isAdmin == true ? 'admin' : 'user';
            },
            readLocale: () {
              final appSetting = ref.read(appSettingProvider);
              return appSetting.language.isNotEmpty
                  ? appSetting.language
                  : null;
            },
            readActiveUserId: () => supabase.auth.currentUser?.id,
          );
        } else if (data.event == AuthChangeEvent.signedOut) {
          logger.i('User signed out');
          await handleSignedOut();
        }
      } catch (e, s) {
        logger.e('인증 상태 변경 처리 중 오류:', error: e, stackTrace: s);
      }
    }, onError: (Object e, StackTrace s) {
      // 토큰 갱신 실패 등은 스트림 오류로 온다. 처리하지 않으면 미처리 비동기
      // 예외로 새고, 구독도 계속 살아 있어야 다음 로그아웃이 Sentry 계정을
      // 지운다. 원문에는 토큰이 섞일 수 있어 타입만 남긴다.
      logger.w('인증 상태 스트림 오류: ${e.runtimeType}');
    });

    // 필요한 경우 나중에 구독 취소 로직 추가
    // (dispose 메서드가 있는 위젯 내에서 호출될 경우)
  }

  /// `signedIn` 이벤트 한 건의 analytics 처리.
  ///
  /// ## 이벤트의 주인은 첫 `await` 이전에 확정한다
  ///
  /// 리스너 콜백은 async 이고 Dart 의 스트림은 async 리스너의 완료를 기다리지
  /// 않는다. 그래서 A 의 콜백이 프로필 fetch 에서 대기하는 동안 B 의
  /// `signedIn` 이 들어올 수 있다. 예전 코드는 그 대기 뒤에 **전역**
  /// `supabase.auth.currentUser` 를 읽었으므로, 그 시점에는 이미 B 였다 —
  /// A 의 로그인이 B 의 것으로 보고되고, 뒤이은 B 의 콜백은 같은 서명으로
  /// 중복 판정돼 걸러진다. 결과적으로 **A 의 login 이 통째로 사라진다.**
  ///
  /// 여기서는 `data.session!.user` 를 첫 `await` 전에 잡아 끝까지 들고 간다.
  /// 이벤트마다 주인이 하나로 고정되므로 전환이 몇 번 일어나든 A 는 A 로,
  /// B 는 B 로 보고된다.
  ///
  /// 부수효과를 콜백으로 받는 이유는 이 순서 자체를 테스트가 실제 이벤트
  /// 객체로 구동할 수 있게 하기 위함이다.
  @visibleForTesting
  static Future<void> handleSignedIn(
    AuthState data, {
    required Future<void> Function() ensureProfileLoaded,
    required String? Function() readUserRole,
    required String? Function() readLocale,
    required String? Function() readActiveUserId,
    AuthAnalyticsReporter? reporter,
    Future<void> Function({
      required String userId,
      String? userRole,
      String? locale,
      bool? isTester,
      String? language,
      bool isLogin,
    })?
    setUserProperties,
  }) {
    return _serializeAuthAnalyticsEvent(
      () => _handleSignedInNow(
        data,
        ensureProfileLoaded: ensureProfileLoaded,
        readUserRole: readUserRole,
        readLocale: readLocale,
        readActiveUserId: readActiveUserId,
        reporter: reporter,
        setUserProperties: setUserProperties,
      ),
    );
  }

  static Future<void> _handleSignedInNow(
    AuthState data, {
    required Future<void> Function() ensureProfileLoaded,
    required String? Function() readUserRole,
    required String? Function() readLocale,
    required String? Function() readActiveUserId,
    AuthAnalyticsReporter? reporter,
    Future<void> Function({
      required String userId,
      String? userRole,
      String? locale,
      bool? isTester,
      String? language,
      bool isLogin,
    })?
    setUserProperties,
  }) async {
    final user = data.session?.user;
    if (user == null) {
      logger.w('signedIn 이벤트에 세션이 없다 — analytics 처리를 건너뛴다.');
      return;
    }

    try {
      await ensureProfileLoaded();
    } catch (e, s) {
      // ref 가 더 이상 유효하지 않을 수 있다. 프로필이 없어도 login 은 보낸다.
      logger.e('getUserProfiles 호출 중 오류', error: e, stackTrace: s);
    }

    String? userRole;
    try {
      userRole = readUserRole();
    } catch (_) {}

    String? locale;
    try {
      locale = readLocale();
    } catch (_) {}

    try {
      // 전역 사용자 속성은 "지금 로그인해 있는 사용자"의 것이어야 한다. A 의
      // 콜백이 대기하는 사이 B 로 전환됐다면 A 를 다시 쓰면 안 된다 — 이후
      // 모든 이벤트가 A 로 귀속된다. 반면 아래 login/sign_up 은 **이 이벤트의**
      // 사실이므로 전환 여부와 무관하게 A 의 것으로 보고한다.
      String? activeUserId;
      try {
        activeUserId = readActiveUserId();
      } catch (_) {}

      if (activeUserId == user.id) {
        await (setUserProperties ?? AppAnalytics.setUserAndSessionProperties)(
          userId: user.id,
          userRole: userRole,
          locale: locale,
          isTester: kDebugMode,
          language: locale,
          isLogin: true,
        ).timeout(_authAnalyticsStepTimeout);
      } else {
        logger.w(
          '사용자 전환 감지 — 지난 사용자(${user.id})의 전역 속성 갱신을 건너뛴다. '
          '현재 사용자: $activeUserId',
        );
      }

      // GA4 login / sign_up (택소노미 §2-1, §2-2).
      //
      // 여기(auth 리스너)에서 보내는 이유: 로그인 "통신 시점"이자
      // 소셜 로그인 3종(apple/google/kakao)이 모두 수렴하는 유일한
      // 지점이다. 대신 세션 복원으로 signedIn 이 재발화하는 문제가
      // 있어, AuthAnalyticsReporter 가 (userId + last_sign_in_at)
      // 서명을 영속 저장해 중복을 차단한다.
      await (reporter ?? _authAnalyticsReporter).onSignedIn(
        userId: user.id,
        provider: user.appMetadata['provider'] as String?,
        createdAt: user.createdAt,
        lastSignInAt: user.lastSignInAt,
        selectedLanguage: locale,
      );
    } catch (e, s) {
      logger.e('signedIn analytics 처리 중 오류', error: e, stackTrace: s);
    }
  }

  @visibleForTesting
  static Future<void> handleSignedOut({
    AuthAnalyticsReporter? reporter,
    Future<void> Function()? clearUserProperties,
  }) {
    return _serializeAuthAnalyticsEvent(() async {
      try {
        await (clearUserProperties ??
                AppAnalytics.clearUserAndSessionProperties)()
            .timeout(_authAnalyticsStepTimeout);
      } on TimeoutException catch (e, s) {
        logger.e(
          'signedOut user property clear timeout',
          error: e,
          stackTrace: s,
        );
      } catch (e, s) {
        logger.e('signedOut user property clear 실패', error: e, stackTrace: s);
      }
      await (reporter ?? _authAnalyticsReporter).onSignedOut();
    });
  }

  /// Attaches a Branch destination handler and returns its ownership token.
  ///
  /// Callers must explicitly publish their own navigation readiness with
  /// [setBranchListenerReady] and detach using [removeBranchListener]. This
  /// preserves buffering while a Portal/Navigator is not usable and prevents
  /// a stale remount from detaching the replacement owner.
  static int setupBranchListener(WidgetRef ref) => BranchLinkService.instance
      .attachHandler((url) => handleDeepLink(ref, url));

  static void setBranchListenerReady(int owner, bool ready) =>
      BranchLinkService.instance.setHandlerReady(owner, ready);

  static void removeBranchListener(int owner) =>
      BranchLinkService.instance.detachHandler(owner);

  /// Deep link URL 라우팅 처리.
  /// 실제 로직은 [DeepLinkHandler]에 위임됩니다.
  static Future<void> handleDeepLink(WidgetRef ref, String longUrl) =>
      DeepLinkHandler.handleDeepLink(ref, longUrl);

  /// Shorebird 패치 체크를 포함한 통합 초기화
  /// ⚠️ DEPRECATED: 이제 SplashImage에서 패치 체크를 담당합니다.
  /// 중복 체크를 방지하기 위해 이 메서드는 더 이상 사용되지 않습니다.
  @Deprecated('Use SplashImage with enablePatchCheck=true instead')
  static Future<bool> initializeWithPatchCheck({
    Function(String)? onStatusUpdate,
  }) async {
    try {
      logger.i('⚠️ DEPRECATED: initializeWithPatchCheck - SplashImage를 사용하세요');
      onStatusUpdate?.call('Initializing app...');

      // 패치 체크는 더 이상 여기서 하지 않고 SplashImage에서 담당
      logger.i('패치 체크는 SplashImage에서 수행됩니다');
      onStatusUpdate?.call('App initialized');

      return true;
    } catch (e, stackTrace) {
      logger.e('앱 초기화 중 오류 발생: $e', stackTrace: stackTrace);
      onStatusUpdate?.call('Initialization failed');
      return true; // 패치 체크 실패해도 앱은 계속 실행
    }
  }

  /// 백그라운드 패치 체크 (재시작 없이)
  /// ⚠️ DEPRECATED: 이제 SplashImage에서 패치 체크를 담당합니다.
  @Deprecated('Use SplashImage for patch checking')
  static Future<Map<String, dynamic>> checkPatchInBackground({
    Function(String)? onStatusUpdate,
  }) async {
    logger.w('⚠️ DEPRECATED: checkPatchInBackground는 더 이상 사용되지 않습니다');
    onStatusUpdate?.call('Patch check moved to SplashImage');

    return {
      'updateAvailable': false,
      'updateDownloaded': false,
      'needsRestart': false,
      'message': 'Use SplashImage for patch checking',
    };
  }
}
