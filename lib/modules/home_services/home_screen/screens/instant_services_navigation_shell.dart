import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sewasetu/modules/home_services/home_screen/controllers/instant_services_navigation_controller.dart';
import 'package:sewasetu/modules/home_services/home_screen/controllers/services_controller.dart';
import 'package:sewasetu/modules/home_services/home_screen/widgets/instant_services_navigation_bar.dart';
import 'package:sewasetu/modules/home_services/home_screen/widgets/services_header_categories_widget.dart';
import 'package:sewasetu/modules/profile/screens/profile_screen.dart';
import 'package:sewasetu/shared/widgets/app_bar/app_bar.dart';
import 'package:sewasetu/shared/widgets/app_empty_state.dart';

/// Navigation shell managing the 4 fixed bottom tabs and the single reusable
/// floating glassmorphic [AppFloatingNavBar] for the Services Home experience.
///
/// 0: Home       -> Dedicated Services Home UI
/// 1: Bookings   -> Active & past service bookings
/// 2: Categories -> Browsable 4-column services grid
/// 3: Account    -> Existing Profile & Settings screen
class InstantServicesNavigationShell extends StatelessWidget {
  final Widget discoverView;

  const InstantServicesNavigationShell({
    super.key,
    required this.discoverView,
  });

  @override
  Widget build(BuildContext context) {
    final navCtrl = Get.isRegistered<InstantServicesNavigationController>()
        ? Get.find<InstantServicesNavigationController>()
        : Get.put(InstantServicesNavigationController());

    return Scaffold(
      body: Stack(
        children: [
          Obx(() {
            return IndexedStack(
              index: navCtrl.selectedIndex.value,
              children: [
                // 0: Home
                discoverView,

                // 1: Bookings
                _buildBookingsTab(navCtrl),

                // 2: Categories
                _buildCategoriesTab(navCtrl),

                // 3: Account (Profile with internal bottom scroll clearance)
                const ProfileScreen(),
              ],
            );
          }),

          // Single reusable floating frosted-glass navigation bar
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: InstantServicesNavigationBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingsTab(InstantServicesNavigationController navCtrl) {
    return Scaffold(
      appBar: const SewaAppBar(
        titleText: 'Service Bookings',
        showBackButton: false,
      ),
      body: AppEmptyState(
        icon: Icons.receipt_long_rounded,
        title: 'No Active Bookings',
        description:
            'Your upcoming and past service bookings will appear here once confirmed.',
        actionText: 'Book a Service',
        onAction: () => navCtrl.toHome(),
      ),
    );
  }

  Widget _buildCategoriesTab(InstantServicesNavigationController navCtrl) {
    final servicesCtrl = Get.isRegistered<ServicesController>()
        ? Get.find<ServicesController>()
        : Get.put(ServicesController());

    return Scaffold(
      appBar: const SewaAppBar(
        titleText: 'Service Categories',
        showBackButton: false,
      ),
      body: Obx(() {
        final categories = servicesCtrl.headerCategories;
        if (categories.isEmpty) {
          return AppEmptyState(
            icon: Icons.grid_view_rounded,
            title: 'Browse Categories',
            description:
                'Explore cleaning, repairs, AC servicing, painting, and more.',
            actionText: 'Back to Home',
            onAction: () => navCtrl.toHome(),
          );
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.only(top: 16, bottom: 120),
          child: ServicesHeaderCategoriesWidget(
            categories: categories,
            onCategoryTap: (cat) => servicesCtrl.onCategorySelected(cat),
          ),
        );
      }),
    );
  }
}
