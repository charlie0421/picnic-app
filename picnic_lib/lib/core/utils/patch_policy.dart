import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:picnic_lib/core/utils/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PatchUpdateMode { force, soft, silent }

enum PatchDialogAction { none, soft, force }

@immutable
class PatchUpdatePolicy {
  const PatchUpdatePolicy._(this.mode, this.critical);

  static const defaults = PatchUpdatePolicy._(PatchUpdateMode.silent, {});
  static final _releasePattern = RegExp(r'^\S+\+[^+\s]+$');

  final PatchUpdateMode mode;
  final Map<String, Map<String, int>> critical;

  factory PatchUpdatePolicy.parse(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) return defaults;
    if (!value.startsWith('{')) {
      return PatchUpdatePolicy._(_parseMode(value), const {});
    }

    final json = jsonDecode(value) as Map<String, dynamic>;
    if (json.keys.any((key) => key != 'mode' && key != 'critical')) {
      throw const FormatException('알 수 없는 패치 정책 항목');
    }
    final mode = json.containsKey('mode')
        ? _parseMode(json['mode'])
        : PatchUpdateMode.silent;
    final critical = json.containsKey('critical')
        ? _parseCritical(json['critical'])
        : const <String, Map<String, int>>{};
    return PatchUpdatePolicy._(mode, critical);
  }

  static PatchUpdateMode _parseMode(Object? value) =>
      switch (value is String ? value.trim().toLowerCase() : null) {
        'force' => PatchUpdateMode.force,
        'soft' => PatchUpdateMode.soft,
        'silent' => PatchUpdateMode.silent,
        _ => throw const FormatException('알 수 없는 패치 모드'),
      };

  static Map<String, Map<String, int>> _parseCritical(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('중요 패치 규칙은 JSON 객체여야 합니다');
    }

    final critical = <String, Map<String, int>>{};
    for (final MapEntry(key: release, value: rules) in value.entries) {
      if (!_releasePattern.hasMatch(release) ||
          rules is! Map<String, dynamic>) {
        throw const FormatException('잘못된 릴리스 규칙');
      }
      final platforms = <String, int>{};
      for (final MapEntry(key: platform, value: minPatch) in rules.entries) {
        if ((platform != 'android' && platform != 'ios') ||
            minPatch is! int ||
            minPatch <= 0) {
          throw const FormatException('잘못된 플랫폼 또는 중요 패치 번호');
        }
        platforms[platform] = minPatch;
      }
      critical[release] = Map.unmodifiable(platforms);
    }
    return Map.unmodifiable(critical);
  }
}

PatchDialogAction decidePatchAction(
  PatchUpdatePolicy policy, {
  required String? release,
  required String? platform,
  required int? currentPatch,
  required int nextPatch,
  required bool snoozed,
}) {
  final minPatch = policy.critical[release]?[platform];
  if (minPatch != null &&
      nextPatch >= minPatch &&
      (currentPatch ?? 0) < minPatch) {
    return PatchDialogAction.force;
  }

  return switch (policy.mode) {
    PatchUpdateMode.force => PatchDialogAction.force,
    PatchUpdateMode.soft =>
      snoozed ? PatchDialogAction.none : PatchDialogAction.soft,
    PatchUpdateMode.silent => PatchDialogAction.none,
  };
}

class PatchPolicy {
  PatchPolicy._();

  static const _prefsKey = 'patch_update_policy';
  static const _fetchTimeout = Duration(seconds: 10);
  static const _cacheReadTimeout = Duration(seconds: 3);

  static PatchUpdatePolicy current = PatchUpdatePolicy.defaults;
  static Future<void>? _cacheLoad;
  static Future<void>? _cacheWrite;
  static int _refreshSequence = 0;
  static bool _softSnoozed = false;

  static bool get softSnoozed => _softSnoozed;

  static void snoozeSoftPrompt() => _softSnoozed = true;

  static Future<void> loadCached() => _cacheLoad ??= _readCached();

  static Future<void> _readCached() async {
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        _cacheReadTimeout,
      );
      final raw = prefs.getString(_prefsKey);
      if (raw != null) current = PatchUpdatePolicy.parse(raw);
    } catch (_) {
      logger.e('패치 정책 캐시 읽기 실패');
    }
  }

  static Future<void> refresh(
    Future<String?> Function() fetch, {
    Duration? timeout,
  }) async {
    final sequence = ++_refreshSequence;
    final String? raw;
    final PatchUpdatePolicy policy;
    try {
      raw = await fetch().timeout(timeout ?? _fetchTimeout);
      policy = PatchUpdatePolicy.parse(raw);
    } on FormatException catch (error) {
      logger.e('패치 정책 형식 오류: ${error.message}');
      return;
    } catch (_) {
      logger.e('패치 정책 갱신 실패');
      return;
    }
    if (sequence != _refreshSequence) return;

    current = policy;
    // 완료된 Future를 미리 보관하지 않고 호출자의 Zone에서 체인을 시작한다.
    _cacheWrite = (_cacheWrite ?? Future<void>.value()).then(
      (_) => _writeCached(raw ?? '', sequence),
    );
  }

  static Future<void> _writeCached(String raw, int sequence) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (sequence != _refreshSequence) return;
      if (!await prefs.setString(_prefsKey, raw)) {
        logger.e('패치 정책 저장 실패');
      }
    } catch (_) {
      logger.e('패치 정책 저장 실패');
    }
  }

  @visibleForTesting
  static Future<void> get pendingCacheWrite =>
      _cacheWrite ?? Future<void>.value();

  @visibleForTesting
  static void resetForTest() {
    current = PatchUpdatePolicy.defaults;
    _cacheLoad = null;
    _cacheWrite = null;
    _refreshSequence = 0;
    _softSnoozed = false;
  }
}
