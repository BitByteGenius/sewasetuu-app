import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sewasetu/modules/trips/controllers/trips_navigation_controller.dart';
import 'package:sewasetu/shared/widgets/app_floating_nav_bar.dart';

/// Thin wrapper around the single reusable [AppFloatingNavBar] for Trips.
class TripsNavigationBar extends StatelessWidget {
  const TripsNavigationBar({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<TripsNavigationController>()
        ? Get.find<TripsNavigationController>()
        : Get.put(TripsNavigationController());

    return Obx(
      () => AppFloatingNavBar(
        currentIndex: controller.selectedIndex.value,
        onTap: controller.changeTab,
        items: const [
          AppNavBarItem(
            outlineIcon: Icons.explore_outlined,
            activeIcon: Icons.explore_rounded,
            label: 'Discover',
          ),
          AppNavBarItem(
            outlineIcon: Icons.map_outlined,
            activeIcon: Icons.map_rounded,
            label: 'Destinations',
          ),
          AppNavBarItem(
            outlineIcon: Icons.flight_takeoff_outlined,
            activeIcon: Icons.flight_takeoff_rounded,
            label: 'My Trips',
          ),
          AppNavBarItem(
            outlineIcon: Icons.bookmark_border_rounded,
            activeIcon: Icons.bookmark_rounded,
            label: 'Saved',
          ),
        ],
      ),
    );
  }
}
