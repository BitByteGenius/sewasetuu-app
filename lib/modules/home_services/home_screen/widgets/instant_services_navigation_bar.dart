import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sewasetu/modules/home_services/home_screen/controllers/festival_theme_controller.dart';
import 'package:sewasetu/modules/home_services/home_screen/controllers/instant_services_navigation_controller.dart';
import 'package:sewasetu/shared/widgets/app_floating_nav_bar.dart';

/// Thin wrapper around the single reusable [AppFloatingNavBar] for Services.
///
/// Active pill tint and icon/label color dynamically track the active festival
/// theme's `accentColor` so warm/cool seasonal themes always feel cohesive.
class InstantServicesNavigationBar extends StatelessWidget {
  const InstantServicesNavigationBar({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final controller = Get.isRegistered<InstantServicesNavigationController>()
        ? Get.find<InstantServicesNavigationController>()
        : Get.put(InstantServicesNavigationController());
    final themeCtrl = FestivalThemeController.instance;

    return Obx(() {
      final rawAccent = themeCtrl.activeTheme.value.accentColor;
      final effectiveAccent = isDark
          ? Color.lerp(rawAccent, Colors.white, 0.32)!
          : rawAccent;

      return AppFloatingNavBar(
        currentIndex: controller.selectedIndex.value,
        onTap: controller.changeTab,
        accentColor: effectiveAccent,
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
      );
    });
  }
}
