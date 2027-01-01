import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sewasetu/app/config/app_config.dart';
import 'package:sewasetu/app/config/app_modules_config.dart';
import 'package:sewasetu/app/config/environment.dart';
import 'package:sewasetu/core/constants/api_constants.dart';
import 'package:sewasetu/core/constants/app_constants.dart';
import 'package:sewasetu/modules/home/bindings/home_binding.dart';
import 'package:sewasetu/modules/home/controllers/home_controller.dart';
import 'package:sewasetu/modules/home/screens/home_screen.dart';
import 'package:sewasetu/modules/home/widgets/home_location_header_widget.dart';
import 'package:sewasetu/modules/home/widgets/home_service_switcher_widget.dart';
import 'package:sewasetu/modules/home/widgets/service_tab.dart';
import 'package:sewasetu/modules/home_services/home_screen/controllers/festival_theme_controller.dart';
import 'package:sewasetu/modules/home_services/home_screen/controllers/instant_services_navigation_controller.dart';
import 'package:sewasetu/modules/home_services/home_screen/models/festival_theme_config.dart';
import 'package:sewasetu/modules/home_services/home_screen/widgets/festival_hero_animation_layer.dart';
import 'package:sewasetu/modules/home_services/home_screen/widgets/festival_theme_switcher_card.dart';
import 'package:sewasetu/modules/home_services/home_screen/widgets/services_bento_grid_widget.dart';
import 'package:sewasetu/modules/home_services/home_screen/widgets/services_header_categories_widget.dart';
import 'package:sewasetu/modules/home_services/home_screen/widgets/services_hero_header_widget.dart';
import 'package:sewasetu/shared/widgets/app_floating_nav_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    Get.reset();
    SharedPreferences.setMockInitialValues({});
    AppConfig.initialize(
      appName: AppConstants.appName,
      apiBaseUrl: ApiConstants.baseUrl,
      environment: Environment.dev,
      enableLogging: false,
    );
  });

  tearDown(() {
    Get.reset();
  });

  test('AppModulesConfig defaults to Services-only mode', () {
    expect(AppModulesConfig.enableMultiCategoryTabs, isFalse);
    expect(AppModulesConfig.enableServices, isTrue);
    expect(AppModulesConfig.enableStays, isFalse);
    expect(AppModulesConfig.enableShop, isFalse);
    expect(AppModulesConfig.enableRental, isFalse);
    expect(AppModulesConfig.enableTrips, isFalse);
    expect(AppModulesConfig.shouldShowMultiCategoryTabs, isFalse);
    expect(AppModulesConfig.isServicesOnlyMode, isTrue);
    expect(HomeController.resolveDefaultService(), HomeService.instantServices);
  });

  test('SeasonalThemeProvider exposes all 18 Pan-India presets with crisp white-text contrast', () {
    final themes = SeasonalThemeProvider.parseThemes();
    expect(themes.length, 18);
    for (final theme in themes) {
      expect(
        theme.usesDarkTextOnLight,
        isFalse,
        reason: 'Theme "${theme.id}" should keep crisp white text contrast.',
      );
    }

    expect(
      SeasonalThemeProvider.resolve(now: DateTime(2027, 1, 1)).id,
      FestivalThemeIds.newYear,
    );
    expect(
      SeasonalThemeProvider.resolve(now: DateTime(2027, 1, 14)).id,
      FestivalThemeIds.makarSankranti,
    );
    expect(
      SeasonalThemeProvider.resolve(now: DateTime(2027, 1, 26)).id,
      FestivalThemeIds.republicDay,
    );
    expect(
      SeasonalThemeProvider.resolve(now: DateTime(2027, 2, 11)).id,
      FestivalThemeIds.saraswatiPuja,
    );
    expect(
      SeasonalThemeProvider.resolve(now: DateTime(2027, 3, 10)).id,
      FestivalThemeIds.eid,
    );
    expect(
      SeasonalThemeProvider.resolve(now: DateTime(2027, 3, 22)).id,
      FestivalThemeIds.holi,
    );
    expect(
      SeasonalThemeProvider.resolve(now: DateTime(2027, 4, 14)).id,
      FestivalThemeIds.bihu,
    );
    expect(
      SeasonalThemeProvider.resolve(now: DateTime(2027, 7, 25)).id,
      FestivalThemeIds.sawan,
    );
    expect(
      SeasonalThemeProvider.resolve(now: DateTime(2027, 8, 15)).id,
      FestivalThemeIds.independenceDay,
    );
    expect(
      SeasonalThemeProvider.resolve(now: DateTime(2027, 8, 18)).id,
      FestivalThemeIds.rakshaBandhan,
    );
    expect(
      SeasonalThemeProvider.resolve(now: DateTime(2027, 8, 25)).id,
      FestivalThemeIds.janmashtami,
    );
    expect(
      SeasonalThemeProvider.resolve(now: DateTime(2027, 9, 6)).id,
      FestivalThemeIds.ganeshChaturthi,
    );
    expect(
      SeasonalThemeProvider.resolve(now: DateTime(2027, 10, 8)).id,
      FestivalThemeIds.durgaPuja,
    );
    expect(
      SeasonalThemeProvider.resolve(now: DateTime(2027, 10, 14)).id,
      FestivalThemeIds.dussehra,
    );
    expect(
      SeasonalThemeProvider.resolve(now: DateTime(2027, 10, 28)).id,
      FestivalThemeIds.diwali,
    );
    expect(
      SeasonalThemeProvider.resolve(now: DateTime(2027, 11, 8)).id,
      FestivalThemeIds.chhathPuja,
    );
    expect(
      SeasonalThemeProvider.resolve(now: DateTime(2027, 12, 24)).id,
      FestivalThemeIds.christmas,
    );
    expect(
      SeasonalThemeProvider.resolve(now: DateTime(2028, 6, 15)).id,
      FestivalThemeIds.defaultTheme,
    );
  });

  testWidgets(
    '360px small screen renders all 5 Bento cards inside hero, 4x2 Our Services above nav, and live Account theme switcher',
    (tester) async {
      tester.view.physicalSize = const Size(360 * 3, 800 * 3);
      tester.view.devicePixelRatio = 3.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      HomeBinding().dependencies();

      await tester.pumpWidget(
        const GetMaterialApp(
          home: HomeScreen(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // No multi-category tabs or old sticky location header
      expect(find.byType(HomeServiceSwitcherWidget), findsNothing);
      expect(find.byType(ServiceTab), findsNothing);
      expect(find.byType(HomeLocationHeaderWidget), findsNothing);

      // Top scrollable Location row has green dot, frosted Wallet pill, compact circular bell, zero profile icon
      final locationBarFinder = find.byType(ServicesHeroLocationBar);
      expect(locationBarFinder, findsOneWidget);
      expect(
        find.descendant(
          of: locationBarFinder,
          matching: find.byIcon(Icons.person_outline_rounded),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: locationBarFinder,
          matching: find.byIcon(Icons.monetization_on_rounded),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: locationBarFinder,
          matching: find.text('₹150'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: locationBarFinder,
          matching: find.byIcon(Icons.notifications_none_rounded),
        ),
        findsOneWidget,
      );

      // Pinned Search Bar (with Mic) + frosted Cart button in SliverPersistentHeader
      final pinnedHeaderFinder = find.byType(SliverPersistentHeader);
      expect(pinnedHeaderFinder, findsOneWidget);
      expect(find.byIcon(Icons.mic_rounded), findsOneWidget);
      expect(find.byIcon(Icons.shopping_cart_outlined), findsOneWidget);

      // All 5 Bento cards sit completely INSIDE ServicesHeroHeaderWidget
      final heroFinder = find.byType(ServicesHeroHeaderWidget);
      final bentoFinder = find.byType(ServicesBentoGridWidget);
      expect(heroFinder, findsOneWidget);
      expect(bentoFinder, findsOneWidget);
      final heroRect = tester.getRect(heroFinder);
      final bentoRect = tester.getRect(bentoFinder);
      expect(bentoRect.bottom <= heroRect.bottom, isTrue);

      expect(
        find.descendant(
          of: heroFinder,
          matching: find.byType(FestivalAmbientLayer),
        ),
        findsOneWidget,
      );

      // Scroll down to verify pinned Search+Cart stays visible without jump/error
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -180));
      await tester.pump();
      expect(find.byIcon(Icons.mic_rounded), findsOneWidget);
      expect(find.byIcon(Icons.shopping_cart_outlined), findsOneWidget);

      // Scroll back to top and confirm BOTH rows + ALL 8 Our Services labels sit above bottom nav
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 180));
      await tester.pump();

      // Our Services 4x2 Grid visible above floating bottom nav bar
      final gridFinder = find.byType(ServicesHeaderCategoriesWidget);
      final navFinder = find.byType(AppFloatingNavBar);
      expect(gridFinder, findsOneWidget);
      expect(navFinder, findsOneWidget);
      final gridRect = tester.getRect(gridFinder);
      final navRect = tester.getRect(navFinder);
      expect(gridRect.bottom <= navRect.top + 8, isTrue);

      expect(find.descendant(of: gridFinder, matching: find.text('Washroom\nCleaning')), findsOneWidget);
      expect(find.descendant(of: gridFinder, matching: find.text('Tank\nCleaning')), findsOneWidget);
      expect(find.descendant(of: gridFinder, matching: find.text('Kitchen\nCleaning')), findsOneWidget);
      expect(find.descendant(of: gridFinder, matching: find.text('Sofa\nCleaning')), findsOneWidget);
      expect(find.descendant(of: gridFinder, matching: find.text('Pest\nControl')), findsOneWidget);
      expect(find.descendant(of: gridFinder, matching: find.text('AC\nService')), findsOneWidget);
      expect(find.descendant(of: gridFinder, matching: find.text('Plumbing')), findsOneWidget);
      expect(find.descendant(of: gridFinder, matching: find.text('Car\nWash')), findsOneWidget);

      // Switch to Account tab (slot 4) and verify 18-theme picker
      final navCtrl = Get.find<InstantServicesNavigationController>();
      navCtrl.toAccount();
      await tester.pump();
      expect(navCtrl.selectedIndex.value, 3);
      expect(find.byType(FestivalThemeSwitcherCard), findsOneWidget);
      expect(find.text('All (18)'), findsOneWidget);

      final themeCtrl = FestivalThemeController.instance;
      themeCtrl.selectThemeById(FestivalThemeIds.chhathPuja);
      await tester.pump();
      expect(themeCtrl.activeTheme.value.id, FestivalThemeIds.chhathPuja);

      // Verify bottom nav accent dynamically synced to Chhath Puja accent (#C2410C)
      final navWidget = tester.widget<AppFloatingNavBar>(navFinder);
      expect(navWidget.accentColor, const Color(0xFFC2410C));

      // Switch back to Home and confirm dynamic Bento copy updated live
      navCtrl.toHome();
      await tester.pump();
      expect(find.text('Chhath Puja'), findsOneWidget);
      expect(find.text('Chhath\nDeep Clean'), findsOneWidget);

      // Cycle EVERY SINGLE one of the 18 themes to verify zero exceptions/overflows
      for (final theme in SeasonalThemeProvider.parseThemes()) {
        themeCtrl.selectThemeById(theme.id);
        await tester.pump();
        expect(themeCtrl.activeTheme.value.id, theme.id);
      }

      // Verify live custom Default theme editing
      themeCtrl.selectThemeById(FestivalThemeIds.defaultTheme);
      await tester.pump();
      themeCtrl.updateCustomDefaultTheme(
        title: 'My Custom Brand',
        tagline: 'Fresh services every day',
      );
      await tester.pump();
      expect(find.text('My Custom Brand'), findsOneWidget);
      expect(find.text('Fresh services every day'), findsOneWidget);

      themeCtrl.selectThemeById(FestivalThemeIds.newYear);
      await tester.pump();
      expect(themeCtrl.activeTheme.value.id, FestivalThemeIds.newYear);

      // Back button safety check from non-Home tab
      navCtrl.toAccount();
      await tester.pump();
      final popScope = tester.widget<PopScope>(
        find.byWidgetPredicate((widget) => widget is PopScope),
      );
      expect(popScope.canPop, isFalse);

      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(navCtrl.selectedIndex.value, 0);

      // Drain timers
      await tester.pump(const Duration(seconds: 1));
    },
  );
}
