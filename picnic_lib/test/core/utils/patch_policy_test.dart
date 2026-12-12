import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:picnic_lib/core/utils/patch_policy.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

const _prefsKey = 'patch_update_policy';
const _release = '9.9.9+999901';
const _rawPolicy =
    ' {"mode":"soft","critical":{"$_release":{"android":4,"ios":5}}} ';

class _RejectingPreferencesStore extends InMemorySharedPreferencesStore {
  _RejectingPreferencesStore()
    : super.withData({'flutter.$_prefsKey': _rawPolicy});

  final writeStarted = Completer<void>();
  final writeResult = Completer<bool>();

  @override
  Future<bool> setValue(String valueType, String key, Object value) {
    writeStarted.complete();
    return writeResult.future;
  }
}

class _BlockedPreferencesRead extends InMemorySharedPreferencesStore {
  _BlockedPreferencesRead() : super.empty();

  final result = Completer<Map<String, Object>>();
  int reads = 0;

  @override
  Future<Map<String, Object>> getAll() {
    reads++;
    return result.future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PatchPolicy.resetForTest();
  });

  group('PatchUpdatePolicy.parse', () {
    test('defaults to silent with no critical rules', () {
      for (final input in [null, '', ' \t\n', '{}']) {
        final policy = PatchUpdatePolicy.parse(input);
        expect(policy.mode, PatchUpdateMode.silent);
        expect(policy.critical, isEmpty);
      }
    });

    test('parses plain modes with surrounding whitespace', () {
      for (final mode in PatchUpdateMode.values) {
        final policy = PatchUpdatePolicy.parse(
          '  ${mode.name.toUpperCase()}\n',
        );
        expect(policy.mode, mode);
        expect(policy.critical, isEmpty);
      }
    });

    test('parses JSON mode and release-specific thresholds', () {
      final policy = PatchUpdatePolicy.parse(_rawPolicy);
      expect(policy.mode, PatchUpdateMode.soft);
      expect(policy.critical, {
        _release: {'android': 4, 'ios': 5},
      });
      expect(() => policy.critical.clear(), throwsUnsupportedError);
      expect(() => policy.critical[_release]!.clear(), throwsUnsupportedError);
    });

    test('a JSON policy without a mode is silent', () {
      final policy = PatchUpdatePolicy.parse(
        '{"critical":{"$_release":{"ios":5}}}',
      );
      expect(policy.mode, PatchUpdateMode.silent);
      expect(policy.critical[_release]!['ios'], 5);
    });

    test('rejects malformed policies', () {
      const inputs = [
        'unknown',
        '{',
        '[]',
        'null',
        '"force"',
        '{"mode":"unknown"}',
        '{"mode":null}',
        '{"mode":4}',
        '{"critical":null}',
        '{"critical":[]}',
        '{"critical":{"9.9.9":{"android":4}}}',
        '{"critical":{"$_release":4}}',
        '{"critical":{"$_release":{"android":0}}}',
        '{"critical":{"$_release":{"android":-1}}}',
        '{"critical":{"$_release":{"android":4.0}}}',
        '{"critical":{"$_release":{"android":4.5}}}',
        '{"critical":{"$_release":{"android":"4"}}}',
        '{"critical":{"$_release":{"android":true}}}',
        '{"critical":{"$_release":{"web":4}}}',
        '{"critcal":{}}',
      ];
      for (final input in inputs) {
        expect(
          () => PatchUpdatePolicy.parse(input),
          throwsFormatException,
          reason: input,
        );
      }
    });
  });

  group('PatchPolicy', () {
    test('defaults to silent and allows a soft prompt', () {
      expect(PatchPolicy.current.mode, PatchUpdateMode.silent);
      expect(PatchPolicy.current.critical, isEmpty);
      expect(PatchPolicy.softSnoozed, isFalse);
    });

    test('loads and parses the cached policy only once', () async {
      SharedPreferences.setMockInitialValues({_prefsKey: _rawPolicy});
      await PatchPolicy.loadCached();
      expect(PatchPolicy.current.mode, PatchUpdateMode.soft);
      expect(PatchPolicy.current.critical[_release]!['android'], 4);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, 'force');
      await PatchPolicy.loadCached();
      expect(PatchPolicy.current.mode, PatchUpdateMode.soft);
    });

    test('keeps the current policy when the cache cannot be parsed', () async {
      SharedPreferences.setMockInitialValues({_prefsKey: 'bad format'});
      final current = PatchUpdatePolicy.parse(_rawPolicy);
      PatchPolicy.current = current;
      await PatchPolicy.loadCached();
      expect(PatchPolicy.current, same(current));
    });

    testWidgets('times out a blocked cache read and ignores its late result', (
      tester,
    ) async {
      final store = _BlockedPreferencesRead();
      SharedPreferencesStorePlatform.instance = store;
      final current = PatchUpdatePolicy.parse(_rawPolicy);
      PatchPolicy.current = current;
      var finished = false;
      final load = PatchPolicy.loadCached();
      unawaited(
        load.then((_) {
          finished = true;
        }),
      );

      await tester.pump(const Duration(milliseconds: 2999));
      expect(finished, isFalse);
      await tester.pump(const Duration(milliseconds: 1));
      expect(finished, isTrue);
      await load;
      expect(PatchPolicy.current, same(current));
      expect(PatchPolicy.loadCached(), same(load));
      expect(store.reads, 1);

      store.result.complete({'flutter.$_prefsKey': 'force'});
      await tester.pump();
      expect(PatchPolicy.current, same(current));
    });

    test('sets a successful refresh and persists the raw value', () async {
      await PatchPolicy.refresh(() async => _rawPolicy);
      await PatchPolicy.pendingCacheWrite;

      final prefs = await SharedPreferences.getInstance();
      expect(PatchPolicy.current.mode, PatchUpdateMode.soft);
      expect(PatchPolicy.current.critical[_release]!['ios'], 5);
      expect(prefs.getString(_prefsKey), _rawPolicy);
    });

    test('applies a successful refresh before a write fails', () async {
      final store = _RejectingPreferencesStore();
      SharedPreferencesStorePlatform.instance = store;
      await PatchPolicy.loadCached();
      final refresh = PatchPolicy.refresh(() async => 'force');

      await store.writeStarted.future;
      expect(PatchPolicy.current.mode, PatchUpdateMode.force);
      store.writeResult.complete(false);
      await refresh;
      await PatchPolicy.pendingCacheWrite;

      expect(PatchPolicy.current.mode, PatchUpdateMode.force);
      expect((await store.getAll())['flutter.$_prefsKey'], _rawPolicy);
    });

    testWidgets('refresh finishes while the preference write is blocked', (
      tester,
    ) async {
      final store = _RejectingPreferencesStore();
      SharedPreferencesStorePlatform.instance = store;
      await PatchPolicy.loadCached();
      var finished = false;
      final refresh = PatchPolicy.refresh(() async => 'force').then((_) {
        finished = true;
      });

      await tester.pump();
      expect(store.writeStarted.isCompleted, isTrue);
      expect(finished, isTrue);
      expect(PatchPolicy.current.mode, PatchUpdateMode.force);
      expect((await store.getAll())['flutter.$_prefsKey'], _rawPolicy);

      store.writeResult.complete(false);
      await refresh;
      await PatchPolicy.pendingCacheWrite;
    });

    for (final (label, raw) in [
      ('a missing row', null),
      ('an empty value', ''),
      ('a whitespace-only value', ' \t'),
    ]) {
      test('persists the default policy for $label', () async {
        SharedPreferences.setMockInitialValues({_prefsKey: _rawPolicy});
        await PatchPolicy.loadCached();
        await PatchPolicy.refresh(() async => raw);
        await PatchPolicy.pendingCacheWrite;

        final prefs = await SharedPreferences.getInstance();
        expect(PatchPolicy.current.mode, PatchUpdateMode.silent);
        expect(PatchPolicy.current.critical, isEmpty);
        expect(prefs.getString(_prefsKey), raw ?? '');
      });
    }

    test('keeps the cached policy when the fetch throws', () async {
      SharedPreferences.setMockInitialValues({_prefsKey: _rawPolicy});
      await PatchPolicy.loadCached();
      final cached = PatchPolicy.current;
      await PatchPolicy.refresh(() async => throw StateError('fetch failed'));
      await PatchPolicy.pendingCacheWrite;

      final prefs = await SharedPreferences.getInstance();
      expect(PatchPolicy.current, same(cached));
      expect(prefs.getString(_prefsKey), _rawPolicy);
    });

    test('keeps cached critical rules when the fetch is malformed', () async {
      SharedPreferences.setMockInitialValues({_prefsKey: _rawPolicy});
      await PatchPolicy.loadCached();
      final cached = PatchPolicy.current;
      await PatchPolicy.refresh(
        () async => '{"mode":"force","critical":{"$_release":{"android":0}}}',
      );
      await PatchPolicy.pendingCacheWrite;

      final prefs = await SharedPreferences.getInstance();
      expect(PatchPolicy.current, same(cached));
      expect(prefs.getString(_prefsKey), _rawPolicy);
    });

    test('ignores a fetch that completes after the timeout', () async {
      SharedPreferences.setMockInitialValues({_prefsKey: _rawPolicy});
      final result = Completer<String?>();
      await PatchPolicy.loadCached();
      final cached = PatchPolicy.current;
      await PatchPolicy.refresh(
        () => result.future,
        timeout: const Duration(milliseconds: 10),
      );
      await PatchPolicy.pendingCacheWrite;
      result.complete('force');
      await result.future;

      final prefs = await SharedPreferences.getInstance();
      expect(PatchPolicy.current, same(cached));
      expect(prefs.getString(_prefsKey), _rawPolicy);
    });

    test('ignores an older refresh that completes last', () async {
      final older = Completer<String?>();
      final first = PatchPolicy.refresh(() => older.future);
      await PatchPolicy.refresh(() async => _rawPolicy);
      older.complete('force');
      await first;
      await PatchPolicy.pendingCacheWrite;

      final prefs = await SharedPreferences.getInstance();
      expect(PatchPolicy.current.mode, PatchUpdateMode.soft);
      expect(PatchPolicy.current.critical[_release]!['android'], 4);
      expect(prefs.getString(_prefsKey), _rawPolicy);
    });

    test('ignores an older refresh even if the newest fails', () async {
      SharedPreferences.setMockInitialValues({_prefsKey: _rawPolicy});
      await PatchPolicy.loadCached();
      final cached = PatchPolicy.current;
      final older = Completer<String?>();
      final first = PatchPolicy.refresh(() => older.future);
      await PatchPolicy.refresh(() async => 'invalid mode');
      older.complete('force');
      await first;
      await PatchPolicy.pendingCacheWrite;

      final prefs = await SharedPreferences.getInstance();
      expect(PatchPolicy.current, same(cached));
      expect(prefs.getString(_prefsKey), _rawPolicy);
    });
  });

  group('decidePatchAction', () {
    const modeCases = [
      (PatchUpdateMode.force, false, PatchDialogAction.force),
      (PatchUpdateMode.force, true, PatchDialogAction.force),
      (PatchUpdateMode.soft, false, PatchDialogAction.soft),
      (PatchUpdateMode.soft, true, PatchDialogAction.none),
      (PatchUpdateMode.silent, false, PatchDialogAction.none),
      (PatchUpdateMode.silent, true, PatchDialogAction.none),
    ];

    for (final (mode, snoozed, action) in modeCases) {
      test('${mode.name} with snoozed=$snoozed returns ${action.name}', () {
        expect(
          decidePatchAction(
            PatchUpdatePolicy.parse(mode.name),
            release: _release,
            platform: 'android',
            currentPatch: 2,
            nextPatch: 4,
            snoozed: snoozed,
          ),
          action,
        );
      });
    }

    const criticalCases = [
      (_release, 'android', null, 4, PatchDialogAction.force),
      (_release, 'android', 3, 4, PatchDialogAction.force),
      (_release, 'android', 2, 6, PatchDialogAction.force),
      (_release, 'android', 4, 5, PatchDialogAction.none),
      (_release, 'android', 2, 3, PatchDialogAction.none),
      (_release, 'ios', 3, 4, PatchDialogAction.none),
      (_release, 'ios', 4, 5, PatchDialogAction.force),
      ('9.9.9+999902', 'android', 3, 5, PatchDialogAction.none),
      (null, 'android', 3, 5, PatchDialogAction.none),
      (_release, null, 3, 5, PatchDialogAction.none),
      (_release, 'web', 3, 5, PatchDialogAction.none),
    ];

    for (final (release, platform, current, next, action) in criticalCases) {
      test(
        'release=$release platform=$platform current=$current next=$next',
        () {
          expect(
            decidePatchAction(
              PatchUpdatePolicy.parse(_rawPolicy),
              release: release,
              platform: platform,
              currentPatch: current,
              nextPatch: next,
              snoozed: true,
            ),
            action,
          );
        },
      );
    }
  });
}
