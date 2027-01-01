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
import '../widgets/festive_special_offers_sheet.dart';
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

/// Dedicated Services Home Screen using a smooth 60/120fps `CustomScrollView`
/// with a naturally scrolling Location row and a pinned frosted-glass
/// **Search Bar (with Mic) + Cart Button** header.
class ServicesScreen extends StatefulWidget {
  final bool? showHeroLocationAndSearch;

  const ServicesScreen({
    super.key,
    this.showHeroLocationAndSearch,
  });

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _isSearchPinned = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  void _handleScroll() {
    final pinned = _scrollController.hasClients && _scrollController.offset > 44;
    if (pinned != _isSearchPinned.value) {
      _isSearchPinned.value = pinned;
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    _isSearchPinned.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final controller = Get.isRegistered<ServicesController>()
        ? Get.find<ServicesController>()
        : Get.put(ServicesController());
    final themeCtrl = FestivalThemeController.instance;

    final includeLocationAndSearch = widget.showHeroLocationAndSearch ??
        !AppModulesConfig.shouldShowMultiCategoryTabs;
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom + 100;

    void openQuickSearch() => ServicesQuickSearchSheet.show(
          context,
          categories: controller.headerCategories.toList(),
          popularServices: controller.popularServices.toList(),
          onCategoryTap: (cat) => controller.onCategorySelected(cat, context),
          onPopularTap: (item) => controller.onBookService(item.title, context),
        );

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: Obx(() {
        if (controller.state.value == ViewState.loading &&
            controller.headerCategories.isEmpty) {
          return _buildLoadingSkeleton(includeLocationAndSearch);
        }

        final festivalTheme = themeCtrl.activeTheme.value;
        final accentColor = isDark
            ? Color.lerp(festivalTheme.accentColor, Colors.white, 0.30)!
            : festivalTheme.accentColor;

        return ValueListenableBuilder<bool>(
          valueListenable: _isSearchPinned,
          builder: (context, isPinned, _) {
            final useDarkIcons = (isPinned && !isDark) ||
                (includeLocationAndSearch &&
                    !isDark &&
                    festivalTheme.usesDarkTextOnLight);

            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness:
                    useDarkIcons ? Brightness.dark : Brightness.light,
                statusBarBrightness:
                    useDarkIcons ? Brightness.light : Brightness.dark,
              ),
              child: RefreshIndicator(
                onRefresh: controller.refreshServices,
                color: accentColor,
                edgeOffset: includeLocationAndSearch ? topPadding + 48 : 0,
                child: CustomScrollView(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  slivers: [
                    // 1. Scrollable Top Location + Notification Row
                    if (includeLocationAndSearch)
                      SliverToBoxAdapter(
                        child: ServicesHeroLocationBar(
                          festivalTheme: festivalTheme,
                        ),
                      ),

                    // 2. Pinned Search Bar (with Mic) + Frosted Cart Button
                    if (includeLocationAndSearch)
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: ServicesStickySearchCartDelegate(
                          festivalTheme: festivalTheme,
                          topPadding: topPadding,
                          isPinned: isPinned,
                          isDark: isDark,
                          onSearchTap: openQuickSearch,
                          onVoiceSearchTap: controller.onVoiceSearchTap,
                        ),
                      ),

                    // 3. Luminous Festival Hero + 55/45 Artwork + 5-Card Bento Grid
                    SliverToBoxAdapter(
                      child: ServicesHeroHeaderWidget(
                        festivalTheme: festivalTheme,
                        showLocationAndSearch: false,
                        onSearchTap: openQuickSearch,
                        onVoiceSearchTap: controller.onVoiceSearchTap,
                        onCelebrateTap: () => FestiveSpecialOffersSheet.show(
                          context,
                          theme: festivalTheme,
                          offers: controller.promotionalOffers.toList(),
                          onCopyCoupon: controller.copyCoupon,
                          onBookCategory: (cat) =>
                              controller.onCategorySelected(cat, context),
                        ),
                        onBentoTap: (item) =>
                            _handleBentoTap(item, controller, context),
                      ),
                    ),

                    // 4. Lower Material 3 Sections
                    SliverPadding(
                      padding: EdgeInsets.only(top: 12, bottom: bottomPadding),
                      sliver: SliverList.list(
                        children: [
                          // "Our Services" 4x2 Illustrated Grid (100% visible above nav)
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

                          // "Most Booked Services"
                          ServicesPopularGridWidget(
                            items: controller.popularServices,
                            accentColor: accentColor,
                            onItemTap: (item) =>
                                controller.onBookService(item.title, context),
                          ),

                          AppSpacing.gapV24,

                          // "Offers for you" Horizontal Carousel
                          ServicesOffersCarouselWidget(
                            offers: controller.promotionalOffers,
                            accentColor: accentColor,
                            onCopyCoupon: controller.copyCoupon,
                          ),

                          AppSpacing.gapV24,

                          // Spotlight Featured Package
                          if (controller.spotlightService.value != null) ...[
                            ServicesSpotlightCardWidget(
                              spotlight: controller.spotlightService.value!,
                              onBook: () => controller.onBookService(
                                controller.spotlightService.value!.title,
                              ),
                            ),
                            AppSpacing.gapV20,
                          ],

                          // VIP Club Savings Row
                          ServicesVipSavingsWidget(
                            onTap: () =>
                                controller.onBookService('VIP Membership'),
                          ),

                          AppSpacing.gapV24,

                          // Home Cleaning Sub-Categories
                          ServicesCircularSubcategoriesWidget(
                            title: 'Home Cleaning Services',
                            items: controller.cleaningSubcategories,
                            ringColor: accentColor,
                            onSeeAll: () => controller.onCategorySelected(
                              'Home Cleaning',
                              context,
                            ),
                            onItemTap: (item) =>
                                controller.onBookService(item.name, context),
                          ),

                          AppSpacing.gapV24,

                          // Home Repair Sub-Categories
                          ServicesCircularSubcategoriesWidget(
                            title: 'Home Repair Services',
                            items: controller.repairSubcategories,
                            ringColor: isDark
                                ? const Color(0xFFFBBF24)
                                : const Color(0xFFD97706),
                            onSeeAll: () => controller.onCategorySelected(
                              'Home Repair',
                              context,
                            ),
                            onItemTap: (item) =>
                                controller.onBookService(item.name, context),
                          ),

                          AppSpacing.gapV24,

                          // Relocation Simplified
                          ServicesRelocationWidget(
                            items: controller.relocationOptions,
                            onItemTap: (item) =>
                                controller.onBookService(item.title),
                          ),

                          AppSpacing.gapV24,

                          // Customer Reviews
                          ServicesCustomerReviewsWidget(
                            reviews: controller.customerReviews,
                          ),

                          AppSpacing.gapV24,

                          // FAQ Accordion
                          ServicesFaqWidget(
                            faqItems: controller.faqItems,
                            expandedIds: controller.expandedFaqIds,
                            onToggle: controller.toggleFaq,
                          ),

                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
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
            AppSkeleton(height: 260, width: double.infinity),
            SizedBox(height: 16),
            AppSkeleton(height: 170, width: double.infinity),
            SizedBox(height: 20),
            AppSkeleton(height: 190, width: double.infinity),
          ],
        ),
      ),
    );
  }
}

typedef ServicesPage = ServicesScreen;
