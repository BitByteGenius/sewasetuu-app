import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sewasetu/modules/stay/controllers/stay_navigation_controller.dart';
import 'package:sewasetu/shared/widgets/app_floating_nav_bar.dart';

/// Thin wrapper around the single reusable [AppFloatingNavBar] for Stays.
class StayNavigationBar extends StatelessWidget {
  const StayNavigationBar({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<StayNavigationController>()
        ? Get.find<StayNavigationController>()
        : Get.put(StayNavigationController());

    return Obx(
      () => AppFloatingNavBar(
        currentIndex: controller.selectedIndex.value,
        onTap: controller.changeTab,
        items: const [
          AppNavBarItem(
            outlineIcon: Icons.explore_outlined,
            activeIcon: Icons.explore_rounded,
            label: 'Explore',
          ),
          AppNavBarItem(
            outlineIcon: Icons.search_outlined,
            activeIcon: Icons.search_rounded,
            label: 'Search',
          ),
          AppNavBarItem(
            outlineIcon: Icons.favorite_border_rounded,
            activeIcon: Icons.favorite_rounded,
            label: 'Saved',
          ),
          AppNavBarItem(
            outlineIcon: Icons.calendar_month_outlined,
            activeIcon: Icons.calendar_month_rounded,
            label: 'Bookings',
          ),
        ],
      ),
    );
  }
}
