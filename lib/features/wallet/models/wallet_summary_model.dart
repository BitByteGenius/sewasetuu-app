import 'package:flutter/foundation.dart';

/// Two-bucket closed-loop wallet summary matching the production ledger schema.
///
/// - [refundCredit]: Never expires; 100% usable on any booking.
/// - [rewardCoins]: Promotional / referral / cashback coins (1 Coin = ₹1);
///   subject to redemption cap, minimum order value, and expiry windows.
@immutable
class WalletSummaryModel {
  final double refundCredit;
  final double rewardCoins;
  final double expiringSoonAmount;
  final DateTime? nextExpiryDate;
  final double maxCoinRedemptionPercent;
  final double maxCoinRedemptionCap;
  final double minOrderForCoins;

  const WalletSummaryModel({
    required this.refundCredit,
    required this.rewardCoins,
    this.expiringSoonAmount = 0.0,
    this.nextExpiryDate,
    this.maxCoinRedemptionPercent = 0.20,
    this.maxCoinRedemptionCap = 150.0,
    this.minOrderForCoins = 299.0,
  });

  /// Combined usable balance across both buckets.
  double get totalBalance => refundCredit + rewardCoins;

  /// Days remaining until [nextExpiryDate] (rounded up), or `null` if none.
  int? daysUntilExpiry([DateTime? now]) {
    if (nextExpiryDate == null) return null;
    final ref = now ?? DateTime.now();
    final diff = nextExpiryDate!.difference(ref).inHours;
    if (diff <= 0) return 0;
    return (diff / 24).ceil();
  }

  WalletSummaryModel copyWith({
    double? refundCredit,
    double? rewardCoins,
    double? expiringSoonAmount,
    DateTime? nextExpiryDate,
    double? maxCoinRedemptionPercent,
    double? maxCoinRedemptionCap,
    double? minOrderForCoins,
  }) {
    return WalletSummaryModel(
      refundCredit: refundCredit ?? this.refundCredit,
      rewardCoins: rewardCoins ?? this.rewardCoins,
      expiringSoonAmount: expiringSoonAmount ?? this.expiringSoonAmount,
      nextExpiryDate: nextExpiryDate ?? this.nextExpiryDate,
      maxCoinRedemptionPercent:
          maxCoinRedemptionPercent ?? this.maxCoinRedemptionPercent,
      maxCoinRedemptionCap: maxCoinRedemptionCap ?? this.maxCoinRedemptionCap,
      minOrderForCoins: minOrderForCoins ?? this.minOrderForCoins,
    );
  }

  factory WalletSummaryModel.fromJson(Map<String, dynamic> json) {
    return WalletSummaryModel(
      refundCredit: (json['refund_credit'] as num?)?.toDouble() ?? 0.0,
      rewardCoins: (json['reward_coins'] as num?)?.toDouble() ?? 0.0,
      expiringSoonAmount:
          (json['expiring_soon_amount'] as num?)?.toDouble() ?? 0.0,
      nextExpiryDate: json['next_expiry_date'] != null
          ? DateTime.tryParse(json['next_expiry_date'].toString())
          : null,
      maxCoinRedemptionPercent:
          (json['max_coin_redemption_percent'] as num?)?.toDouble() ?? 0.20,
      maxCoinRedemptionCap:
          (json['max_coin_redemption_cap'] as num?)?.toDouble() ?? 150.0,
      minOrderForCoins:
          (json['min_order_for_coins'] as num?)?.toDouble() ?? 299.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'refund_credit': refundCredit,
        'reward_coins': rewardCoins,
        'expiring_soon_amount': expiringSoonAmount,
        'next_expiry_date': nextExpiryDate?.toIso8601String(),
        'max_coin_redemption_percent': maxCoinRedemptionPercent,
        'max_coin_redemption_cap': maxCoinRedemptionCap,
        'min_order_for_coins': minOrderForCoins,
      };
}
