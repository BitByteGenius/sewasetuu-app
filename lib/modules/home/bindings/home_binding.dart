import 'package:get/get.dart';
import 'package:sewasetu/app/config/app_modules_config.dart';
import 'package:sewasetu/core/services/location_service.dart';
import 'package:sewasetu/modules/home/controllers/home_controller.dart';
import 'package:sewasetu/modules/profile/profile.dart';
import 'package:sewasetu/modules/rental/rental.dart';
import 'package:sewasetu/modules/home_services/services.dart';
import 'package:sewasetu/modules/shop/shop.dart';
import 'package:sewasetu/modules/stay/stay.dart';
import 'package:sewasetu/modules/trips/trips.dart';
import 'package:sewasetu/modules/stay/wishlist/wishlist.dart';

/// Bindings for Home module and the root Navigation Shell
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<LocationService>()) {
      Get.put<LocationService>(LocationService(), permanent: true);
    }
    if (!Get.isRegistered<StayService>()) {
      Get.lazyPut<StayService>(() => StayService(), fenix: true);
    }
    Get.lazyPut<HomeController>(() => HomeController(), fenix: true);
    Get.lazyPut<ProfileController>(() => ProfileController(), fenix: true);

    // -------------------------------------------------------------------------
    // Feature-flagged vertical bindings.
    // Flip flags in `lib/app/config/app_modules_config.dart` to re-enable
    // Stays, Trips, Shop, or Rental bindings without rewriting code.
    // -------------------------------------------------------------------------
    if (AppModulesConfig.enableStays ||
        AppModulesConfig.shouldShowMultiCategoryTabs) {
      Get.lazyPut<StayController>(() => StayController(), fenix: true);
      Get.lazyPut<FilterController>(() => FilterController(), fenix: true);
      Get.lazyPut<BookingsController>(() => BookingsController(), fenix: true);
      Get.lazyPut<WishlistController>(() => WishlistController(), fenix: true);
      if (!Get.isRegistered<StayNavigationController>()) {
        Get.put<StayNavigationController>(StayNavigationController(), permanent: true);
      }
    }

    if (AppModulesConfig.enableTrips ||
        AppModulesConfig.shouldShowMultiCategoryTabs) {
      TripsBinding().dependencies();
      if (!Get.isRegistered<TripsNavigationController>()) {
        Get.put<TripsNavigationController>(TripsNavigationController(), permanent: true);
      }
    }

    if (AppModulesConfig.enableShop ||
        AppModulesConfig.shouldShowMultiCategoryTabs) {
      ShopBinding().dependencies();
      if (!Get.isRegistered<ShopNavigationController>()) {
        Get.put<ShopNavigationController>(ShopNavigationController(), permanent: true);
      }
    }

    if (AppModulesConfig.enableRental ||
        AppModulesConfig.shouldShowMultiCategoryTabs) {
      RentalBinding.ensureInitialized();
      if (!Get.isRegistered<RentalNavigationController>()) {
        Get.put<RentalNavigationController>(RentalNavigationController(), permanent: true);
      }
    }

    if (AppModulesConfig.enableServices ||
        AppModulesConfig.shouldShowMultiCategoryTabs) {
      ServicesBinding().dependencies();
      if (!Get.isRegistered<InstantServicesNavigationController>()) {
        Get.put<InstantServicesNavigationController>(
          InstantServicesNavigationController(),
          permanent: true,
        );
      }
    }
  }
}
