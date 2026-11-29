import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    _ => BlueCheckFailure.unavailable,
  };
}

/// Page-scoped memory only. Sensitive input is never placed in provider state,
/// routes, persistence, exception messages, or diagnostics.
class BlueCheckController extends ChangeNotifier {
  BlueCheckController(
    this._client, {
    required Future<void> Function() refreshProfile,
  }) : _refreshProfile = refreshProfile,
       _session = _client.auth.currentSession {
    _auth = _client.auth.onAuthStateChange.listen(
      (event) {
        if (identical(_session, event.session)) return;
        _session = event.session;
        _resetOwner();
        if (_active) unawaited(refresh());
      },
      onError: (Object _) {
        _session = null;
        _resetOwner();
      },
    );
  }

  final SupabaseClient _client;
  final Future<void> Function() _refreshProfile;
  StreamSubscription<AuthState>? _auth;
  Session? _session;
  Timer? _timer;
  bool _disposed = false;
  bool _active = true;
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
  DateTime? _resendAt;
  bool pending = false;

  String? get ownerId => _current ? _session?.user.id : null;
  BlueCheckStatus? get status => _current && _active ? _status : null;
  bool get _current =>
      !_disposed &&
      _session != null &&
      identical(_client.auth.currentSession, _session) &&
      identical(supabase, _client);
  bool get hasRequest => _requestId != null;
  bool get hasChallenge => _challenge != null && !pending;
  bool get expired =>
      failure == BlueCheckFailure.expired ||
      (_expiresAt != null && !DateTime.now().isBefore(_expiresAt!));
  int get resendSeconds => _seconds(_resendAt);
  int get expiresSeconds => _seconds(_expiresAt);
  bool get canRestart => !busy && resendSeconds == 0;
  bool get canRetry =>
      !busy &&
      !expired &&
      ![
        BlueCheckFailure.requestConflict,
        BlueCheckFailure.invalidInput,
        BlueCheckFailure.unsupportedRegion,
        BlueCheckFailure.disabled,
      ].contains(failure) &&
      (failure != BlueCheckFailure.limited || resendSeconds == 0);
  int _seconds(DateTime? time) => time == null
      ? 0
      : ((time.difference(DateTime.now()).inMilliseconds / 1000).ceil()).clamp(
          0,
          86400,
        );

  bool _owns(int revision, Session session) =>
      _current &&
      _active &&
      _revision == revision &&
      identical(_session, session);
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _clearRequest() {
    _phone = _region = _requestId = _challenge = null;
    _expiresAt = _resendAt = null;
    pending = false;
    _timer?.cancel();
    _timer = null;
  }

  void _resetOwner() {
    _revision++;
    inputRevision++;
    busy = false;
    _status = null;
    failure = null;
    _clearRequest();
    _notify();
  }

  void setActive(bool active) {
    if (_disposed || _active == active) return;
    _active = active;
    _revision++;
    inputRevision++;
    // Keep a send's UUID and payload in memory for an explicit safe retry.
    // Discard late responses; never apply an unobserved confirmation.
    if (busy && hasRequest) {
      pending = true;
      failure = BlueCheckFailure.unavailable;
    }
    busy = false;
    _status = null;
    _notify();
    if (active) unawaited(refresh());
  }

  Future<void> refresh() async {
    if (!_current || !_active || busy) return;
    final session = _session!;
    final revision = ++_revision;
    _status = null;
    _notify();
    await _readStatus(revision, session);
    if (_owns(revision, session)) _notify();
  }

  Future<void> _readStatus(int revision, Session session) async {
    BlueCheckStatus? result;
    try {
      final data = await _client
          .rpc('get_blue_check_status')
          .setHeader('Authorization', 'Bearer ${session.accessToken}')
          .timeout(const Duration(seconds: 30));
      result = BlueCheckStatus.parse(data);
    } catch (_) {
      // Missing, disabled, and malformed backends all fail closed.
    }
    if (!_owns(revision, session)) return;
    _status = result;
    if (result?.enabled != true || result?.phoneVerified == true) {
      _clearRequest();
      inputRevision++;
    }
  }

  void restart() {
    if (!_current || !_active || !canRestart) return;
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
    if (hasRequest && (!resend || !canRestart)) return;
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
    // Unknown transport results have a conservative restart cooldown.
    _resendAt = DateTime.now().add(const Duration(seconds: 60));
    await _start();
  }

  Future<void> retry() async {
    if (!_canAct || !hasRequest || !canRetry) return;
    await _start();
  }

  Future<void> resend() async {
    if (!_canAct || !hasRequest || !canRestart) return;
    await send(phone: _phone!, region: _region!, resend: true);
  }

  bool get _canAct => _current && _active && !busy && status?.enabled == true;

  void _tick() {
    _timer ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_active || _disposed) return;
      if (expired) failure = BlueCheckFailure.expired;
      _notify();
    });
  }

  Future<void> _start() async {
    final session = _session!;
    final revision = ++_revision;
    busy = true;
    pending = true;
    failure = null;
    _notify();
    _tick();
    try {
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
      if (!_owns(revision, session)) return;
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
          _resendAt = resend;
          pending = response.status == 202;
          failure = expired
              ? BlueCheckFailure.expired
              : pending
              ? BlueCheckFailure.pending
              : null;
        }
      }
    } on FunctionException catch (error) {
      if (_owns(revision, session)) failure = _failure(error.details);
    } catch (_) {
      if (_owns(revision, session)) failure = BlueCheckFailure.unavailable;
    } finally {
      if (_owns(revision, session)) {
        busy = false;
        if (failure == BlueCheckFailure.disabled) _status = null;
        _notify();
      }
    }
  }

  Future<void> confirm(String code) async {
    if (!_canAct || !hasChallenge || expired) return;
    if (!RegExp(r'^\d{4,10}$').hasMatch(code)) {
      failure = BlueCheckFailure.invalidInput;
      _notify();
      return;
    }
    final session = _session!;
    final revision = ++_revision;
    busy = true;
    failure = null;
    _notify();
    try {
      final response = await _client.functions
          .invoke(
            'blue-phone-verification/confirm',
            headers: {'Authorization': 'Bearer ${session.accessToken}'},
            body: {'challenge_id': _challenge, 'code': code},
          )
          .timeout(const Duration(seconds: 30));
      if (!_owns(revision, session)) return;
      if (response.status != 200 ||
          response.data is! Map ||
          response.data['verified'] != true ||
          _timestamp(response.data['verified_at']) == null) {
        failure = _failure(response.data);
      } else {
        await _readStatus(revision, session);
        if (_owns(revision, session)) await _refreshProfile();
      }
    } on FunctionException catch (error) {
      if (_owns(revision, session)) failure = _failure(error.details);
    } catch (_) {
      if (_owns(revision, session)) failure = BlueCheckFailure.unavailable;
    } finally {
      if (_owns(revision, session)) {
        busy = false;
        if (failure == BlueCheckFailure.disabled) _status = null;
        _notify();
      }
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
    final session = _session!;
    final revision = ++_revision;
    busy = true;
    failure = null;
    _notify();
    try {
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
      if (!_owns(revision, session)) return;
      // Re-read the status rather than inferring completion from submitted input.
      await _readStatus(revision, session);
      if (_owns(revision, session)) await _refreshProfile();
    } catch (_) {
      if (_owns(revision, session)) failure = BlueCheckFailure.unavailable;
    } finally {
      if (_owns(revision, session)) {
        busy = false;
        _notify();
      }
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
    _clearRequest();
    unawaited(_auth?.cancel());
    super.dispose();
  }
}
