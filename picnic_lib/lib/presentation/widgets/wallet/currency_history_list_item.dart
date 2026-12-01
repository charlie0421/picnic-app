import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:picnic_lib/presentation/providers/blue_check_provider.dart';
import 'package:picnic_lib/core/utils/date.dart';
import 'package:picnic_lib/data/models/wallet/currency_history.dart';
import 'package:picnic_lib/data/models/wallet/wallet_amount.dart';
import 'package:picnic_lib/l10n/app_localizations.dart';
import 'package:picnic_lib/ui/style.dart';

class CurrencyHistoryListItem extends ConsumerWidget {
  const CurrencyHistoryListItem({super.key, required this.item});

  final CurrencyHistoryItemModel item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final delta = item.delta;
    // formatWalletAmount groups digits and carries the minus itself, so only
    // the plus has to be added here. Every other wallet surface uses it.
    final signedDelta = delta > BigInt.zero
        ? '+${formatWalletAmount(delta)}'
        : formatWalletAmount(delta);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  _currencyLabel(
                    context,
                    ref.watch(picnicBlueCheckEnabledProvider),
                  ),
                  style: getTextStyle(AppTypo.body14B, AppColors.grey900),
                ),
                Text(
                  signedDelta,
                  style: getTextStyle(
                    AppTypo.body16B,
                    delta < BigInt.zero
                        ? AppColors.statusError
                        : AppColors.point900,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            formatLocalDateTime(item.createdAt, format: 'yyyy.MM.dd HH:mm:ss'),
            style: getTextStyle(AppTypo.caption12R, AppColors.grey500),
          ),
          if (item.expiresAt != null) ...[
            SizedBox(height: 2.h),
            Text(
              '${AppLocalizations.of(context).bonus_candy_expiration_policy_expiration_date}: ${formatLocalDateTime(item.expiresAt, format: 'yyyy.MM.dd HH:mm:ss')}',
              style: getTextStyle(AppTypo.caption12R, AppColors.grey500),
            ),
          ],
        ],
      ),
    );
  }

  String _currencyLabel(BuildContext context, bool picnic) {
    final l10n = AppLocalizations.of(context);
    if (picnic &&
        item.currency == WalletCurrency.bonusStarCandy &&
        item.eventType == 'BLUE_BONUS' &&
        item.origin == 'blue_purchase_bonus') {
      return l10n.wallet_blue_purchase_bonus;
    }
    return switch (item.currency) {
      WalletCurrency.starCandy => l10n.wallet_star_candy,
      WalletCurrency.bonusStarCandy => l10n.wallet_bonus_star_candy,
      WalletCurrency.cottonCandy => l10n.wallet_cotton_candy,
    };
  }
}
