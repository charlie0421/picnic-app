import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/core/utils/patch_policy.dart';
import 'package:picnic_lib/l10n/app_localizations.dart';
import 'package:picnic_lib/presentation/widgets/patch_restart_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart' as shorebird;

const _release = '9.9.9+999901';
const _criticalPolicy =
    '{"mode":"silent","critical":{"$_release":{"android":4}}}';
const _patchThreeCritical =
    '{"mode":"silent","critical":{"$_release":{"android":3}}}';
const _pollInterval = Duration(seconds: 3);
final _dialog = find.byType(PatchRestartDialog);

class _FakeUpdater implements shorebird.ShorebirdUpdater {
  _FakeUpdater({
    this.current = 2,
    this.next,
    this.nextAfterCheck,
    this.nextAfterDownload,
    this.updateError,
    this.downloadGate,
    this.status = shorebird.UpdateStatus.upToDate,
  });

  final int? current;
  int? next;
  final int? nextAfterCheck;
  final int? nextAfterDownload;
  final Object? updateError;
  final Future<void>? downloadGate;
  final shorebird.UpdateStatus status;
  int nextReads = 0;
  int statusChecks = 0;
  int downloads = 0;

  @override
  bool get isAvailable => true;

  @override
  Future<shorebird.Patch?> readCurrentPatch() async {
    final number = current;
    return number == null ? null : shorebird.Patch(number: number);
  }

  @override
  Future<shorebird.Patch?> readNextPatch() async {
    nextReads++;
    final number = next;
    return number == null ? null : shorebird.Patch(number: number);
  }

  @override
  Future<shorebird.UpdateStatus> checkForUpdate({
    shorebird.UpdateTrack? track,
  }) async {
    statusChecks++;
    next = nextAfterCheck ?? next;
    return status;
  }

  @override
  Future<void> update({shorebird.UpdateTrack? track}) async {
    downloads++;
    final error = updateError;
    if (error != null) throw error;
    final gate = downloadGate;
    if (gate != null) await gate;
    next = nextAfterDownload;
  }
}

Future<void> _mountListener(
  WidgetTester tester,
  _FakeUpdater updater,
  String? policy, {
  Future<String?> Function()? fetchPolicy,
  Future<({String? release, String? platform})> Function()?
  lookupReleasePlatform,
  bool settle = true,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: PatchRestartDialogListener(
          updater: updater,
          fetchPolicy: fetchPolicy ?? () async => policy,
          lookupReleasePlatform:
              lookupReleasePlatform ??
              () async => (release: _release, platform: 'android'),
          child: const Scaffold(),
        ),
      ),
    ),
  );
  await tester.pump();
  if (settle) await _settleDialog(tester);
}

Future<void> _settleDialog(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle();
}

Future<void> _unmountListener(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
}

void _resume(WidgetTester tester) {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
}

Future<void> _expectForceDialog(WidgetTester tester) async {
  expect(tester.widget<PatchRestartDialog>(_dialog).soft, isFalse);
  await tester.tapAt(const Offset(5, 5));
  await tester.pumpAndSettle();
  expect(_dialog, findsOneWidget);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PatchPolicy.resetForTest();
  });

  testWidgets('silent checks the server and polls past an ignored patch', (
    tester,
  ) async {
    final updater = _FakeUpdater(next: 3);
    await _mountListener(tester, updater, null);

    expect(_dialog, findsNothing);
    expect(updater.nextReads, 1);
    expect(updater.statusChecks, 1);
    await tester.pump(_pollInterval);
    expect(updater.nextReads, 2);
    expect(_dialog, findsNothing);

    updater.next = 4;
    await tester.pump(_pollInterval);
    expect(updater.nextReads, 3);
    await tester.pump(_pollInterval);
    expect(updater.nextReads, 3);
    expect(_dialog, findsNothing);
    await _unmountListener(tester);
  });

  testWidgets('downloads a newer critical patch past an ignored patch', (
    tester,
  ) async {
    final updater = _FakeUpdater(
      next: 3,
      status: shorebird.UpdateStatus.outdated,
      nextAfterDownload: 4,
    );
    await _mountListener(tester, updater, _criticalPolicy);

    expect(updater.statusChecks, 1);
    expect(updater.downloads, 1);
    await _expectForceDialog(tester);
    await _unmountListener(tester);
  });

  testWidgets('silent skips a patch found on a poll and stops polling', (
    tester,
  ) async {
    final updater = _FakeUpdater();
    await _mountListener(tester, updater, 'silent');

    expect(updater.nextReads, 1);
    expect(updater.statusChecks, 1);
    updater.next = 3;
    await tester.pump(_pollInterval);
    await _settleDialog(tester);
    expect(_dialog, findsNothing);
    expect(updater.nextReads, 2);

    await tester.pump(_pollInterval);
    expect(updater.nextReads, 2);
    await _unmountListener(tester);
  });

  testWidgets('soft snoozes when shown and closes on a barrier tap', (
    tester,
  ) async {
    await _mountListener(tester, _FakeUpdater(next: 3), 'soft');

    expect(tester.widget<PatchRestartDialog>(_dialog).soft, isTrue);
    expect(PatchPolicy.softSnoozed, isTrue);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(_dialog, findsNothing);
    await _unmountListener(tester);

    await _mountListener(tester, _FakeUpdater(next: 3), 'soft');
    expect(_dialog, findsNothing);
    await _unmountListener(tester);
  });

  testWidgets('snoozed soft mode skips a pending patch', (tester) async {
    PatchPolicy.snoozeSoftPrompt();
    await _mountListener(tester, _FakeUpdater(next: 3), 'soft');

    expect(_dialog, findsNothing);
    await _unmountListener(tester);
  });

  testWidgets('force mode shows a dialog that a barrier tap cannot close', (
    tester,
  ) async {
    await _mountListener(tester, _FakeUpdater(next: 3), 'force');

    expect(tester.widget<PatchRestartDialog>(_dialog).soft, isFalse);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(_dialog, findsOneWidget);
    await _unmountListener(tester);
  });

  testWidgets('a pending critical patch forces a dialog in silent mode', (
    tester,
  ) async {
    await _mountListener(tester, _FakeUpdater(next: 4), _criticalPolicy);

    expect(tester.widget<PatchRestartDialog>(_dialog).soft, isFalse);
    await _unmountListener(tester);
  });

  testWidgets('silent skips a newer patch when the critical patch is running', (
    tester,
  ) async {
    await _mountListener(
      tester,
      _FakeUpdater(current: 4, next: 5),
      _criticalPolicy,
    );

    expect(_dialog, findsNothing);
    await _unmountListener(tester);
  });

  testWidgets('restartRequired skips a non-critical patch in silent mode', (
    tester,
  ) async {
    final updater = _FakeUpdater(
      status: shorebird.UpdateStatus.restartRequired,
      nextAfterCheck: 3,
    );
    await _mountListener(tester, updater, _criticalPolicy);

    expect(updater.statusChecks, 1);
    expect(updater.nextReads, 2);
    expect(_dialog, findsNothing);
    await _unmountListener(tester);
  });

  testWidgets('restartRequired forces a dialog for a critical patch', (
    tester,
  ) async {
    final updater = _FakeUpdater(
      status: shorebird.UpdateStatus.restartRequired,
      nextAfterCheck: 4,
    );
    await _mountListener(tester, updater, _criticalPolicy);

    expect(updater.statusChecks, 1);
    expect(updater.nextReads, 2);
    expect(tester.widget<PatchRestartDialog>(_dialog).soft, isFalse);
    await _unmountListener(tester);
  });

  for (final (next, forces) in [(3, false), (5, true)]) {
    testWidgets('outdated downloads and evaluates patch $next', (tester) async {
      final updater = _FakeUpdater(
        status: shorebird.UpdateStatus.outdated,
        nextAfterDownload: next,
      );
      await _mountListener(tester, updater, _criticalPolicy);

      expect(updater.downloads, 1);
      expect(updater.nextReads, 2);
      expect(_dialog, forces ? findsOneWidget : findsNothing);
      if (forces) {
        expect(tester.widget<PatchRestartDialog>(_dialog).soft, isFalse);
      }
      await tester.pump(_pollInterval);
      expect(updater.nextReads, 2);
      await _unmountListener(tester);
    });
  }

  testWidgets('the same check uses the fetched rule over the cached policy', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'patch_update_policy': 'silent'});
    await _mountListener(tester, _FakeUpdater(next: 4), _criticalPolicy);

    expect(tester.widget<PatchRestartDialog>(_dialog).soft, isFalse);
    await _unmountListener(tester);
  });

  testWidgets('uses the default mode when release and platform lookup fails', (
    tester,
  ) async {
    await _mountListener(
      tester,
      _FakeUpdater(next: 4),
      _criticalPolicy,
      lookupReleasePlatform: () async => throw StateError('lookup failed'),
    );

    expect(_dialog, findsNothing);
    await _unmountListener(tester);
  });

  testWidgets('rechecks on resume and forces a newly critical pending patch', (
    tester,
  ) async {
    var policy = 'silent';
    var fetches = 0;
    await _mountListener(
      tester,
      _FakeUpdater(next: 3),
      null,
      fetchPolicy: () async {
        fetches++;
        return policy;
      },
    );
    expect(_dialog, findsNothing);
    expect(fetches, 1);

    policy = _patchThreeCritical;
    _resume(tester);
    await tester.pump();
    await _settleDialog(tester);

    expect(fetches, 2);
    await _expectForceDialog(tester);
    await _unmountListener(tester);
  });

  testWidgets('resume skips the check while the soft dialog is visible', (
    tester,
  ) async {
    var fetches = 0;
    await _mountListener(
      tester,
      _FakeUpdater(next: 3),
      null,
      fetchPolicy: () async {
        fetches++;
        return 'soft';
      },
    );
    expect(_dialog, findsOneWidget);

    _resume(tester);
    await tester.pumpAndSettle();

    expect(fetches, 1);
    expect(_dialog, findsOneWidget);
    await _unmountListener(tester);
  });

  testWidgets('resume skips the check while a fetch is in flight', (
    tester,
  ) async {
    final policy = Completer<String?>();
    var fetches = 0;
    final updater = _FakeUpdater(next: 3);
    await _mountListener(
      tester,
      updater,
      null,
      fetchPolicy: () {
        fetches++;
        return policy.future;
      },
      settle: false,
    );
    expect(fetches, 1);
    expect(updater.nextReads, 0);

    _resume(tester);
    await tester.pump();
    expect(fetches, 1);

    policy.complete('silent');
    await tester.pump();
    expect(updater.statusChecks, 1);
    expect(_dialog, findsNothing);
    await _unmountListener(tester);
  });

  testWidgets('closing soft rechecks and forces a newly critical patch', (
    tester,
  ) async {
    var policy = 'soft';
    var fetches = 0;
    await _mountListener(
      tester,
      _FakeUpdater(next: 3),
      null,
      fetchPolicy: () async {
        fetches++;
        return policy;
      },
    );
    expect(tester.widget<PatchRestartDialog>(_dialog).soft, isTrue);
    expect(fetches, 1);
    expect(PatchPolicy.softSnoozed, isTrue);

    policy = _patchThreeCritical;
    final l10n = AppLocalizations.of(tester.element(_dialog));
    await tester.tap(find.text(l10n.patch_button_later));
    await tester.pump();
    await _settleDialog(tester);

    expect(fetches, 2);
    await _expectForceDialog(tester);
    await _unmountListener(tester);
  });

  testWidgets('closing soft queues a recheck while a download is in flight', (
    tester,
  ) async {
    final download = Completer<void>();
    final updater = _FakeUpdater(
      status: shorebird.UpdateStatus.outdated,
      nextAfterDownload: 3,
      downloadGate: download.future,
    );
    var policy = 'soft';
    var fetches = 0;
    await _mountListener(
      tester,
      updater,
      null,
      fetchPolicy: () async {
        fetches++;
        return policy;
      },
    );
    expect(updater.downloads, 1);
    updater.next = 3;
    await tester.pump(_pollInterval);
    await _settleDialog(tester);
    expect(tester.widget<PatchRestartDialog>(_dialog).soft, isTrue);

    policy = _patchThreeCritical;
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(_dialog, findsNothing);
    expect(fetches, 1);

    download.complete();
    await tester.pump();
    await _settleDialog(tester);

    expect(fetches, 2);
    await _expectForceDialog(tester);
    await _unmountListener(tester);
  });

  testWidgets('a failed policy fetch uses the cached critical rule', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'patch_update_policy': _criticalPolicy,
    });
    await _mountListener(
      tester,
      _FakeUpdater(next: 4),
      null,
      fetchPolicy: () async => throw StateError('fetch failed'),
    );

    await _expectForceDialog(tester);
    await _unmountListener(tester);
  });

  testWidgets('a timed-out policy fetch uses the cached critical rule', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'patch_update_policy': _criticalPolicy,
    });
    final fetch = Completer<String?>();
    await _mountListener(
      tester,
      _FakeUpdater(next: 4),
      null,
      fetchPolicy: () => fetch.future,
      settle: false,
    );
    expect(_dialog, findsNothing);

    await tester.pump(const Duration(seconds: 10));
    await _settleDialog(tester);

    await _expectForceDialog(tester);
    fetch.complete('silent');
    await _unmountListener(tester);
  });

  testWidgets('force mode shows a non-dismissible dialog after polling', (
    tester,
  ) async {
    final updater = _FakeUpdater();
    await _mountListener(tester, updater, 'force');
    expect(_dialog, findsNothing);

    updater.next = 3;
    await tester.pump(_pollInterval);
    await _settleDialog(tester);

    await _expectForceDialog(tester);
    await _unmountListener(tester);
  });

  testWidgets('force mode shows a non-dismissible dialog after download', (
    tester,
  ) async {
    final updater = _FakeUpdater(
      status: shorebird.UpdateStatus.outdated,
      nextAfterDownload: 3,
    );
    await _mountListener(tester, updater, 'force');

    expect(updater.downloads, 1);
    await _expectForceDialog(tester);
    await _unmountListener(tester);
  });

  testWidgets('force mode shows a non-dismissible restartRequired dialog', (
    tester,
  ) async {
    final updater = _FakeUpdater(
      status: shorebird.UpdateStatus.restartRequired,
      nextAfterCheck: 3,
    );
    await _mountListener(tester, updater, 'force');

    expect(updater.statusChecks, 1);
    await _expectForceDialog(tester);
    await _unmountListener(tester);
  });

  testWidgets('a critical patch found by polling forces and stops polling', (
    tester,
  ) async {
    final updater = _FakeUpdater(next: 3);
    await _mountListener(tester, updater, _criticalPolicy);
    await tester.pump(_pollInterval);
    expect(updater.nextReads, 2);
    expect(_dialog, findsNothing);

    updater.next = 4;
    await tester.pump(_pollInterval);
    await _settleDialog(tester);

    await _expectForceDialog(tester);
    await tester.pump(_pollInterval);
    expect(updater.nextReads, 3);
    await _unmountListener(tester);
  });

  testWidgets('a failed update keeps polling for the critical patch', (
    tester,
  ) async {
    final updater = _FakeUpdater(
      next: 3,
      status: shorebird.UpdateStatus.outdated,
      updateError: StateError('download failed'),
    );
    await _mountListener(tester, updater, _criticalPolicy);
    expect(updater.downloads, 1);
    await tester.pump(_pollInterval);
    expect(updater.nextReads, 2);
    expect(_dialog, findsNothing);

    updater.next = 4;
    await tester.pump(_pollInterval);
    await _settleDialog(tester);

    await _expectForceDialog(tester);
    await _unmountListener(tester);
  });

  testWidgets('unmounting during the dialog delay prevents display', (
    tester,
  ) async {
    final updater = _FakeUpdater(next: 3);
    await _mountListener(tester, updater, 'force', settle: false);
    expect(updater.nextReads, 1);
    expect(_dialog, findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await _settleDialog(tester);

    expect(_dialog, findsNothing);
    expect(tester.takeException(), isNull);
  });
}
