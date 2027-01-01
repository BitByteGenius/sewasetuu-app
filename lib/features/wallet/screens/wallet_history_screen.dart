import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sewasetu/app/theme/app_colors.dart';
import 'package:sewasetu/shared/widgets/app_bar/sewa_app_bar.dart';
import 'package:sewasetu/shared/widgets/app_empty_state.dart';
import '../controllers/wallet_controller.dart';
import '../data/wallet_repository.dart';
import '../widgets/wallet_transaction_tile.dart';

/// Screen 2: Full Immutable Wallet Transaction Ledger (`/wallet/history`).
class WalletHistoryScreen extends StatelessWidget {
  const WalletHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final controller = WalletController.instance;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: const SewaAppBar(
        titleText: 'Transaction History',
        showBackButton: true,
      ),
      body: Column(
        children: [
          // Horizontal M3 filter chips
          SizedBox(
            height: 52,
            child: Obx(() {
              final active = controller.activeFilter.value;
              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                scrollDirection: Axis.horizontal,
                itemCount: WalletLedgerFilter.values.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, index) {
                  final filter = WalletLedgerFilter.values[index];
                  final selected = filter == active;
                  return ChoiceChip(
                    label: Text(filter.displayLabel),
                    selected: selected,
                    showCheckmark: false,
                    labelStyle: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                      color: selected
                          ? Colors.white
                          : (isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textPrimaryLight),
                    ),
                    selectedColor:
                        isDark ? AppColors.primaryLight : AppColors.primary,
                    backgroundColor:
                        isDark ? AppColors.surfaceDark : Colors.white,
                    side: BorderSide(
                      color: selected
                          ? Colors.transparent
                          : (isDark
                              ? AppColors.borderDark
                              : AppColors.borderLight),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (_) => controller.setLedgerFilter(filter),
                  );
                },
              );
            }),
          ),

          // Ledger list or filtered empty state
          Expanded(
            child: Obx(() {
              final rows = controller.transactions;
              final filter = controller.activeFilter.value;
              if (rows.isEmpty) {
                return AppEmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No ${filter.displayLabel} Transactions',
                  description:
                      'Your ${filter.displayLabel.toLowerCase()} wallet entries will appear here automatically.',
                );
              }

              return ListView.separated(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                itemCount: rows.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, index) =>
                    WalletTransactionTile(transaction: rows[index]),
              );
            }),
          ),
        ],
      ),
    );
  }
}
