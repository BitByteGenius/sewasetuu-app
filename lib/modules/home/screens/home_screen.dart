import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sewasetu/app/config/app_modules_config.dart';
import 'package:sewasetu/app/theme/app_colors.dart';
import 'package:sewasetu/modules/home/bindings/home_binding.dart';
import 'package:sewasetu/modules/home/controllers/home_controller.dart';
import 'package:sewasetu/modules/home/widgets/home_location_header_widget.dart';
import 'package:sewasetu/modules/home/widgets/service_tab.dart';
import 'package:sewasetu/modules/rental/screens/rentals_screen.dart';
import 'package:sewasetu/modules/home_services/home_screen/screens/instant_services_screen.dart';
import 'package:sewasetu/modules/shop/screens/shop_screen.dart';
import 'package:sewasetu/modules/stay/screens/stay_screen.dart';
import 'package:sewasetu/modules/trips/screens/trips_screen.dart';

/// Main Marketplace Home Page.
///
/// Controlled by [AppModulesConfig]:
/// - **Services-only mode** (default): Hides the top multi-category switcher
///   completely (zero layout space) and loads the dedicated Services Home UI
///   directly as the landing screen.
/// - **Multi-category mode**: Flip `AppModulesConfig.enableMultiCategoryTabs`
///   and the desired vertical flags (`enableStays`, `enableShop`, `enableRental`,
///   `enableTrips`) to `true` to restore the sticky Location Header, multi-tab
///   switcher, and `IndexedStack` with zero code rewrites.
class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  HomeController get controller {
    if (!Get.isRegistered<HomeController>()) {
      HomeBinding().dependencies();
    }
    return super.controller;
  }

  @override
  Widget build(BuildContext context) {
    // -------------------------------------------------------------------------
    // Single-Vertical Dedicated Mode (Default: Services only)
    // Flip AppModulesConfig.enableMultiCategoryTabs to `true` (and enable other
    // verticals) in `lib/app/config/app_modules_config.dart` to restore the
    // multi-category switcher below.
    // -------------------------------------------------------------------------
    if (!AppModulesConfig.shouldShowMultiCategoryTabs) {
      return Obx(() {
        final isMainFeed = controller.isMainFeedActive;
        return PopScope(
          canPop: isMainFeed,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            controller.moveToFirstTab();
          },
          child: _buildSingleActiveVertical(),
        );
      });
    }

    // -------------------------------------------------------------------------
    // Multi-Category Mode (Preserved intact for future re-enablement)
    // -------------------------------------------------------------------------
    return Obx(() {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final isMainFeed = controller.isMainFeedActive;
      final activeService = controller.selectedService.value;
      final themeColor = activeService.themeColor(isDark);

      return PopScope(
        canPop: isMainFeed,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          controller.moveToFirstTab();
        },
        child: Scaffold(
          backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
          body: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
              statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
            ),
            child: Column(
              children: [
                // 1. Sticky Location Header - slot 0 is never shifted, avoiding child re-indexing
                isMainFeed
                    ? _buildStickyLocationHeader(themeColor)
                    : const SizedBox.shrink(),

                // 2. Main Content (Service Switcher, Search Bar, and Service Stack)
                Expanded(
                  key: const ValueKey('home_main_expanded'),
                  child: NestedScrollView(
                    key: const ValueKey('home_nested_scroll_view'),
                    headerSliverBuilder: (context, innerBoxIsScrolled) {
                      if (!isMainFeed) {
                        return const [];
                      }
                      return const [
                        SliverToBoxAdapter(
                          child: ServiceTab(),
                        ),
                      ];
                    },
                    body: MediaQuery.removePadding(
                      context: context,
                      removeTop: isMainFeed,
                      child: _buildServiceStack(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  /// Resolves the single active module when multi-category tabs are disabled.
  Widget _buildSingleActiveVertical() {
    switch (HomeController.resolveDefaultService()) {
      case HomeService.instantServices:
        return const InstantServicesScreen();
      case HomeService.stay:
        return const StayScreen();
      case HomeService.shop:
        return const ShopScreen();
      case HomeService.rental:
        return const RentalScreen();
      case HomeService.trips:
        return const TripsScreen();
    }
  }

  Widget _buildStickyLocationHeader(Color themeColor) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeInOut,
      color: themeColor,
      child: const SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.only(top: 4, bottom: 2),
          child: HomeLocationHeaderWidget(),
        ),
      ),
    );
  }

  Widget _buildServiceStack() {
    return RepaintBoundary(
      child: Obx(() {
        return IndexedStack(
          key: const ValueKey('service_stack_indexed'),
          index: controller.selectedService.value.index,
          children: const [
            StayScreen(),
            InstantServicesScreen(),
            ShopScreen(),
            RentalScreen(),
            TripsScreen(),
          ],
        );
      }),
    );
  }
}

typedef HomePage = HomeScreen;
