import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:sewasetu/app/theme/app_colors.dart';
import '../models/wallet_transaction_model.dart';

/// Clean Material Design 3 immutable ledger row used in both Wallet Home and
/// the full Transaction Ledger screen.
class WalletTransactionTile extends StatelessWidget {
  final WalletTransactionModel transaction;

  const WalletTransactionTile({
    super.key,
    required this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tx = transaction;

    final (IconData icon, Color iconColor, Color iconBg) = switch (tx.type) {
      WalletTxType.credit => (
          Icons.arrow_downward_rounded,
          const Color(0xFF059669),
          const Color(0xFFD1FAE5),
        ),
      WalletTxType.debit => (
          Icons.arrow_upward_rounded,
          isDark ? AppColors.textSecondaryDark : const Color(0xFF334155),
          isDark ? AppColors.surfaceVariantDark : const Color(0xFFF1F5F9),
        ),
      WalletTxType.expired => (
          Icons.schedule_rounded,
          const Color(0xFFB45309),
          const Color(0xFFFEF3C7),
        ),
      WalletTxType.reversed => (
          Icons.replay_rounded,
          const Color(0xFF0284C7),
          const Color(0xFFE0F2FE),
        ),
    };

    final String amountText = switch (tx.type) {
      WalletTxType.credit => '+₹${tx.amount.toStringAsFixed(0)}',
      WalletTxType.debit => '-₹${tx.amount.toStringAsFixed(0)}',
      WalletTxType.expired => '₹${tx.amount.toStringAsFixed(0)}',
      WalletTxType.reversed => '+₹${tx.amount.toStringAsFixed(0)}',
    };

    final Color amountColor = switch (tx.type) {
      WalletTxType.credit => const Color(0xFF059669),
      WalletTxType.debit =>
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
      WalletTxType.expired =>
        isDark ? AppColors.textMutedDark : const Color(0xFF94A3B8),
      WalletTxType.reversed => const Color(0xFF0284C7),
    };

    final dateLabel = DateFormat('d MMM, h:mm a').format(tx.createdAt);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isDark ? iconBg.withValues(alpha: 0.22) : iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 19, color: iconColor),
          ),
          const SizedBox(width: 12),

          // Middle details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _MiniTag(
                      label: tx.bucket.displayLabel,
                      color: tx.bucket == WalletBucket.refundCredit
                          ? const Color(0xFF0F766E)
                          : const Color(0xFFD97706),
                      isDark: isDark,
                    ),
                    _MiniTag(
                      label: tx.status.displayLabel,
                      color: tx.status == WalletTxStatus.pending
                          ? const Color(0xFFB45309)
                          : (tx.status == WalletTxStatus.reversed
                              ? const Color(0xFF0284C7)
                              : const Color(0xFF475569)),
                      isDark: isDark,
                    ),
                    if (tx.bookingId != null && tx.bookingId!.isNotEmpty)
                      Text(
                        '#${tx.bookingId}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.textMutedDark
                              : AppColors.textSecondaryLight,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  dateLabel,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: isDark
                        ? AppColors.textMutedDark
                        : const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Right amount
          Text(
            amountText,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: amountColor,
              decoration:
                  tx.type == WalletTxType.expired ? TextDecoration.lineThrough : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  final String label;
  final Color color;
  final bool isDark;

  const _MiniTag({
    required this.label,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.22 : 0.10),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
          color: isDark ? Color.lerp(color, Colors.white, 0.35) : color,
        ),
      ),
    );
  }
}
