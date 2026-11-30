import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:picnic_lib/data/models/wallet/wallet_summary.dart';
import 'package:picnic_lib/presentation/providers/wallet_provider.dart';
import 'package:picnic_lib/presentation/providers/blue_check_provider.dart';

/// Writes the wallet summary a verified purchase came back with.
///
/// A named type rather than a bare `void Function(WalletSummaryModel)` because
/// `PurchaseSettlementStep` applies the wallet *whether or not the store is
/// still mounted* - the candy was granted server-side the moment the receipt
/// verified, so skipping the write leaves `walletSummaryProvider` on the
/// pre-purchase balance. `ConsumerState.ref` throws (`This widget has been
/// unmounted, so the State no longer has a context`) as soon as `mounted` is
/// false, so a closure over `ref` cannot satisfy that invariant. Requiring this
/// type at the call site is what stops one being passed.
abstract interface class WalletSummaryApplier {
  void call(WalletSummaryModel wallet);
}

/// Re-reads the wallet from the server.
///
/// The companion of [WalletSummaryApplier] for the settlements that arrive
/// *without* a balance to apply: a duplicate the server reports as
/// grant-confirmed carries only the verdict, not the amounts, yet the candy is
/// already credited. Applying nothing would leave the displayed balance on the
/// pre-purchase value until something else happened to refresh it.
///
/// Same container-not-`ref` rule as [WalletSummaryApplier], for the same
/// reason: this runs on the far side of receipt verification, which the user is
/// free to walk out on.
abstract interface class WalletSummaryRefresher {
  Future<void> refresh();
}

/// The production refresher: it re-reads through the [ProviderContainer],
/// captured while the store was still mounted.
final class ContainerWalletSummaryRefresher implements WalletSummaryRefresher {
  ContainerWalletSummaryRefresher.of(BuildContext context)
    : this.forContainer(ProviderScope.containerOf(context, listen: false));

  const ContainerWalletSummaryRefresher.forContainer(this._container);

  final ProviderContainer _container;

  @override
  Future<void> refresh() =>
      _container.read(walletSummaryProvider.notifier).refresh();
}

/// The production applier: it writes through the [ProviderContainer], captured
/// while the store was still mounted.
///
/// Same move as `voting_dialog.dart`'s post-failure wallet refresh
/// (PICNIC-APP-530), for the same reason: the container belongs to the
/// app-level `ProviderScope`, so it outlives the store route the user just
/// walked out of, while the `State` that reached it does not.
///
/// The capture has to happen up front - holding the [BuildContext] and looking
/// the container up on demand is the same bug, because the lookup itself needs
/// a live element.
/// The capture is also *when the account is decided* (PICNIC-2664).
///
/// Outliving the route is the point, but it is also the hazard: between the tap
/// and the verified receipt the user can sign out or switch accounts, and this
/// adapter would happily write the first account's balance onto the second's
/// screen. So the same constructor that captures the container captures the
/// owner, and [WalletSummary.setSummary] drops the write if it no longer holds.
/// Capturing here rather than at [call] time is what makes the check mean
/// anything - at call time the answer is always "yes, current".
final class ContainerWalletSummaryApplier implements WalletSummaryApplier {
  /// Captures the container behind [context]. Call this while the widget that
  /// owns [context] is mounted - `initState` is the natural place.
  ContainerWalletSummaryApplier.of(BuildContext context)
    : this.forContainer(ProviderScope.containerOf(context, listen: false));

  ContainerWalletSummaryApplier.forContainer(ProviderContainer container)
    : this._(
        container,
        container.read(walletSummaryProvider.notifier).captureOwner(),
      );

  const ContainerWalletSummaryApplier._(this._container, this._owner);

  final ProviderContainer _container;
  final WalletWriteToken _owner;

  @override
  void call(WalletSummaryModel wallet) => _container
      .read(walletSummaryProvider.notifier)
      .setSummary(wallet, owner: _owner);
}

/// Captured once before handleOptimizedPurchase, separately for each receipt.
/// Picnic binds the wallet and history to the account starting this settlement.
final class PurchaseSettlementWallet {
  PurchaseSettlementWallet._(this.applier, this.refresher, this.presentReceipt);

  factory PurchaseSettlementWallet.capture({
    required ProviderContainer container,
    required WalletSummaryApplier applyWalletSummary,
    required WalletSummaryRefresher refreshWalletSummary,
  }) {
    if (!container.read(picnicBlueCheckEnabledProvider)) {
      return PurchaseSettlementWallet._(
        applyWalletSummary,
        refreshWalletSummary,
        (present) => present(),
      );
    }
    final history = _PurchaseHistory(
      container,
      container.read(walletSummaryProvider.notifier).captureOwner(),
    );
    return PurchaseSettlementWallet._(
      _PurchaseHistoryApplier(
        ContainerWalletSummaryApplier._(container, history.owner),
        history,
      ),
      _PurchaseHistoryRefresher(refreshWalletSummary, history),
      (present) => container
          .read(walletSummaryProvider.notifier)
          .runForPurchaseOwner(history.owner, present),
    );
  }

  final WalletSummaryApplier applier;
  final WalletSummaryRefresher refresher;
  final Future<void> Function(Future<void> Function()) presentReceipt;
}

final class _PurchaseHistory {
  _PurchaseHistory(this.container, this.owner);
  final ProviderContainer container;
  final WalletWriteToken owner;

  Future<void> refresh() => container
      .read(walletSummaryProvider.notifier)
      .refreshPurchaseHistory(owner: owner);
}

final class _PurchaseHistoryApplier implements WalletSummaryApplier {
  _PurchaseHistoryApplier(this.delegate, this.history);
  final WalletSummaryApplier delegate;
  final _PurchaseHistory history;

  @override
  void call(WalletSummaryModel wallet) {
    try {
      if (history.owner.ownerId != null) delegate(wallet);
    } finally {
      unawaited(history.refresh());
    }
  }
}

final class _PurchaseHistoryRefresher implements WalletSummaryRefresher {
  _PurchaseHistoryRefresher(this.delegate, this.history);
  final WalletSummaryRefresher delegate;
  final _PurchaseHistory history;

  @override
  Future<void> refresh() async {
    try {
      await delegate.refresh();
    } finally {
      // A summary timeout or cached value cannot undo the verified receipt.
      await history.refresh();
    }
  }
}
