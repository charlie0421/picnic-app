import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:picnic_lib/presentation/providers/user_info_provider.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

/// Only Picnic's bootstrap opts in. TTJA and unspecified hosts stay off.
final picnicBlueCheckEnabledProvider = Provider<bool>((ref) => false);

/// Do not create a client or make a Blue request for another app variant.
final blueCheckProvider = Provider.autoDispose<BlueCheckController?>((ref) {
  if (!ref.watch(picnicBlueCheckEnabledProvider)) return null;
  try {
    final controller = BlueCheckController(
      supabase,
      refreshProfile: () async {
        await ref.read(userInfoProvider.notifier).getUserProfiles();
      },
    );
    ref.onDispose(controller.dispose);
    unawaited(controller.refresh());
    return controller;
  } catch (_) {
    return null;
  }
});

class BlueCheckStatus {
  const BlueCheckStatus({
    required this.enabled,
    required this.phoneVerified,
    required this.hasBirthDate,
    required this.hasRewardGender,
    required this.purchaseEligible,
    required this.supportedRegions,
  });

  final bool enabled;
  final bool phoneVerified;
  final bool hasBirthDate;
  final bool hasRewardGender;
  final bool purchaseEligible;
  final List<String> supportedRegions;

  static BlueCheckStatus? parse(Object? data) {
    if (data is! Map) return null;
    for (final key in [
      'enabled',
      'phone_verified',
      'has_birth_date',
      'has_reward_gender',
      'purchase_eligible',
    ]) {
      if (data[key] is! bool) return null;
    }
    final regions = data['supported_regions'];
    if (regions is! List ||
        regions.any(
          (r) => r is! String || !RegExp(r'^[A-Z]{2}$').hasMatch(r),
        )) {
      return null;
    }
    return BlueCheckStatus(
      enabled: data['enabled'] as bool,
      phoneVerified: data['phone_verified'] as bool,
      hasBirthDate: data['has_birth_date'] as bool,
      hasRewardGender: data['has_reward_gender'] as bool,
      purchaseEligible: data['purchase_eligible'] as bool,
      supportedRegions: List<String>.unmodifiable(
        regions.cast<String>().toSet(),
      ),
    );
  }
}

enum BlueCheckFailure {
  invalidInput,
  unsupportedRegion,
  clientIpUnavailable,
  disabled,
  requestConflict,
  pending,
  expired,
  incorrectCode,
  limited,
  phoneInUse,
  unavailable,
}

BlueCheckFailure _failure(Object? data) {
  final code = data is Map ? data['code'] : null;
  return switch (code) {
    'BLUE_SMS_INVALID_INPUT' => BlueCheckFailure.invalidInput,
    'BLUE_SMS_UNSUPPORTED_REGION' => BlueCheckFailure.unsupportedRegion,
    'BLUE_SMS_CLIENT_IP_UNAVAILABLE' => BlueCheckFailure.clientIpUnavailable,
    'BLUE_SMS_DISABLED' => BlueCheckFailure.disabled,
    'BLUE_SMS_REQUEST_CONFLICT' => BlueCheckFailure.requestConflict,
    'BLUE_SMS_PENDING' => BlueCheckFailure.pending,
    'BLUE_SMS_EXPIRED' => BlueCheckFailure.expired,
    'BLUE_SMS_INCORRECT_CODE' => BlueCheckFailure.incorrectCode,
    'BLUE_SMS_LIMITED' => BlueCheckFailure.limited,
    'BLUE_SMS_PHONE_IN_USE' => BlueCheckFailure.phoneInUse,
    _ => BlueCheckFailure.unavailable,
  };
}

/// Page-scoped memory only. No number, code, or challenge enters persistence,
/// provider diagnostics, routes, or exceptions.
class BlueCheckController extends ChangeNotifier {
  BlueCheckController(
    this._client, {
    required Future<void> Function() refreshProfile,
  }) : _refreshProfile = refreshProfile,
       _session = _client.auth.currentSession,
       _ownerId = _client.auth.currentUser?.id {
    _auth = _client.auth.onAuthStateChange.listen(
      (event) {
        if (_disposed) return;
        final changed = _observeOwner(event.session?.user.id);
        // Replay and tokenRefreshed for the same owner preserve the request.
        unawaited(_reconcileAuth(refreshStatus: changed));
      },
      onError: (Object _, StackTrace _) {
        // The SDK replays refresh errors even while currentSession is valid.
        // Reconcile identity, never interpret an error payload as signedOut.
        if (!_disposed) unawaited(_reconcileAuth());
      },
    );
  }

  final SupabaseClient _client;
  final Future<void> Function() _refreshProfile;
  StreamSubscription<AuthState>? _auth;
  Session? _session;
  String? _ownerId;
  Timer? _timer;
  Timer? _initialStatusRetry;
  bool _initialStatusRetryUsed = false;
  bool _disposed = false;
  bool _active = true;
  bool _knownAudience = false;
  bool statusLoading = false;
  int _revision = 0;
  int inputRevision = 0;
  bool busy = false;
  BlueCheckStatus? _status;
  BlueCheckFailure? failure;
  String? _phone;
  String? _region;
  String? _requestId;
  String? _challenge;
  DateTime? _expiresAt;
  final Stopwatch _resendClock = Stopwatch();
  Duration _resendWait = Duration.zero;
  bool pending = false;

  bool get _current {
    if (_disposed ||
        _ownerId == null ||
        _client.auth.currentUser?.id != _ownerId) {
      return false;
    }
    try {
      return identical(supabase, _client);
    } on StateError {
      return false;
    }
  }

  String? get ownerId => _current ? _ownerId : null;
  BlueCheckStatus? get status => _current && _active ? _status : null;
  bool get canRecoverStatus =>
      _current && _active && _knownAudience && _status == null;
  bool get hasRequest => _requestId != null;
  bool get hasChallenge => _challenge != null && !pending;
  // A device wall clock is advisory only. Expiry is a server verdict.
  bool get expired => failure == BlueCheckFailure.expired;
  bool get phoneInUse => failure == BlueCheckFailure.phoneInUse;
  int get resendSeconds =>
      ((_resendWait - _resendClock.elapsed).inMilliseconds / 1000).ceil().clamp(
        0,
        300,
      );
  int get expiresSeconds => _expiresAt == null
      ? 0
      : (_expiresAt!.difference(DateTime.now()).inMilliseconds / 1000)
            .ceil()
            .clamp(0, 86400);
  bool get canRestart => _canAct && resendSeconds == 0;
  bool get canRetry =>
      _canAct &&
      !expired &&
      !phoneInUse &&
      ![
        BlueCheckFailure.requestConflict,
        BlueCheckFailure.invalidInput,
        BlueCheckFailure.unsupportedRegion,
        BlueCheckFailure.disabled,
      ].contains(failure) &&
      (failure != BlueCheckFailure.limited || resendSeconds == 0);

  bool _revisionCurrent(int revision) =>
      _current && _active && _revision == revision;
  bool _owns(int revision) =>
      _revisionCurrent(revision) &&
      identical(_client.auth.currentSession, _session);

  /// Let queued A -> B -> A events arrive before adopting a replacement Session.
  /// The event revision protects round trips; identity alone cannot see them.
  Future<bool> _settleOwner(int revision) async {
    while (_revisionCurrent(revision)) {
      final candidate = _client.auth.currentSession;
      if (candidate == null) return false;
      if (identical(candidate, _session)) return true;
      await Future<void>.delayed(Duration.zero);
      if (!_revisionCurrent(revision)) return false;
      if (identical(_client.auth.currentSession, candidate)) {
        _session = candidate;
        return true;
      }
    }
    return false;
  }

  bool _observeOwner(String? next) {
    if (_ownerId == next) return false;
    _ownerId = next;
    _session = null;
    _revision++;
    inputRevision++;
    busy = false;
    statusLoading = false;
    _knownAudience = false;
    _initialStatusRetry?.cancel();
    _initialStatusRetry = null;
    _initialStatusRetryUsed = false;
    _status = null;
    failure = null;
    _clearRequest();
    _notify();
    return true;
  }

  Future<void> _reconcileAuth({bool refreshStatus = false}) async {
    // Always drain the queue, including errors replayed to a new subscriber.
    final revision = _revision;
    await Future<void>.delayed(Duration.zero);
    if (_disposed || revision != _revision) return;
    final changed = _observeOwner(_client.auth.currentUser?.id);
    final currentRevision = _revision;
    if (!_active ||
        !await _settleOwner(currentRevision) ||
        !_owns(currentRevision)) {
      return;
    }
    _notify();
    if ((changed || refreshStatus) && !busy) await refresh();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _clearRequest() {
    _phone = _region = _requestId = _challenge = null;
    _expiresAt = null;
    _resendWait = Duration.zero;
    _resendClock.stop();
    _resendClock.reset();
    pending = false;
    _timer?.cancel();
    _timer = null;
  }

  void _setResendWait(DateTime? serverTime) {
    // At most five minutes of local waiting, even when the device clock is
    // wrong. Elapsed time is monotonic; the backend still enforces its limits.
    final milliseconds = serverTime == null
        ? 60000
        : serverTime.difference(DateTime.now()).inMilliseconds.clamp(0, 300000);
    _resendWait = Duration(milliseconds: milliseconds);
    _resendClock.reset();
    _resendClock.start();
  }

  void setActive(bool active) {
    if (_disposed || _active == active) return;
    _active = active;
    _revision++;
    _initialStatusRetry?.cancel();
    _initialStatusRetry = null;
    if (busy && hasRequest) {
      // A start remains pending. A confirm keeps its challenge for status
      // reconciliation on resume and, if still unverified, explicit retry.
      failure ??= BlueCheckFailure.unavailable;
    }
    busy = false;
    statusLoading = false;
    _status = null;
    _notify();
    if (active) unawaited(refresh());
  }

  Future<void> refresh() async {
    if (!_current || !_active || busy || statusLoading) return;
    _initialStatusRetry?.cancel();
    _initialStatusRetry = null;
    final revision = ++_revision;
    statusLoading = true;
    _status = null;
    _notify();
    try {
      await _readStatus(revision);
    } finally {
      if (_revisionCurrent(revision)) {
        statusLoading = false;
        _notify();
      }
    }
  }

  Future<void> _readStatus(int revision) async {
    if (!await _settleOwner(revision) || !_owns(revision)) return;
    final session = _session!;
    BlueCheckStatus? result;
    var transientFailure = false;
    try {
      final data = await _client
          .rpc('get_blue_check_status')
          .setHeader('Authorization', 'Bearer ${session.accessToken}')
          .timeout(const Duration(seconds: 30));
      result = BlueCheckStatus.parse(data);
    } catch (error) {
      // Unknown is not disabled: hide approval, preserve the owned request.
      transientFailure =
          error is TimeoutException ||
          error is http.ClientException ||
          (error is PostgrestException &&
              const {
                '502',
                '503',
                '504',
                'PGRST000',
                'PGRST001',
                'PGRST002',
              }.contains(error.code));
    }
    if (!await _settleOwner(revision) || !_owns(revision)) return;
    _status = result;
    if (result == null) {
      // Unknown status is represented by _status, independently of the last
      // action verdict. It must not revive an expired or conflicting request.
      if (transientFailure && !_knownAudience && !_initialStatusRetryUsed) {
        // One bounded retry per owner. Missing RPCs, disabled rollout and
        // malformed successful responses do not reveal a CTA or retry loop.
        _initialStatusRetryUsed = true;
        _initialStatusRetry = Timer(const Duration(seconds: 1), () {
          _initialStatusRetry = null;
          if (_revisionCurrent(revision)) unawaited(refresh());
        });
      }
      return;
    }
    _knownAudience = result.enabled;
    if (result.enabled && failure == BlueCheckFailure.disabled) {
      failure = null;
    }
    if (!result.enabled || result.phoneVerified) {
      _clearRequest();
      failure = null;
      inputRevision++;
    }
  }

  void restart() {
    if (!canRestart) return;
    _revision++;
    inputRevision++;
    failure = null;
    _clearRequest();
    _notify();
  }

  Future<void> send({
    required String phone,
    required String region,
    bool resend = false,
  }) async {
    if (!_canAct || status!.phoneVerified) return;
    if (hasRequest && (phoneInUse || !resend || !canRestart)) return;
    if (phone.trim().isEmpty || !status!.supportedRegions.contains(region)) {
      failure = BlueCheckFailure.invalidInput;
      _notify();
      return;
    }
    _phone = phone.trim();
    _region = region;
    _requestId = const Uuid().v4();
    _challenge = null;
    _expiresAt = null;
    _setResendWait(null);
    await _start();
  }

  Future<void> retry() async {
    if (!hasRequest || !canRetry) return;
    await _start();
  }

  Future<void> resend() async {
    if (!hasRequest || !canRestart) return;
    await send(phone: _phone!, region: _region!, resend: true);
  }

  bool get _canAct =>
      _current && _active && !busy && !statusLoading && status?.enabled == true;

  void _tick() {
    _timer ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (_active && !_disposed) _notify();
    });
  }

  void _finish(int revision) {
    if (!_revisionCurrent(revision)) return;
    busy = false;
    if (phoneInUse) {
      _resendWait = Duration.zero;
      _timer?.cancel();
      _timer = null;
    }
    if (failure == BlueCheckFailure.disabled) {
      _knownAudience = false;
      _status = null;
      _clearRequest();
      inputRevision++;
    }
    _notify();
  }

  Future<void> _start() async {
    final revision = ++_revision;
    busy = true;
    pending = true;
    failure = null;
    _notify();
    _tick();
    try {
      if (!await _settleOwner(revision) || !_owns(revision)) return;
      final session = _session!;
      final response = await _client.functions
          .invoke(
            'blue-phone-verification/start',
            headers: {'Authorization': 'Bearer ${session.accessToken}'},
            body: {
              'phone': _phone,
              'region': _region,
              'request_id': _requestId,
            },
          )
          .timeout(const Duration(seconds: 30));
      if (!await _settleOwner(revision) || !_owns(revision)) return;
      final data = response.data;
      if ((response.status != 200 && response.status != 202) || data is! Map) {
        failure = _failure(data);
      } else {
        final challenge = data['challenge_id'];
        final expires = _timestamp(data['expires_at']);
        final resend = _timestamp(data['resend_at']);
        if (challenge is! String ||
            challenge.isEmpty ||
            expires == null ||
            resend == null) {
          failure = BlueCheckFailure.unavailable;
        } else {
          _challenge = challenge;
          _expiresAt = expires;
          _setResendWait(resend);
          pending = response.status == 202;
          failure = pending ? BlueCheckFailure.pending : null;
        }
      }
    } on FunctionException catch (error) {
      if (await _settleOwner(revision) && _owns(revision)) {
        failure = _failure(error.details);
      }
    } catch (_) {
      if (await _settleOwner(revision) && _owns(revision)) {
        failure = BlueCheckFailure.unavailable;
      }
    } finally {
      _finish(revision);
    }
  }

  Future<void> confirm(String code) async {
    if (!_canAct || !hasChallenge || expired || phoneInUse) return;
    if (!RegExp(r'^\d{4,10}$').hasMatch(code)) {
      failure = BlueCheckFailure.invalidInput;
      _notify();
      return;
    }
    final revision = ++_revision;
    busy = true;
    failure = null;
    _notify();
    var reconcile = false;
    try {
      if (!await _settleOwner(revision) || !_owns(revision)) return;
      final session = _session!;
      final response = await _client.functions
          .invoke(
            'blue-phone-verification/confirm',
            headers: {'Authorization': 'Bearer ${session.accessToken}'},
            body: {'challenge_id': _challenge, 'code': code},
          )
          .timeout(const Duration(seconds: 30));
      if (!await _settleOwner(revision) || !_owns(revision)) return;
      final positive =
          response.status == 200 &&
          response.data is Map &&
          response.data['verified'] == true &&
          _timestamp(response.data['verified_at']) != null;
      failure = positive ? null : _failure(response.data);
      reconcile =
          positive ||
          failure == BlueCheckFailure.unavailable ||
          failure == BlueCheckFailure.pending;
    } on FunctionException catch (error) {
      if (!await _settleOwner(revision) || !_owns(revision)) return;
      failure = _failure(error.details);
      reconcile =
          failure == BlueCheckFailure.unavailable ||
          failure == BlueCheckFailure.pending;
    } catch (_) {
      if (!await _settleOwner(revision) || !_owns(revision)) return;
      failure = BlueCheckFailure.unavailable;
      reconcile = true;
    } finally {
      if (reconcile && _revisionCurrent(revision)) {
        await _readStatus(revision);
        if (_owns(revision)) {
          if (_status?.enabled == true && _status?.phoneVerified == true) {
            failure = null;
            try {
              await _refreshProfile();
            } catch (_) {}
          } else {
            // Never infer approval from an Edge response alone.
            failure = BlueCheckFailure.unavailable;
          }
        }
      }
      _finish(revision);
    }
  }

  Future<void> saveBenefits({DateTime? birthDate, String? gender}) async {
    if (!_canAct || status?.phoneVerified != true) return;
    final birth = status!.hasBirthDate ? null : birthDate;
    final rewardGender = status!.hasRewardGender ? null : gender;
    if ((!status!.hasBirthDate && birth == null) ||
        (!status!.hasRewardGender &&
            !['male', 'female'].contains(rewardGender))) {
      failure = BlueCheckFailure.invalidInput;
      _notify();
      return;
    }
    final revision = ++_revision;
    busy = true;
    failure = null;
    _notify();
    try {
      if (!await _settleOwner(revision) || !_owns(revision)) return;
      final session = _session!;
      await _client
          .rpc(
            'update_blue_reward_profile',
            params: {
              'p_birth_date': birth == null
                  ? null
                  : '${birth.year.toString().padLeft(4, '0')}-${birth.month.toString().padLeft(2, '0')}-${birth.day.toString().padLeft(2, '0')}',
              'p_gender': rewardGender,
            },
          )
          .setHeader('Authorization', 'Bearer ${session.accessToken}')
          .timeout(const Duration(seconds: 30));
      if (!await _settleOwner(revision) || !_owns(revision)) return;
      await _readStatus(revision);
      if (_owns(revision)) await _refreshProfile();
    } catch (_) {
      if (await _settleOwner(revision) && _owns(revision)) {
        failure = BlueCheckFailure.unavailable;
      }
    } finally {
      _finish(revision);
    }
  }

  static DateTime? _timestamp(Object? value) {
    if (value is! String || !RegExp(r'(Z|[+-]\d{2}:\d{2})$').hasMatch(value)) {
      return null;
    }
    return DateTime.tryParse(value)?.toUtc();
  }

  @override
  void dispose() {
    _disposed = true;
    _revision++;
    _initialStatusRetry?.cancel();
    _clearRequest();
    unawaited(_auth?.cancel());
    super.dispose();
  }
}
