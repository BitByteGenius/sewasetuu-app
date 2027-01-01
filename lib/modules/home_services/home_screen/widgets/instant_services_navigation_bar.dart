import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sewasetu/modules/home_services/home_screen/controllers/instant_services_navigation_controller.dart';
import 'package:sewasetu/shared/widgets/app_floating_nav_bar.dart';

/// Thin wrapper around the single reusable [AppFloatingNavBar] for Services.
///
/// Fixed 4-slot layout:
/// 0: Home
/// 1: Bookings
/// 2: Categories
/// 3: Account (Profile)
class InstantServicesNavigationBar extends StatelessWidget {
  const InstantServicesNavigationBar({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<InstantServicesNavigationController>()
        ? Get.find<InstantServicesNavigationController>()
        : Get.put(InstantServicesNavigationController());

    return Obx(
      () => AppFloatingNavBar(
        currentIndex: controller.selectedIndex.value,
        onTap: controller.changeTab,
        items: const [
          AppNavBarItem(
            outlineIcon: Icons.home_outlined,
            activeIcon: Icons.home_rounded,
            label: 'Home',
          ),
          AppNavBarItem(
            outlineIcon: Icons.receipt_long_outlined,
            activeIcon: Icons.receipt_long_rounded,
            label: 'Bookings',
          ),
          AppNavBarItem(
            outlineIcon: Icons.grid_view_outlined,
            activeIcon: Icons.grid_view_rounded,
            label: 'Categories',
          ),
          AppNavBarItem(
            outlineIcon: Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
