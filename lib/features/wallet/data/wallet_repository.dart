import '../models/referral_summary_model.dart';
import '../models/wallet_summary_model.dart';
import '../models/wallet_transaction_model.dart';

/// Filter categories for the immutable wallet transaction ledger.
enum WalletLedgerFilter {
  all,
  earned,
  spent,
  expired;

  String get displayLabel => switch (this) {
        WalletLedgerFilter.all => 'All',
        WalletLedgerFilter.earned => 'Earned',
        WalletLedgerFilter.spent => 'Spent',
        WalletLedgerFilter.expired => 'Expired',
      };
}

/// Result returned by a checkout hold reservation (`POST /api/v1/wallet/hold`).
class WalletHoldResult {
  final String holdId;
  final String idempotencyKey;
  final double coinsHeld;
  final double creditHeld;
  final WalletSummaryModel updatedSummary;

  const WalletHoldResult({
    required this.holdId,
    required this.idempotencyKey,
    required this.coinsHeld,
    required this.creditHeld,
    required this.updatedSummary,
  });
}

/// Production REST contract for the Closed-Loop Wallet & Rewards system.
///
/// Expected backend endpoints:
/// - `GET  /api/v1/wallet/summary`                    -> [fetchWalletSummary]
/// - `GET  /api/v1/wallet/transactions?filter=&page=` -> [fetchTransactions]
/// - `GET  /api/v1/referrals/summary`                 -> [fetchReferralSummary]
/// - `POST /api/v1/wallet/hold`                       -> [createCheckoutHold]
/// - `POST /api/v1/wallet/release-hold`               -> [releaseCheckoutHold]
abstract class WalletRepository {
  /// `GET /api/v1/wallet/summary`
  Future<WalletSummaryModel> fetchWalletSummary();

  /// `GET /api/v1/wallet/transactions?filter=&page=`
  Future<List<WalletTransactionModel>> fetchTransactions({
    WalletLedgerFilter filter = WalletLedgerFilter.all,
    int page = 1,
  });

  /// `GET /api/v1/referrals/summary`
  Future<ReferralSummaryModel> fetchReferralSummary();

  /// `POST /api/v1/wallet/hold`
  /// Reserves wallet funds atomically using [idempotencyKey] to prevent double debits.
  Future<WalletHoldResult> createCheckoutHold({
    required String idempotencyKey,
    required String bookingId,
    required double coinsAmount,
    required double creditAmount,
  });

  /// `POST /api/v1/wallet/release-hold`
  /// Releases a previously held reservation (e.g., cancelled or failed payment).
  Future<WalletSummaryModel> releaseCheckoutHold({
    required String idempotencyKey,
    required String bookingId,
  });
}
