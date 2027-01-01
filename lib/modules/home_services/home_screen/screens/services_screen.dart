import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sewasetu/app/config/app_modules_config.dart';
import 'package:sewasetu/app/routes/app_routes.dart';
import 'package:sewasetu/app/theme/app_colors.dart';
import 'package:sewasetu/app/theme/app_spacing.dart';
import 'package:sewasetu/shared/enums/view_state.dart';
import 'package:sewasetu/shared/widgets/app_skeleton.dart';

import '../controllers/festival_theme_controller.dart';
import '../controllers/instant_services_navigation_controller.dart';
import '../controllers/services_controller.dart';
import '../widgets/services_bento_grid_widget.dart';
import '../widgets/services_circular_subcategories_widget.dart';
import '../widgets/services_customer_reviews_widget.dart';
import '../widgets/services_faq_widget.dart';
import '../widgets/services_header_categories_widget.dart';
import '../widgets/services_hero_header_widget.dart';
import '../widgets/services_offers_carousel_widget.dart';
import '../widgets/services_popular_grid_widget.dart';
import '../widgets/services_quick_search_sheet.dart';
import '../widgets/services_relocation_widget.dart';
import '../widgets/services_spotlight_card_widget.dart';
import '../widgets/services_vip_savings_widget.dart';

/// Dedicated Services Home Screen with dynamic Festival Theme Engine,
/// 5-card asymmetric Bento Grid wrapped inside the hero gradient, rich
/// illustrated 4x2 "Our Services" grid, and granular reactive rebuilds.
class ServicesScreen extends StatelessWidget {
  final bool? showHeroLocationAndSearch;

  const ServicesScreen({
    super.key,
    this.showHeroLocationAndSearch,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final controller = Get.isRegistered<ServicesController>()
        ? Get.find<ServicesController>()
        : Get.put(ServicesController());
    final themeCtrl = FestivalThemeController.instance;

    final includeLocationAndSearch = showHeroLocationAndSearch ??
        !AppModulesConfig.shouldShowMultiCategoryTabs;
    final bottomPadding = MediaQuery.of(context).padding.bottom + 100;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: Obx(() {
        if (controller.state.value == ViewState.loading &&
            controller.headerCategories.isEmpty) {
          return _buildLoadingSkeleton(includeLocationAndSearch);
        }

        return RefreshIndicator(
          onRefresh: controller.refreshServices,
          color: isDark ? AppColors.primaryLight : AppColors.primary,
          edgeOffset: includeLocationAndSearch ? 48 : 0,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: EdgeInsets.only(bottom: bottomPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Dynamic Festival Hero + Voice Search + 5-Card Bento Grid
                // Granular Obx: rebuilds only hero & status style on theme change
                Obx(() {
                  final festivalTheme = themeCtrl.activeTheme.value;
                  final useDarkIcons = includeLocationAndSearch &&
                      !isDark &&
                      festivalTheme.usesDarkTextOnLight;

                  return AnnotatedRegion<SystemUiOverlayStyle>(
                    value: includeLocationAndSearch
                        ? SystemUiOverlayStyle(
                            statusBarColor: Colors.transparent,
                            statusBarIconBrightness: useDarkIcons
                                ? Brightness.dark
                                : Brightness.light,
                            statusBarBrightness: useDarkIcons
                                ? Brightness.light
                                : Brightness.dark,
                          )
                        : SystemUiOverlayStyle(
                            statusBarColor: Colors.transparent,
                            statusBarIconBrightness:
                                isDark ? Brightness.light : Brightness.dark,
                            statusBarBrightness:
                                isDark ? Brightness.dark : Brightness.light,
                          ),
                    child: ServicesHeroHeaderWidget(
                      festivalTheme: festivalTheme,
                      showLocationAndSearch: includeLocationAndSearch,
                      onSearchTap: () => ServicesQuickSearchSheet.show(
                        context,
                        categories: controller.headerCategories.toList(),
                        popularServices: controller.popularServices.toList(),
                        onCategoryTap: (cat) =>
                            controller.onCategorySelected(cat, context),
                        onPopularTap: (item) =>
                            controller.onBookService(item.title, context),
                      ),
                      onVoiceSearchTap: controller.onVoiceSearchTap,
                      onBentoTap: (item) =>
                          _handleBentoTap(item, controller, context),
                    ),
                  );
                }),

                const SizedBox(height: 16),

                // 2. "Our Services" 4x2 Illustrated Grid (accent syncs live with theme)
                Obx(() {
                  final festivalTheme = themeCtrl.activeTheme.value;
                  final accentColor = isDark
                      ? Color.lerp(festivalTheme.accentColor, Colors.white, 0.30)!
                      : festivalTheme.accentColor;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ServicesHeaderCategoriesWidget(
                        categories: controller.headerCategories,
                        accentColor: accentColor,
                        onSeeAllTap: () {
                          final navCtrl =
                              Get.isRegistered<
                                      InstantServicesNavigationController>()
                                  ? Get.find<
                                      InstantServicesNavigationController>()
                                  : null;
                          navCtrl?.toCategories();
                        },
                        onCategoryTap: (cat) =>
                            controller.onCategorySelected(cat, context),
                      ),

                      AppSpacing.gapV24,

                      // 3. "Most Booked Services" Clean M3 Cards
                      ServicesPopularGridWidget(
                        items: controller.popularServices,
                        accentColor: accentColor,
                        onItemTap: (item) =>
                            controller.onBookService(item.title, context),
                      ),

                      AppSpacing.gapV24,

                      // 4. "Offers for you" Horizontal Swipeable Carousel
                      ServicesOffersCarouselWidget(
                        offers: controller.promotionalOffers,
                        accentColor: accentColor,
                        onCopyCoupon: controller.copyCoupon,
                      ),
                    ],
                  );
                }),

                AppSpacing.gapV24,

                // 5. Spotlight Featured Package
                if (controller.spotlightService.value != null) ...[
                  ServicesSpotlightCardWidget(
                    spotlight: controller.spotlightService.value!,
                    onBook: () => controller.onBookService(
                      controller.spotlightService.value!.title,
                    ),
                  ),
                  AppSpacing.gapV20,
                ],

                // 6. VIP Club Savings Row
                ServicesVipSavingsWidget(
                  onTap: () => controller.onBookService('VIP Membership'),
                ),

                AppSpacing.gapV24,

                // 7. Home Cleaning Services Sub-Categories
                ServicesCircularSubcategoriesWidget(
                  title: 'Home Cleaning Services',
                  items: controller.cleaningSubcategories,
                  ringColor: isDark ? AppColors.primaryLight : AppColors.primary,
                  onSeeAll: () =>
                      controller.onCategorySelected('Home Cleaning', context),
                  onItemTap: (item) =>
                      controller.onBookService(item.name, context),
                ),

                AppSpacing.gapV24,

                // 8. Home Repair Services Sub-Categories
                ServicesCircularSubcategoriesWidget(
                  title: 'Home Repair Services',
                  items: controller.repairSubcategories,
                  ringColor: isDark
                      ? const Color(0xFFFBBF24)
                      : const Color(0xFFD97706),
                  onSeeAll: () =>
                      controller.onCategorySelected('Home Repair', context),
                  onItemTap: (item) =>
                      controller.onBookService(item.name, context),
                ),

                AppSpacing.gapV24,

                // 9. Relocation Simplified Section
                ServicesRelocationWidget(
                  items: controller.relocationOptions,
                  onItemTap: (item) => controller.onBookService(item.title),
                ),

                AppSpacing.gapV24,

                // 10. Customer Reviews Section
                ServicesCustomerReviewsWidget(
                  reviews: controller.customerReviews,
                ),

                AppSpacing.gapV24,

                // 11. Frequently Asked Questions Accordion
                ServicesFaqWidget(
                  faqItems: controller.faqItems,
                  expandedIds: controller.expandedFaqIds,
                  onToggle: controller.toggleFaq,
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      }),
    );
  }

  void _handleBentoTap(
    ServiceBentoItem item,
    ServicesController controller,
    BuildContext context,
  ) {
    if (item.deepLinkRoute != null && item.deepLinkRoute!.isNotEmpty) {
      Get.toNamed(item.deepLinkRoute!);
      return;
    }
    if (item.id == 'bento_flat_deals') {
      Get.toNamed(AppRoutes.coupons);
      return;
    }
    controller.onCategorySelected(item.categoryKey, context);
  }

  Widget _buildLoadingSkeleton(bool includeTopPadding) {
    return SafeArea(
      top: includeTopPadding,
      child: const SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          children: [
            AppSkeleton(height: 280, width: double.infinity),
            SizedBox(height: 16),
            AppSkeleton(height: 180, width: double.infinity),
            SizedBox(height: 20),
            AppSkeleton(height: 190, width: double.infinity),
          ],
        ),
      ),
    );
  }
}

typedef ServicesPage = ServicesScreen;
