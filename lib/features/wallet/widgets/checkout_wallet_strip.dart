import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sewasetu/app/theme/app_colors.dart';
import '../controllers/wallet_controller.dart';
import '../models/wallet_checkout_calculator.dart';

/// Screen 4: Checkout Wallet Redemption Toggle + Dynamic Bill Summary card.
///
/// Uses [WalletCheckoutCalculator] via [WalletController.instance] so savings
/// and Total Payable update instantaneously without lag.
class CheckoutWalletStrip extends StatelessWidget {
  final double orderSubtotal;

  const CheckoutWalletStrip({
    super.key,
    required this.orderSubtotal,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final controller = WalletController.instance;

    return Obx(() {
      final wallet = controller.summary.value;
      final isApplied = controller.isWalletAppliedAtCheckout.value;
      final preview = WalletCheckoutCalculator.previewEligibleSavings(
        orderSubtotal: orderSubtotal,
        wallet: wallet,
      );
      final applied = controller.calculateCheckout(orderSubtotal);

      final cardBg = isDark ? AppColors.surfaceDark : Colors.white;
      final borderColor =
          isDark ? AppColors.borderDark : const Color(0xFFE2E8F0);
      final titleColor =
          isDark ? AppColors.textPrimaryDark : const Color(0xFF0F172A);
      final mutedColor =
          isDark ? AppColors.textMutedDark : const Color(0xFF64748B);
      final accentColor = isDark ? const Color(0xFF14B8A6) : const Color(0xFF0F766E);
      final greenColor =
          isDark ? const Color(0xFF4ADE80) : const Color(0xFF15803D);

      final subtitle = _buildSubtitle(preview);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Wallet Toggle Card
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isApplied && preview.hasAnySavings
                    ? accentColor.withValues(alpha: 0.45)
                    : borderColor,
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFBBF24)
                            .withValues(alpha: isDark ? 0.2 : 0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: Color(0xFFD97706),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Use Wallet Balance',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: titleColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: preview.hasAnySavings
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: preview.hasAnySavings
                                  ? greenColor
                                  : mutedColor,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: isApplied && preview.hasAnySavings,
                      onChanged: preview.hasAnySavings
                          ? controller.toggleCheckoutWallet
                          : null,
                      activeTrackColor: accentColor,
                    ),
                  ],
                ),
                // Helpful nudge when cart is below min order for Reward Coins
                if (preview.needsMoreForCoins) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF451A03).withValues(alpha: 0.6)
                          : const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFFB45309)
                            : const Color(0xFFFDE68A),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 15,
                          color: Color(0xFFD97706),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            'Add ₹${preview.amountNeededForCoins.toStringAsFixed(0)} more to unlock Reward Coins',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? const Color(0xFFFDE68A)
                                  : const Color(0xFF92400E),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 2. Dynamic Bill Summary Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor, width: 1.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bill Summary',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 12),
                _BillRow(
                  label: 'Service Subtotal',
                  value: '₹${applied.orderSubtotal.toStringAsFixed(0)}',
                  labelColor: mutedColor,
                  valueColor: titleColor,
                ),
                if (applied.isWalletApplied && applied.coinsUsed > 0) ...[
                  const SizedBox(height: 8),
                  _BillRow(
                    label: 'Reward Coins Applied',
                    value: '-₹${applied.coinsUsed.toStringAsFixed(0)}',
                    labelColor: mutedColor,
                    valueColor: greenColor,
                    valueBold: true,
                  ),
                ],
                if (applied.isWalletApplied && applied.creditUsed > 0) ...[
                  const SizedBox(height: 8),
                  _BillRow(
                    label: 'Refund Credit Applied',
                    value: '-₹${applied.creditUsed.toStringAsFixed(0)}',
                    labelColor: mutedColor,
                    valueColor: greenColor,
                    valueBold: true,
                  ),
                ],
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1, color: borderColor),
                ),
                _BillRow(
                  label: 'Total Payable',
                  value: '₹${applied.netPayable.toStringAsFixed(0)}',
                  labelColor: titleColor,
                  valueColor: titleColor,
                  labelBold: true,
                  valueBold: true,
                  isTotal: true,
                ),
                if (applied.isWalletApplied && applied.hasAnySavings) ...[
                  const SizedBox(height: 8),
                  Text(
                    'If cancelled, Coins return with original expiry and Credit/UPI returns to Credit or original source.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      height: 1.3,
                      color: mutedColor,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    });
  }

  String _buildSubtitle(WalletCheckoutResult preview) {
    if (!preview.hasAnySavings) {
      return preview.needsMoreForCoins
          ? 'Reward Coins unlock on orders ₹${WalletController.instance.summary.value.minOrderForCoins.toStringAsFixed(0)}+'
          : 'No wallet balance available for this order';
    }
    final parts = <String>[];
    if (preview.coinsUsed > 0) {
      parts.add('₹${preview.coinsUsed.toStringAsFixed(0)} Coins');
    }
    if (preview.creditUsed > 0) {
      parts.add('₹${preview.creditUsed.toStringAsFixed(0)} Credit');
    }
    final breakdown = parts.isNotEmpty ? ' (${parts.join(' + ')})' : '';
    return 'Save ₹${preview.totalSavings.toStringAsFixed(0)}$breakdown';
  }
}

class _BillRow extends StatelessWidget {
  final String label;
  final String value;
  final Color labelColor;
  final Color valueColor;
  final bool labelBold;
  final bool valueBold;
  final bool isTotal;

  const _BillRow({
    required this.label,
    required this.value,
    required this.labelColor,
    required this.valueColor,
    this.labelBold = false,
    this.valueBold = false,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: isTotal ? 14.5 : 13,
              fontWeight: labelBold ? FontWeight.w800 : FontWeight.w500,
              color: labelColor,
            ),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: isTotal ? 16 : 13.5,
            fontWeight: valueBold ? FontWeight.w800 : FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
