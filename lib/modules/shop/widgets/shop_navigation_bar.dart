import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sewasetu/shared/widgets/app_floating_nav_bar.dart';
import '../controllers/cart_controller.dart';
import '../controllers/shop_navigation_controller.dart';

/// Thin wrapper around the single reusable [AppFloatingNavBar] for Shop.
class ShopNavigationBar extends StatelessWidget {
  final ShopNavigationController controller;

  const ShopNavigationBar({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final cartCtrl = Get.isRegistered<CartController>()
        ? Get.find<CartController>()
        : Get.put(CartController(), permanent: true);

    return Obx(
      () => AppFloatingNavBar(
        currentIndex: controller.currentIndex.value,
        onTap: controller.changeTab,
        items: [
          const AppNavBarItem(
            outlineIcon: Icons.storefront_outlined,
            activeIcon: Icons.storefront_rounded,
            label: 'Home',
          ),
          const AppNavBarItem(
            outlineIcon: Icons.grid_view_outlined,
            activeIcon: Icons.grid_view_rounded,
            label: 'Categories',
          ),
          AppNavBarItem(
            outlineIcon: Icons.shopping_bag_outlined,
            activeIcon: Icons.shopping_bag_rounded,
            label: 'Cart',
            badgeCount: cartCtrl.itemCount,
          ),
          const AppNavBarItem(
            outlineIcon: Icons.receipt_long_outlined,
            activeIcon: Icons.receipt_long_rounded,
            label: 'Orders',
          ),
        ],
      ),
    );
  }
}
