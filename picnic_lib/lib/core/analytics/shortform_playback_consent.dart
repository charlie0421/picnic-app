import 'package:shared_preferences/shared_preferences.dart';

/// A separate optional permission for first-party shortform playback analysis.
/// ATT/UMP ad permission and merely watching a rewarded ad do not grant this.
/// Positive permission is memory-only, per account, for at most 24 hours.
/// Restart always requires a new explicit opt-in, even if storage has failed.
class ShortformPlaybackConsent {
  ShortformPlaybackConsent({
    Future<SharedPreferences> Function()? preferences,
    Duration Function()? elapsed,
    DateTime Function()? wallNow,
  }) : _preferences = preferences ?? SharedPreferences.getInstance,
       _wallNow = wallNow ?? DateTime.now {
    final watch = Stopwatch()..start();
    _elapsed = elapsed ?? (() => watch.elapsed);
  }

  static final instance = ShortformPlaybackConsent();
  static String storageKey(String owner) =>
      'shortform_playback_analysis_v1:$owner';
  final Future<SharedPreferences> Function() _preferences;
  late final Duration Function() _elapsed;
  final DateTime Function() _wallNow;
  static const _lifetime = Duration(hours: 24);
  final Map<String, _PlaybackGrant> _grants = {};
  final Map<String, int> _generation = {};

  bool isAllowed(String owner) => remaining(owner) > Duration.zero;

  Duration remaining(String owner) {
    final grant = _grants[owner];
    if (grant == null) return Duration.zero;

    final wallNow = _wallNow();
    final wallLeft = grant.wallDeadline.difference(wallNow);
    final elapsedLeft = grant.elapsedDeadline - _elapsed();
    if (wallNow.isBefore(grant.lastWallTime) ||
        wallLeft <= Duration.zero ||
        elapsedLeft <= Duration.zero) {
      _grants.remove(owner);
      return Duration.zero;
    }
    grant.lastWallTime = wallNow;
    return wallLeft < elapsedLeft ? wallLeft : elapsedLeft;
  }

  Future<void> load(String owner) async {
    // Intentionally never restore affirmative preferences from older versions.
    // A route may call load repeatedly without extending a session's permission.
  }

  /// Only the explicit settings control calls this method.
  Future<bool> setAllowed(String owner, bool allowed) async {
    if (owner.isEmpty) return false;
    final generation = (_generation[owner] ?? 0) + 1;
    _generation[owner] = generation;
    _grants.remove(owner);
    try {
      final prefs = await _preferences().timeout(const Duration(seconds: 2));
      final saved = await prefs
          // Clear any legacy grant, never persist a new affirmative grant.
          .setBool(storageKey(owner), false)
          .timeout(const Duration(seconds: 2));
      if (_generation[owner] != generation) return false;
      if (saved && allowed) {
        final wallNow = _wallNow();
        _grants[owner] = _PlaybackGrant(
          elapsedDeadline: _elapsed() + _lifetime,
          wallDeadline: wallNow.add(_lifetime),
          lastWallTime: wallNow,
        );
      }
      return saved;
    } catch (_) {
      return false;
    }
  }
}

/// The wall clock includes device sleep. Elapsed time also bounds each grant.
class _PlaybackGrant {
  _PlaybackGrant({
    required this.elapsedDeadline,
    required this.wallDeadline,
    required this.lastWallTime,
  });

  final Duration elapsedDeadline;
  final DateTime wallDeadline;
  DateTime lastWallTime;
}
