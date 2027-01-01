import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'wallet_summary_model.dart';

/// Pure immutable calculation output for a checkout wallet application.
@immutable
class WalletCheckoutResult {
  final double orderSubtotal;
  final double coinsUsed;
  final double creditUsed;
  final double netPayable;
  final double amountNeededForCoins;
  final bool isWalletApplied;

  const WalletCheckoutResult({
    required this.orderSubtotal,
    required this.coinsUsed,
    required this.creditUsed,
    required this.netPayable,
    required this.amountNeededForCoins,
    required this.isWalletApplied,
  });

  double get totalSavings => coinsUsed + creditUsed;
  bool get hasAnySavings => totalSavings > 0;
  bool get needsMoreForCoins => amountNeededForCoins > 0;
}

/// Clear breakdown documenting split-payment reversal on booking cancellation.
@immutable
class SplitRefundPreview {
  final double refundToCoins;
  final double refundToCreditOrSource;
  final String explanation;

  const SplitRefundPreview({
    required this.refundToCoins,
    required this.refundToCreditOrSource,
    required this.explanation,
  });
}

/// Pure, unit-testable two-bucket wallet deduction & split-refund engine.
abstract final class WalletCheckoutCalculator {
  /// Calculates exact checkout deduction using the production two-bucket rules:
  /// 1. **Reward Coins (FIFO expiring first):** Eligible only when
  ///    `orderSubtotal >= wallet.minOrderForCoins`. Capped at
  ///    `min(orderSubtotal * maxCoinRedemptionPercent, maxCoinRedemptionCap)`.
  /// 2. **Refund Credit:** 100% usable against the remaining amount after coins.
  /// 3. **Net Payable:** `orderSubtotal - coinsUsed - creditUsed`.
  static WalletCheckoutResult calculate({
    required double orderSubtotal,
    required WalletSummaryModel wallet,
    required bool isWalletApplied,
  }) {
    final safeSubtotal = math.max(0.0, orderSubtotal);
    final meetsMinOrder = safeSubtotal >= wallet.minOrderForCoins;
    final neededForCoins = (!meetsMinOrder && wallet.rewardCoins > 0)
        ? (wallet.minOrderForCoins - safeSubtotal)
        : 0.0;

    // Max potential deductions (useful for previewing subtitle even when toggle is off)
    final double potentialCoins = meetsMinOrder
        ? math.min(
            wallet.rewardCoins,
            math.min(
              safeSubtotal * wallet.maxCoinRedemptionPercent,
              wallet.maxCoinRedemptionCap,
            ),
          )
        : 0.0;
    final double remainingAfterCoins =
        math.max(0.0, safeSubtotal - potentialCoins);
    final double potentialCredit =
        math.min(wallet.refundCredit, remainingAfterCoins);

    if (!isWalletApplied) {
      return WalletCheckoutResult(
        orderSubtotal: safeSubtotal,
        coinsUsed: 0.0,
        creditUsed: 0.0,
        netPayable: safeSubtotal,
        amountNeededForCoins: neededForCoins,
        isWalletApplied: false,
      );
    }

    return WalletCheckoutResult(
      orderSubtotal: safeSubtotal,
      coinsUsed: potentialCoins,
      creditUsed: potentialCredit,
      netPayable: math.max(0.0, safeSubtotal - potentialCoins - potentialCredit),
      amountNeededForCoins: neededForCoins,
      isWalletApplied: true,
    );
  }

  /// Computes maximum eligible savings preview (used on toggle subtitle).
  static WalletCheckoutResult previewEligibleSavings({
    required double orderSubtotal,
    required WalletSummaryModel wallet,
  }) {
    return calculate(
      orderSubtotal: orderSubtotal,
      wallet: wallet,
      isWalletApplied: true,
    );
  }

  /// Documents exact split-payment reversal semantics if a booking is cancelled.
  static SplitRefundPreview splitRefundPreview({
    required double coinsUsed,
    required double creditUsed,
    required double externalPaid,
  }) {
    final refundToCreditOrSource = creditUsed + externalPaid;
    return SplitRefundPreview(
      refundToCoins: coinsUsed,
      refundToCreditOrSource: refundToCreditOrSource,
      explanation:
          'Reward Coins (₹${coinsUsed.toStringAsFixed(0)}) return to your Coins bucket with their original expiry date. Refund Credit / UPI / Cash (₹${refundToCreditOrSource.toStringAsFixed(0)}) returns to Refund Credit or original payment source.',
    );
  }
}
