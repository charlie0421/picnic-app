import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/core/utils/patch_policy.dart';
import 'package:picnic_lib/l10n/app_localizations.dart';
import 'package:picnic_lib/presentation/widgets/patch_restart_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _showPatchDialog(WidgetTester tester, {bool soft = false}) async {
  final navigatorKey = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        navigatorKey: navigatorKey,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(),
      ),
    ),
  );
  showDialog<void>(
    context: navigatorKey.currentContext!,
    barrierDismissible: soft,
    builder: (_) => PatchRestartDialog(soft: soft),
  );
  await tester.pumpAndSettle();
  expect(find.byType(PatchRestartDialog), findsOneWidget);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PatchPolicy.resetForTest();
  });

  testWidgets('force has no actions and stays open after going back', (
    tester,
  ) async {
    await _showPatchDialog(tester);

    final dialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
    expect(dialog.actions, isEmpty);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(PatchRestartDialog), findsOneWidget);
    expect(PatchPolicy.softSnoozed, isFalse);
  });

  testWidgets('soft closes and snoozes when Later is tapped', (tester) async {
    await _showPatchDialog(tester, soft: true);

    final dialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
    expect(dialog.actions, hasLength(1));
    final context = tester.element(find.byType(PatchRestartDialog));
    final l10n = AppLocalizations.of(context);
    expect(find.text(l10n.patch_update_ready_title), findsOneWidget);
    expect(find.text(l10n.patch_update_soft_message), findsOneWidget);
    expect(PatchPolicy.softSnoozed, isFalse);
    await tester.tap(find.text(l10n.patch_button_later));
    await tester.pumpAndSettle();

    expect(find.byType(PatchRestartDialog), findsNothing);
    expect(PatchPolicy.softSnoozed, isTrue);
  });

  testWidgets('soft closes and snoozes after tapping the barrier', (
    tester,
  ) async {
    await _showPatchDialog(tester, soft: true);

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(find.byType(PatchRestartDialog), findsNothing);
    expect(PatchPolicy.softSnoozed, isTrue);
  });

  testWidgets('soft closes and snoozes after going back', (tester) async {
    await _showPatchDialog(tester, soft: true);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(PatchRestartDialog), findsNothing);
    expect(PatchPolicy.softSnoozed, isTrue);
  });
}
