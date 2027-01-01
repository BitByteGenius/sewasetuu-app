import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../data/mock_wallet_repository.dart';
import '../data/wallet_repository.dart';
import '../models/referral_summary_model.dart';
import '../models/wallet_checkout_calculator.dart';
import '../models/wallet_summary_model.dart';
import '../models/wallet_transaction_model.dart';

/// Global reactive controller powering the top-right Home Wallet pill,
/// `/wallet`, `/wallet/history`, `/refer`, and Checkout redemption strip.
class WalletController extends GetxController {
  final WalletRepository _repository;

  WalletController({WalletRepository? repository})
      // TODO: Swap MockWalletRepository with ApiWalletRepository
      : _repository = repository ?? MockWalletRepository();

  static WalletController get instance {
    if (Get.isRegistered<WalletController>()) {
      return Get.find<WalletController>();
    }
    return Get.put(WalletController(), permanent: true);
  }

  final Rx<WalletSummaryModel> summary = const WalletSummaryModel(
    refundCredit: 50.0,
    rewardCoins: 100.0,
  ).obs;

  final RxList<WalletTransactionModel> transactions =
      <WalletTransactionModel>[].obs;
  final Rx<WalletLedgerFilter> activeFilter = WalletLedgerFilter.all.obs;
  final Rxn<ReferralSummaryModel> referralSummary = Rxn<ReferralSummaryModel>();
  final RxBool isLoading = false.obs;
  final RxBool isWalletAppliedAtCheckout = true.obs;

  double get totalBalance => summary.value.totalBalance;

  @override
  void onInit() {
    super.onInit();
    refreshAll();
  }

  Future<void> refreshAll() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _repository.fetchWalletSummary(),
        _repository.fetchTransactions(filter: activeFilter.value),
        _repository.fetchReferralSummary(),
      ]);
      summary.value = results[0] as WalletSummaryModel;
      transactions.assignAll(results[1] as List<WalletTransactionModel>);
      referralSummary.value = results[2] as ReferralSummaryModel;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> setLedgerFilter(WalletLedgerFilter filter) async {
    activeFilter.value = filter;
    final rows = await _repository.fetchTransactions(filter: filter);
    transactions.assignAll(rows);
  }

  void toggleCheckoutWallet(bool value) {
    isWalletAppliedAtCheckout.value = value;
  }

  /// Calculates live checkout breakdown using the two-bucket engine.
  WalletCheckoutResult calculateCheckout(double orderSubtotal) {
    return WalletCheckoutCalculator.calculate(
      orderSubtotal: orderSubtotal,
      wallet: summary.value,
      isWalletApplied: isWalletAppliedAtCheckout.value,
    );
  }

  /// Reserves wallet balance atomically on booking confirmation with an
  /// idempotency key (`checkout_${bookingId}`) and refreshes reactive state.
  Future<WalletHoldResult?> applyCheckoutHold({
    required String bookingId,
    required double orderSubtotal,
  }) async {
    final calc = calculateCheckout(orderSubtotal);
    if (!calc.isWalletApplied || !calc.hasAnySavings) return null;

    final hold = await _repository.createCheckoutHold(
      idempotencyKey: 'checkout_$bookingId',
      bookingId: bookingId,
      coinsAmount: calc.coinsUsed,
      creditAmount: calc.creditUsed,
    );

    summary.value = hold.updatedSummary;
    final refreshed =
        await _repository.fetchTransactions(filter: activeFilter.value);
    transactions.assignAll(refreshed);
    return hold;
  }

  Future<void> copyReferralCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    Get.snackbar(
      'Code Copied',
      'Referral code "$code" copied! Share it to earn ₹100.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF0F766E),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
    );
  }

  Future<void> shareReferralInvite(ReferralSummaryModel referral) async {
    final message =
        'Join me on Oji One for trusted home services! Use my code ${referral.referralCode} to get ₹${referral.rewardPerReferral.toStringAsFixed(0)} off your first booking: ${referral.shareUrl}';
    // TODO: Wire share_plus / url_launcher for direct WhatsApp intent
    await Clipboard.setData(ClipboardData(text: message));
    Get.snackbar(
      'Invite Ready for WhatsApp',
      'Pre-filled invite message copied — paste it in WhatsApp to share!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF15803D),
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
    );
  }
}
