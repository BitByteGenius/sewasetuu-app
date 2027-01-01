import 'dart:math' as math;
import '../models/referral_summary_model.dart';
import '../models/wallet_summary_model.dart';
import '../models/wallet_transaction_model.dart';
import 'wallet_repository.dart';

/// In-memory mock implementation of [WalletRepository] with realistic seed
/// data matching the production immutable-ledger API contract.
///
/// Pre-populated with:
/// - `₹50 Refund Credit` (never expires)
/// - `₹100 Reward Coins` (`₹50` expiring in 5 days)
/// - Sample ledger entries across Earned, Spent, and Expired
/// - Sample referral invites across Joined, Booked, and Completed
class MockWalletRepository implements WalletRepository {
  WalletSummaryModel _summary;
  final List<WalletTransactionModel> _ledger;
  final Map<String, WalletHoldResult> _holdsByIdempotencyKey = {};

  MockWalletRepository()
      : _summary = WalletSummaryModel(
          refundCredit: 50.0,
          rewardCoins: 100.0,
          expiringSoonAmount: 50.0,
          nextExpiryDate: DateTime.now().add(const Duration(days: 5)),
          maxCoinRedemptionPercent: 0.20,
          maxCoinRedemptionCap: 150.0,
          minOrderForCoins: 299.0,
        ),
        _ledger = [
          WalletTransactionModel(
            id: 'tx_105',
            idempotencyKey: 'ref_bonus_rohit',
            bucket: WalletBucket.rewardCoin,
            type: WalletTxType.credit,
            status: WalletTxStatus.credited,
            amount: 100.0,
            title: 'Referral Reward',
            subtitle: 'Rohit completed his first booking',
            createdAt: DateTime.now().subtract(const Duration(hours: 6)),
            expiresAt: DateTime.now().add(const Duration(days: 60)),
          ),
          WalletTransactionModel(
            id: 'tx_104',
            idempotencyKey: 'refund_bk_8821',
            bucket: WalletBucket.refundCredit,
            type: WalletTxType.credit,
            status: WalletTxStatus.credited,
            amount: 50.0,
            title: 'Partial Refund Credit',
            subtitle: 'Never expires • 100% usable',
            bookingId: 'BK-8821',
            createdAt: DateTime.now().subtract(const Duration(days: 2)),
          ),
          WalletTransactionModel(
            id: 'tx_103',
            idempotencyKey: 'checkout_BK-8710',
            bucket: WalletBucket.rewardCoin,
            type: WalletTxType.debit,
            status: WalletTxStatus.settled,
            amount: 75.0,
            title: 'Used on Kitchen Cleaning',
            subtitle: 'Reward Coins applied at checkout',
            bookingId: 'BK-8710',
            createdAt: DateTime.now().subtract(const Duration(days: 6)),
          ),
          WalletTransactionModel(
            id: 'tx_102',
            idempotencyKey: 'cashback_BK-8594',
            bucket: WalletBucket.rewardCoin,
            type: WalletTxType.credit,
            status: WalletTxStatus.pending,
            amount: 50.0,
            title: 'Festive Cashback Coins',
            subtitle: 'Expiring in 5 days',
            bookingId: 'BK-8594',
            createdAt: DateTime.now().subtract(const Duration(days: 10)),
            expiresAt: DateTime.now().add(const Duration(days: 5)),
          ),
          WalletTransactionModel(
            id: 'tx_101',
            idempotencyKey: 'expiry_nov_2026',
            bucket: WalletBucket.rewardCoin,
            type: WalletTxType.expired,
            status: WalletTxStatus.settled,
            amount: 30.0,
            title: 'Reward Coins Expired',
            subtitle: 'Unused promotional coins',
            createdAt: DateTime.now().subtract(const Duration(days: 22)),
          ),
        ];

  @override
  Future<WalletSummaryModel> fetchWalletSummary() async {
    return _summary;
  }

  @override
  Future<List<WalletTransactionModel>> fetchTransactions({
    WalletLedgerFilter filter = WalletLedgerFilter.all,
    int page = 1,
  }) async {
    return _ledger.where((tx) {
      return switch (filter) {
        WalletLedgerFilter.all => true,
        WalletLedgerFilter.earned => tx.type == WalletTxType.credit,
        WalletLedgerFilter.spent => tx.type == WalletTxType.debit,
        WalletLedgerFilter.expired => tx.type == WalletTxType.expired,
      };
    }).toList();
  }

  @override
  Future<ReferralSummaryModel> fetchReferralSummary() async {
    return ReferralSummaryModel(
      referralCode: 'OJI100',
      shareUrl: 'https://ojione.app/r/OJI100',
      rewardPerReferral: 100.0,
      totalEarned: 200.0,
      invites: [
        ReferralInviteModel(
          friendName: 'Rohit Verma',
          status: ReferralStatus.completed,
          rewardAmount: 100.0,
          updatedAt: DateTime.now().subtract(const Duration(hours: 6)),
        ),
        ReferralInviteModel(
          friendName: 'Priya Sharma',
          status: ReferralStatus.booked,
          rewardAmount: 100.0,
          updatedAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
        ReferralInviteModel(
          friendName: 'Aman Das',
          status: ReferralStatus.joined,
          rewardAmount: 100.0,
          updatedAt: DateTime.now().subtract(const Duration(days: 3)),
        ),
      ],
    );
  }

  @override
  Future<WalletHoldResult> createCheckoutHold({
    required String idempotencyKey,
    required String bookingId,
    required double coinsAmount,
    required double creditAmount,
  }) async {
    // Idempotency check: return existing hold if same key is replayed
    if (_holdsByIdempotencyKey.containsKey(idempotencyKey)) {
      return _holdsByIdempotencyKey[idempotencyKey]!;
    }

    final actualCoins = math.min(_summary.rewardCoins, math.max(0.0, coinsAmount));
    final actualCredit = math.min(_summary.refundCredit, math.max(0.0, creditAmount));

    final remainingCoins = math.max(0.0, _summary.rewardCoins - actualCoins);
    final remainingCredit = math.max(0.0, _summary.refundCredit - actualCredit);
    final remainingExpiring =
        math.max(0.0, _summary.expiringSoonAmount - actualCoins);

    _summary = _summary.copyWith(
      rewardCoins: remainingCoins,
      refundCredit: remainingCredit,
      expiringSoonAmount: remainingExpiring,
    );

    if (actualCoins > 0) {
      _ledger.insert(
        0,
        WalletTransactionModel(
          id: 'tx_hold_c_${DateTime.now().millisecondsSinceEpoch}',
          idempotencyKey: '${idempotencyKey}_coins',
          bucket: WalletBucket.rewardCoin,
          type: WalletTxType.debit,
          status: WalletTxStatus.settled,
          amount: actualCoins,
          title: 'Used on Booking',
          subtitle: 'Reward Coins redeemed',
          bookingId: bookingId,
          createdAt: DateTime.now(),
        ),
      );
    }

    if (actualCredit > 0) {
      _ledger.insert(
        0,
        WalletTransactionModel(
          id: 'tx_hold_r_${DateTime.now().millisecondsSinceEpoch}',
          idempotencyKey: '${idempotencyKey}_credit',
          bucket: WalletBucket.refundCredit,
          type: WalletTxType.debit,
          status: WalletTxStatus.settled,
          amount: actualCredit,
          title: 'Used on Booking',
          subtitle: 'Refund Credit redeemed',
          bookingId: bookingId,
          createdAt: DateTime.now(),
        ),
      );
    }

    final result = WalletHoldResult(
      holdId: 'hold_$bookingId',
      idempotencyKey: idempotencyKey,
      coinsHeld: actualCoins,
      creditHeld: actualCredit,
      updatedSummary: _summary,
    );
    _holdsByIdempotencyKey[idempotencyKey] = result;
    return result;
  }

  @override
  Future<WalletSummaryModel> releaseCheckoutHold({
    required String idempotencyKey,
    required String bookingId,
  }) async {
    final hold = _holdsByIdempotencyKey.remove(idempotencyKey);
    if (hold == null) return _summary;

    _summary = _summary.copyWith(
      rewardCoins: _summary.rewardCoins + hold.coinsHeld,
      refundCredit: _summary.refundCredit + hold.creditHeld,
    );

    if (hold.coinsHeld > 0 || hold.creditHeld > 0) {
      _ledger.insert(
        0,
        WalletTransactionModel(
          id: 'tx_rev_${DateTime.now().millisecondsSinceEpoch}',
          idempotencyKey: '${idempotencyKey}_release',
          bucket: hold.creditHeld > 0
              ? WalletBucket.refundCredit
              : WalletBucket.rewardCoin,
          type: WalletTxType.reversed,
          status: WalletTxStatus.reversed,
          amount: hold.coinsHeld + hold.creditHeld,
          title: 'Hold Released',
          subtitle: 'Returned to original bucket',
          bookingId: bookingId,
          createdAt: DateTime.now(),
        ),
      );
    }

    return _summary;
  }
}
