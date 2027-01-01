import 'package:flutter/foundation.dart';

/// Bucket inside the two-bucket wallet ledger.
enum WalletBucket {
  refundCredit,
  rewardCoin;

  String get displayLabel =>
      this == WalletBucket.refundCredit ? 'Credit' : 'Coins';

  static WalletBucket fromKey(String? raw) {
    return (raw ?? '').toLowerCase().contains('refund')
        ? WalletBucket.refundCredit
        : WalletBucket.rewardCoin;
  }
}

/// Direction / lifecycle event of an immutable ledger transaction row.
enum WalletTxType {
  credit,
  debit,
  expired,
  reversed;

  static WalletTxType fromKey(String? raw) {
    return switch ((raw ?? '').toLowerCase()) {
      'debit' => WalletTxType.debit,
      'expired' => WalletTxType.expired,
      'reversed' => WalletTxType.reversed,
      _ => WalletTxType.credit,
    };
  }
}

/// Settlement status of a ledger entry.
enum WalletTxStatus {
  pending,
  credited,
  settled,
  reversed;

  String get displayLabel => switch (this) {
        WalletTxStatus.pending => 'Pending',
        WalletTxStatus.credited => 'Credited',
        WalletTxStatus.settled => 'Settled',
        WalletTxStatus.reversed => 'Reversed',
      };

  static WalletTxStatus fromKey(String? raw) {
    return switch ((raw ?? '').toLowerCase()) {
      'pending' => WalletTxStatus.pending,
      'settled' => WalletTxStatus.settled,
      'reversed' => WalletTxStatus.reversed,
      _ => WalletTxStatus.credited,
    };
  }
}

/// Immutable ledger row representing a single wallet credit, debit, expiry, or
/// reversal event.
@immutable
class WalletTransactionModel {
  final String id;
  final String idempotencyKey;
  final WalletBucket bucket;
  final WalletTxType type;
  final WalletTxStatus status;
  final double amount;
  final String title;
  final String? subtitle;
  final String? bookingId;
  final DateTime createdAt;
  final DateTime? expiresAt;

  const WalletTransactionModel({
    required this.id,
    required this.idempotencyKey,
    required this.bucket,
    required this.type,
    required this.status,
    required this.amount,
    required this.title,
    this.subtitle,
    this.bookingId,
    required this.createdAt,
    this.expiresAt,
  });

  factory WalletTransactionModel.fromJson(Map<String, dynamic> json) {
    return WalletTransactionModel(
      id: json['id'] as String? ?? '',
      idempotencyKey: json['idempotency_key'] as String? ?? '',
      bucket: WalletBucket.fromKey(json['bucket'] as String?),
      type: WalletTxType.fromKey(json['type'] as String?),
      status: WalletTxStatus.fromKey(json['status'] as String?),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String?,
      bookingId: json['booking_id'] as String?,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
      expiresAt: json['expires_at'] != null
          ? DateTime.tryParse(json['expires_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'idempotency_key': idempotencyKey,
        'bucket': bucket.name,
        'type': type.name,
        'status': status.name,
        'amount': amount,
        'title': title,
        'subtitle': subtitle,
        'booking_id': bookingId,
        'created_at': createdAt.toIso8601String(),
        'expires_at': expiresAt?.toIso8601String(),
      };
}
