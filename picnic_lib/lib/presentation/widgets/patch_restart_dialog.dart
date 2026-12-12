import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:picnic_lib/core/utils/logger.dart';
import 'package:picnic_lib/core/utils/patch_policy.dart';
import 'package:picnic_lib/core/utils/shorebird_utils.dart';
import 'package:picnic_lib/l10n/app_localizations.dart';
import 'package:picnic_lib/presentation/providers/config_service.dart';
import 'package:picnic_lib/presentation/providers/patch_info_provider.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart' as shorebird;
import 'package:universal_platform/universal_platform.dart';

typedef _PatchTarget = ({String? release, String? platform});

/// 패치를 자동으로 확인하고 정책에 따라 재시작을 안내합니다.
///
/// 앱의 상위 위젯 (MaterialApp 바로 아래)에 배치.
class PatchRestartDialogListener extends ConsumerStatefulWidget {
  final Widget child;
  final shorebird.ShorebirdUpdater? updater;
  final Future<String?> Function()? fetchPolicy;
  final Future<({String? release, String? platform})> Function()?
  lookupReleasePlatform;

  const PatchRestartDialogListener({
    super.key,
    required this.child,
    this.updater,
    this.fetchPolicy,
    this.lookupReleasePlatform,
  });

  @override
  ConsumerState<PatchRestartDialogListener> createState() =>
      _PatchRestartDialogListenerState();
}

class _PatchRestartDialogListenerState
    extends ConsumerState<PatchRestartDialogListener>
    with WidgetsBindingObserver {
  bool _isDialogShowing = false;
  bool _isChecking = false;
  bool _recheckAfterSoftDialog = false;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndDownloadPatch();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pollTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_isDialogShowing) {
      logger.i('🔄 앱 포그라운드 복귀 - 패치 체크');
      _checkAndDownloadPatch();
    }
  }

  /// 앱 시작 시 패치 체크 → 다이얼로그 표시
  ///
  /// auto_update: true 환경에서는 Shorebird 엔진이 cold start 시
  /// 백그라운드에서 패치를 다운로드합니다.
  /// Flutter 코드가 실행되는 시점에는 아직 다운로드가 완료되지 않았을 수 있으므로,
  /// 즉시 체크 + 폴링(3초 간격, 최대 30초)으로 다운로드 완료를 감지합니다.
  Future<void> _checkAndDownloadPatch() async {
    if (_isChecking || _isDialogShowing || !mounted) return;
    _isChecking = true;
    _pollTimer?.cancel();

    try {
      if (!await ShorebirdUtils.isPatchingAvailable()) {
        logger.i('패치 사용 불가');
        return;
      }

      final updater = widget.updater ?? shorebird.ShorebirdUpdater();

      if (!updater.isAvailable) {
        logger.i('Shorebird 사용 불가 (디버그 빌드)');
        return;
      }

      await PatchPolicy.loadCached();
      if (!mounted) return;
      await PatchPolicy.refresh(
        widget.fetchPolicy ??
            () => ref.read(configServiceProvider).fetchPatchUpdatePolicy(),
      );
      if (!mounted) return;
      final target = await _readPatchTarget();
      if (!mounted) return;

      // 현재 패치 정보
      final currentPatch = await updater.readCurrentPatch();
      if (!mounted) return;
      final currentNumber = currentPatch?.number;
      logger.i('현재 패치: ${currentNumber ?? "없음"}');

      // patchInfoProvider 업데이트 (설정 페이지 표시용)
      ref.read(patchInfoProvider.notifier).updatePatchInfo({
        'currentPatch': currentNumber,
      });

      // 즉시 체크: 이미 다운로드된 패치가 있는지
      final pending = await _checkForPendingPatch(
        updater,
        currentNumber,
        target,
      );
      if (!mounted || pending?.showsDialog == true) return;
      final ignoredPatch = pending?.number;

      // 서버에 새 패치가 있는지 확인
      final status = await updater.checkForUpdate().timeout(
        const Duration(seconds: 10),
        onTimeout: () => shorebird.UpdateStatus.upToDate,
      );
      if (!mounted) return;
      logger.i('서버 패치 상태: $status');

      if (status == shorebird.UpdateStatus.outdated) {
        // auto_update가 백그라운드에서 다운로드 중일 수 있음
        // 직접 다운로드도 시도하고, 폴링도 시작
        logger.i('새 패치 존재 - 다운로드 시도 + 폴링 시작');
        _startPolling(
          updater,
          currentNumber,
          target,
          ignoredPatch: ignoredPatch,
        );
        try {
          await updater.update();
        } catch (e) {
          logger.i('수동 다운로드 실패 (auto_update가 처리 중일 수 있음): $e');
          // 폴링이 계속 돌고 있으므로 auto_update 완료를 기다림
          return;
        }
        if (!mounted) return;
        logger.i('수동 패치 다운로드 완료');
        await _checkForPendingPatch(
          updater,
          currentNumber,
          target,
          ignoredPatch: ignoredPatch,
        );
      } else if (status == shorebird.UpdateStatus.restartRequired) {
        await _checkForPendingPatch(
          updater,
          currentNumber,
          target,
          ignoredPatch: ignoredPatch,
        );
      } else {
        // upToDate지만 auto_update가 아직 다운로드 중일 수 있음
        // 폴링으로 확인 (최대 30초)
        logger.i('현재 upToDate - auto_update 완료 대기 폴링 시작');
        _startPolling(
          updater,
          currentNumber,
          target,
          ignoredPatch: ignoredPatch,
        );
      }
    } catch (e, s) {
      logger.e('패치 체크 실패 (앱 계속 실행): $e', stackTrace: s);
    } finally {
      _isChecking = false;
      if (_recheckAfterSoftDialog) {
        _recheckAfterSoftDialog = false;
        unawaited(_checkAndDownloadPatch());
      }
    }
  }

  Future<_PatchTarget> _readPatchTarget() async {
    try {
      final lookup = widget.lookupReleasePlatform;
      if (lookup != null) return await lookup();

      final String platform;
      if (UniversalPlatform.isAndroid) {
        platform = 'android';
      } else if (UniversalPlatform.isIOS) {
        platform = 'ios';
      } else {
        return (release: null, platform: null);
      }

      final info = await PackageInfo.fromPlatform();
      final release = info.version.isEmpty || info.buildNumber.isEmpty
          ? null
          : '${info.version}+${info.buildNumber}';
      return (release: release, platform: platform);
    } catch (_) {
      logger.e('패치 릴리스 정보 조회 실패');
      return (release: null, platform: null);
    }
  }

  /// readNextPatch()로 대기 중인 패치 확인
  Future<({int number, bool showsDialog})?> _checkForPendingPatch(
    shorebird.ShorebirdUpdater updater,
    int? currentNumber,
    _PatchTarget target, {
    Timer? timer,
    int? ignoredPatch,
  }) async {
    final nextNumber = (await updater.readNextPatch())?.number;
    if (!mounted || timer?.isActive == false) return null;
    logger.i('대기 패치: ${nextNumber ?? "없음"}');
    if (nextNumber == null ||
        nextNumber == currentNumber ||
        nextNumber == ignoredPatch) {
      return null;
    }

    logger.i('대기 패치 발견 (현재: $currentNumber, 다음: $nextNumber)');
    _pollTimer?.cancel();
    final action = decidePatchAction(
      PatchPolicy.current,
      release: target.release,
      platform: target.platform,
      currentPatch: currentNumber,
      nextPatch: nextNumber,
      snoozed: PatchPolicy.softSnoozed,
    );
    final showsDialog = action != PatchDialogAction.none;
    if (showsDialog) {
      unawaited(
        _showRestartDialog(context, soft: action == PatchDialogAction.soft),
      );
    }
    return (number: nextNumber, showsDialog: showsDialog);
  }

  /// 3초 간격으로 readNextPatch() 폴링 (최대 30초)
  void _startPolling(
    shorebird.ShorebirdUpdater updater,
    int? currentNumber,
    _PatchTarget target, {
    required int? ignoredPatch,
  }) {
    int attempts = 0;
    const maxAttempts = 10; // 3초 × 10 = 30초

    _pollTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      attempts++;
      if (!mounted || attempts > maxAttempts) {
        timer.cancel();
        logger.i('패치 폴링 종료 (시도: $attempts)');
        return;
      }

      try {
        await _checkForPendingPatch(
          updater,
          currentNumber,
          target,
          timer: timer,
          ignoredPatch: ignoredPatch,
        );
      } catch (e) {
        logger.e('폴링 중 에러: $e');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }

  Future<void> _showRestartDialog(
    BuildContext context, {
    bool soft = false,
  }) async {
    if (_isDialogShowing) return;
    _isDialogShowing = true;

    try {
      // Navigator 준비 대기
      await Future.delayed(const Duration(milliseconds: 300));

      if (!mounted || !context.mounted) return;

      logger.i('패치 재시작 다이얼로그 표시');

      final dialog = showDialog<void>(
        context: context,
        barrierDismissible: soft,
        builder: (context) => PatchRestartDialog(soft: soft),
      );
      if (soft) PatchPolicy.snoozeSoftPrompt();
      await dialog;
    } catch (e) {
      logger.e('다이얼로그 표시 실패: $e');
      return;
    } finally {
      _isDialogShowing = false;
    }
    if (!soft || !mounted) return;
    if (_isChecking) {
      _recheckAfterSoftDialog = true;
    } else {
      unawaited(_checkAndDownloadPatch());
    }
  }
}

/// 재시작 다이얼로그
///
/// iOS와 Android에서 앱을 완전히 종료하고 다시 여는 방법을 안내합니다.
class PatchRestartDialog extends StatelessWidget {
  const PatchRestartDialog({super.key, this.soft = false});

  final bool soft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PopScope<void>(
      canPop: soft,
      onPopInvokedWithResult: (didPop, _) {
        if (soft && didPop) PatchPolicy.snoozeSoftPrompt();
      },
      child: AlertDialog(
        scrollable: soft,
        title: Text(l10n.patch_update_ready_title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              soft
                  ? l10n.patch_update_soft_message
                  : l10n.patch_update_ios_message_detailed,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.patch_ios_how_to_close_title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(l10n.patch_ios_how_to_close_step1),
                  Text(l10n.patch_ios_how_to_close_step2),
                  Text(l10n.patch_ios_how_to_close_step3),
                ],
              ),
            ),
          ],
        ),
        actions: soft
            ? [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.patch_button_later),
                ),
              ]
            : const [],
      ),
    );
  }
}
