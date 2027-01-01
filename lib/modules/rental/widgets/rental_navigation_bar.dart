import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sewasetu/shared/widgets/app_floating_nav_bar.dart';
import '../controllers/rental_navigation_controller.dart';

/// Thin wrapper around the single reusable [AppFloatingNavBar] for Rentals.
class RentalNavigationBar extends StatelessWidget {
  final RentalNavigationController controller;

  const RentalNavigationBar({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => AppFloatingNavBar(
        currentIndex: controller.currentIndex.value,
        onTap: controller.changeTab,
        items: const [
          AppNavBarItem(
            outlineIcon: Icons.explore_outlined,
            activeIcon: Icons.explore_rounded,
            label: 'Explore',
          ),
          AppNavBarItem(
            outlineIcon: Icons.directions_car_outlined,
            activeIcon: Icons.directions_car_rounded,
            label: 'Vehicles',
          ),
          AppNavBarItem(
            outlineIcon: Icons.calendar_month_outlined,
            activeIcon: Icons.calendar_month_rounded,
            label: 'Bookings',
          ),
          AppNavBarItem(
            outlineIcon: Icons.favorite_outline_rounded,
            activeIcon: Icons.favorite_rounded,
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}
