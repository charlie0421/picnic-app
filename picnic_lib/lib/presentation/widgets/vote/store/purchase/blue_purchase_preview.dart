import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:picnic_lib/presentation/providers/blue_check_provider.dart';
import 'package:picnic_lib/supabase_options.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// A store-scoped, authenticated pair of server verdicts. No persistent cache
/// and no per-card requests: one quantity response contains the whole catalog.
/// Only Picnic creates this controller; purchase submission never depends on it.
class BluePurchasePreviewController extends ChangeNotifier {
  BluePurchasePreviewController(this._client)
    : _session = _client.auth.currentSession {
    _auth = _client.auth.onAuthStateChange.listen(
      (event) {
        if (_disposed) return;
        if (identical(event.session, _session) &&
            identical(_client.auth.currentSession, _session)) {
          return; // Initial replay is not another store entry.
        }
        _authChanged();
      },
      onError: (Object _, StackTrace _) {
        if (!_disposed) _authChanged();
      },
    );
  }

  final SupabaseClient _client;
  StreamSubscription<AuthState>? _auth;
  Session? _session;
  bool _disposed = false;
  bool _active = true;
  int _revision = 0;
  int _quantity = 1;
  _BlueSnapshot? _snapshot;

  bool get _current {
    if (_disposed ||
        !_active ||
        _session == null ||
        !identical(_session, _client.auth.currentSession)) {
      return false;
    }
    try {
      return identical(supabase, _client);
    } on StateError {
      return false;
    }
  }

  bool _owns(int revision) => _current && revision == _revision;

  void _clear() {
    _revision++;
    _snapshot = null;
    notifyListeners();
  }

  void _authChanged() {
    _session = _client.auth.currentSession;
    _clear();
    final revision = _revision;
    // Drain queued A -> B -> A events before issuing a replacement pair.
    unawaited(
      Future<void>(() async {
        if (!_owns(revision)) return;
        await refresh(quantity: _quantity);
      }),
    );
  }

  void setActive(bool active) {
    if (_disposed || _active == active) return;
    _active = active;
    _clear();
    if (active) unawaited(refresh(quantity: _quantity));
  }

  Future<void> refresh({required int quantity}) async {
    if (_disposed) return;
    _quantity = quantity;
    _clear();
    final revision = _revision;
    _session = _client.auth.currentSession;
    if (!_owns(revision) || quantity < 1) return;
    // Auth events can be queued behind the initiating tap or response.
    await Future<void>.delayed(Duration.zero);
    if (!_owns(revision)) return;
    final session = _session!;
    try {
      final responses = await Future.wait<Object?>([
        _client
            .rpc('get_blue_check_status')
            .setHeader('Authorization', 'Bearer ${session.accessToken}')
            .timeout(const Duration(seconds: 6)),
        _client
            .rpc(
              'get_blue_purchase_bonus_preview',
              params: {'p_channel': 'MOBILE', 'p_quantity': quantity},
            )
            .setHeader('Authorization', 'Bearer ${session.accessToken}')
            .timeout(const Duration(seconds: 6)),
      ]);
      if (!_owns(revision)) return;
      // Older installed preview RPCs do not enforce the write flag. A fresh
      // status verdict is mandatory, even when the preview claims eligibility.
      // SMS enabled/phoneVerified are not purchase authorization conditions.
      if (BlueCheckStatus.parse(responses[0])?.purchaseEligible != true) return;
      _snapshot = _BlueSnapshot.parse(responses[1], quantity);
    } catch (_) {
      // Missing RPCs and failed reads hide Blue only. Never affect checkout.
    } finally {
      if (_owns(revision)) notifyListeners();
    }
  }

  BigInt? bonusFor(Map<String, dynamic> product, {required int quantity}) {
    if (!_current || quantity != _quantity) return null;
    final snapshot = _snapshot;
    if (snapshot == null || quantity != snapshot.quantity) return null;
    final id = product['id'];
    if (id is! String) return null;
    // The catalog ID is the authority. Never derive it from a store SKU.
    final row = snapshot.products[id];
    if (row == null) return null;
    final base = _catalogInteger(product['star_candy']);
    final bonus = _catalogInteger(
      product['star_candy_bonus'] ?? product['bonus_star_candy'] ?? 0,
    );
    if (base == null || bonus == null || row.unitBaseReward != base + bonus) {
      return null;
    }
    return row.bonus;
  }

  @override
  void dispose() {
    _disposed = true;
    _revision++;
    _snapshot = null;
    unawaited(_auth?.cancel());
    super.dispose();
  }
}

typedef _BlueProduct = ({BigInt unitBaseReward, BigInt bonus});

class _BlueSnapshot {
  _BlueSnapshot(this.quantity, this.products);
  final int quantity;
  final Map<String, _BlueProduct> products;

  static _BlueSnapshot? parse(Object? data, int quantity) {
    if (data is! Map ||
        data['visible'] != true ||
        data['eligible'] != true ||
        data['channel'] != 'MOBILE' ||
        data['rounding'] != 'ceil_per_transaction' ||
        data['quantity'] is! int ||
        data['quantity'] != quantity) {
      return null;
    }
    final conditions = data['conditions'];
    if (conditions is! Map ||
        [
          'verification',
          'birth_date',
          'gender',
        ].any((key) => conditions[key] != true)) {
      return null;
    }
    final rows = data['products'];
    if (rows is! List) return null;
    final products = <String, _BlueProduct>{};
    for (final row in rows) {
      if (row is! Map) return null;
      final id = row['product_id'];
      final unit = _wireInteger(row['unit_base_reward']);
      final bonus = _wireInteger(row['bonus_amount']);
      if (id is! String ||
          id.isEmpty ||
          id.trim() != id ||
          unit == null ||
          bonus == null ||
          products.containsKey(id)) {
        return null;
      }
      products[id] = (unitBaseReward: unit, bonus: bonus);
    }
    return _BlueSnapshot(quantity, Map.unmodifiable(products));
  }
}

BigInt? _wireInteger(Object? value) =>
    value is int && value >= 0 && value <= 9007199254740991
    ? BigInt.from(value)
    : null;

BigInt? _catalogInteger(Object? value) {
  if (value is String && RegExp(r'^\d+$').hasMatch(value)) {
    return BigInt.tryParse(value);
  }
  if (value is double &&
      value.isFinite &&
      value >= 0 &&
      value <= 9007199254740991 &&
      value == value.truncateToDouble()) {
    return BigInt.from(value);
  }
  return _wireInteger(value);
}
