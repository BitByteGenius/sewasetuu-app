import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sewasetu/app/routes/app_routes.dart';
import 'package:sewasetu/features/wallet/wallet.dart';
import 'package:sewasetu/modules/home_services/home_screen/models/festival_theme_config.dart';
import 'package:sewasetu/modules/home_services/home_screen/widgets/services_hero_header_widget.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.reset();
  });

  tearDown(() {
    Get.reset();
  });

  group('WalletCheckoutCalculator unit tests', () {
    test('₹600 cart with ₹50 Credit + ₹200 Coins applies ₹120 Coins + ₹50 Credit = ₹430 Payable', () {
      const wallet = WalletSummaryModel(
        refundCredit: 50.0,
        rewardCoins: 200.0,
        maxCoinRedemptionPercent: 0.20,
        maxCoinRedemptionCap: 150.0,
        minOrderForCoins: 299.0,
      );

      final result = WalletCheckoutCalculator.calculate(
        orderSubtotal: 600.0,
        wallet: wallet,
        isWalletApplied: true,
      );

      expect(result.coinsUsed, 120.0);
      expect(result.creditUsed, 50.0);
      expect(result.totalSavings, 170.0);
      expect(result.netPayable, 430.0);
      expect(result.needsMoreForCoins, isFalse);
    });

    test('₹1000 cart with ₹300 Coins caps coin redemption at ₹150', () {
      const wallet = WalletSummaryModel(
        refundCredit: 0.0,
        rewardCoins: 300.0,
        maxCoinRedemptionPercent: 0.20,
        maxCoinRedemptionCap: 150.0,
        minOrderForCoins: 299.0,
      );

      final result = WalletCheckoutCalculator.calculate(
        orderSubtotal: 1000.0,
        wallet: wallet,
        isWalletApplied: true,
      );

      expect(result.coinsUsed, 150.0);
      expect(result.creditUsed, 0.0);
      expect(result.netPayable, 850.0);
    });

    test('₹200 cart below ₹299 min uses 0 Coins and reports amountNeededForCoins = 99', () {
      const wallet = WalletSummaryModel(
        refundCredit: 50.0,
        rewardCoins: 100.0,
        maxCoinRedemptionPercent: 0.20,
        maxCoinRedemptionCap: 150.0,
        minOrderForCoins: 299.0,
      );

      final result = WalletCheckoutCalculator.calculate(
        orderSubtotal: 200.0,
        wallet: wallet,
        isWalletApplied: true,
      );

      expect(result.coinsUsed, 0.0);
      expect(result.creditUsed, 50.0);
      expect(result.netPayable, 150.0);
      expect(result.needsMoreForCoins, isTrue);
      expect(result.amountNeededForCoins, 99.0);
    });

    test('toggling wallet off returns full subtotal payable with zero deduction', () {
      const wallet = WalletSummaryModel(
        refundCredit: 50.0,
        rewardCoins: 200.0,
      );

      final result = WalletCheckoutCalculator.calculate(
        orderSubtotal: 600.0,
        wallet: wallet,
        isWalletApplied: false,
      );

      expect(result.coinsUsed, 0.0);
      expect(result.creditUsed, 0.0);
      expect(result.netPayable, 600.0);
      expect(result.isWalletApplied, isFalse);
    });

    test('splitRefundPreview separates Coins from Credit/External payment', () {
      final preview = WalletCheckoutCalculator.splitRefundPreview(
        coinsUsed: 120.0,
        creditUsed: 50.0,
        externalPaid: 430.0,
      );

      expect(preview.refundToCoins, 120.0);
      expect(preview.refundToCreditOrSource, 480.0);
      expect(preview.explanation, contains('120'));
      expect(preview.explanation, contains('480'));
    });
  });

  group('Model JSON round-trip & MockWalletRepository idempotency', () {
    test('WalletSummaryModel JSON round-trip preserves fields', () {
      final original = WalletSummaryModel(
        refundCredit: 75.0,
        rewardCoins: 140.0,
        expiringSoonAmount: 40.0,
        nextExpiryDate: DateTime(2027, 2, 10),
        maxCoinRedemptionPercent: 0.25,
        maxCoinRedemptionCap: 200.0,
        minOrderForCoins: 350.0,
      );

      final decoded = WalletSummaryModel.fromJson(original.toJson());
      expect(decoded.refundCredit, 75.0);
      expect(decoded.rewardCoins, 140.0);
      expect(decoded.totalBalance, 215.0);
      expect(decoded.expiringSoonAmount, 40.0);
      expect(decoded.maxCoinRedemptionPercent, 0.25);
      expect(decoded.maxCoinRedemptionCap, 200.0);
      expect(decoded.minOrderForCoins, 350.0);
    });

    test('createCheckoutHold is idempotent and releaseCheckoutHold restores funds', () async {
      final repo = MockWalletRepository();

      final first = await repo.createCheckoutHold(
        idempotencyKey: 'checkout_BK1',
        bookingId: 'BK1',
        coinsAmount: 60.0,
        creditAmount: 20.0,
      );
      expect(first.updatedSummary.rewardCoins, 40.0);
      expect(first.updatedSummary.refundCredit, 30.0);

      // Replaying same idempotencyKey must NOT double-debit
      final replay = await repo.createCheckoutHold(
        idempotencyKey: 'checkout_BK1',
        bookingId: 'BK1',
        coinsAmount: 60.0,
        creditAmount: 20.0,
      );
      expect(replay.updatedSummary.totalBalance, 70.0);
      expect(replay.holdId, first.holdId);

      // Releasing returns both buckets
      final restored = await repo.releaseCheckoutHold(
        idempotencyKey: 'checkout_BK1',
        bookingId: 'BK1',
      );
      expect(restored.rewardCoins, 100.0);
      expect(restored.refundCredit, 50.0);
    });
  });

  group('Wallet UI screens & checkout integration (360x800)', () {
    void setPhoneViewport(WidgetTester tester) {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    testWidgets('WalletHomeScreen renders hero buckets, expiry alert, actions, and recent rows', (tester) async {
      setPhoneViewport(tester);
      await tester.pumpWidget(
        const GetMaterialApp(home: WalletHomeScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('₹150'), findsOneWidget);
      expect(find.text('Refund Credit'), findsOneWidget);
      expect(find.text('Reward Coins'), findsOneWidget);
      expect(find.text('Refer & Earn ₹100'), findsOneWidget);
      expect(find.text('How It Works'), findsOneWidget);
      expect(find.textContaining('expire in'), findsOneWidget);
      expect(find.text('Referral Reward'), findsOneWidget);
    });

    testWidgets('WalletHistoryScreen filters All, Earned, Spent, and Expired cleanly', (tester) async {
      setPhoneViewport(tester);
      await tester.pumpWidget(
        const GetMaterialApp(home: WalletHistoryScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Referral Reward'), findsOneWidget);
      expect(find.text('Used on Kitchen Cleaning'), findsOneWidget);
      expect(find.text('Reward Coins Expired'), findsOneWidget);

      await tester.tap(find.text('Earned'));
      await tester.pumpAndSettle();
      expect(find.text('Referral Reward'), findsOneWidget);
      expect(find.text('Used on Kitchen Cleaning'), findsNothing);

      await tester.tap(find.text('Spent'));
      await tester.pumpAndSettle();
      expect(find.text('Used on Kitchen Cleaning'), findsOneWidget);
      expect(find.text('Referral Reward'), findsNothing);

      await tester.ensureVisible(find.text('Expired'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Expired'));
      await tester.pumpAndSettle();
      expect(find.text('Reward Coins Expired'), findsOneWidget);
      expect(find.text('Used on Kitchen Cleaning'), findsNothing);
    });

    testWidgets('ReferEarnScreen renders code, Copy, Share on WhatsApp, and invite progress', (tester) async {
      setPhoneViewport(tester);
      await tester.pumpWidget(
        const GetMaterialApp(home: ReferEarnScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('OJI100'), findsOneWidget);
      expect(find.text('Copy'), findsOneWidget);
      expect(find.text('Share on WhatsApp'), findsOneWidget);
      expect(find.text('Rohit Verma'), findsOneWidget);
      expect(find.text('Priya Sharma'), findsOneWidget);
      expect(find.text('Aman Das'), findsOneWidget);
      expect(find.text('₹100 Credited'), findsOneWidget);
      expect(find.text('Joined'), findsWidgets);
      expect(find.text('Booked'), findsWidgets);
      expect(find.text('Completed'), findsWidgets);
    });

    testWidgets('CheckoutWalletStrip computes ₹430 payable on ₹600 cart and toggles cleanly', (tester) async {
      setPhoneViewport(tester);
      final controller = WalletController.instance;
      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: CheckoutWalletStrip(orderSubtotal: 600.0),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      controller.summary.value = const WalletSummaryModel(
        refundCredit: 50.0,
        rewardCoins: 200.0,
      );
      await tester.pumpAndSettle();

      expect(find.text('Use Wallet Balance'), findsOneWidget);
      expect(find.text('Save ₹170 (₹120 Coins + ₹50 Credit)'), findsOneWidget);
      expect(find.text('-₹120'), findsOneWidget);
      expect(find.text('-₹50'), findsOneWidget);
      expect(find.text('₹430'), findsOneWidget);

      // Toggle off -> full ₹600 payable
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(find.text('₹600'), findsNWidgets(2));
      expect(find.text('-₹120'), findsNothing);
    });

    testWidgets('CheckoutWalletStrip shows min-order nudge on ₹200 cart', (tester) async {
      setPhoneViewport(tester);
      final controller = WalletController.instance;
      controller.summary.value = const WalletSummaryModel(
        refundCredit: 50.0,
        rewardCoins: 100.0,
      );

      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: CheckoutWalletStrip(orderSubtotal: 200.0),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Add ₹99 more to unlock Reward Coins'),
        findsOneWidget,
      );
    });

    testWidgets('Home top-right Wallet pill displays ₹150 and opens /wallet', (tester) async {
      setPhoneViewport(tester);
      await tester.pumpWidget(
        GetMaterialApp(
          getPages: [
            GetPage(
              name: AppRoutes.wallet,
              page: () => const WalletHomeScreen(),
            ),
          ],
          home: Scaffold(
            body: ServicesHeroLocationBar(
              festivalTheme: SeasonalThemeProvider.resolve(
                overrideThemeId: FestivalThemeIds.defaultTheme,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('₹150'), findsOneWidget);
      await tester.tap(find.text('₹150'));
      await tester.pumpAndSettle();
      expect(find.text('Total Available Balance'), findsOneWidget);
    });
  });
}
