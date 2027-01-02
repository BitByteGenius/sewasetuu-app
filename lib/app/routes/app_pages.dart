import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sewasetu/app/routes/app_routes.dart';
import 'package:sewasetu/features/location_slot/location_slot.dart';
import 'package:sewasetu/features/wallet/wallet.dart';
import 'package:sewasetu/modules/auth/auth.dart';
import 'package:sewasetu/modules/home/home.dart';
import 'package:sewasetu/modules/notifications/notifications.dart';
import 'package:sewasetu/modules/onboarding/onboarding.dart';
import 'package:sewasetu/modules/payment/payment.dart';
import 'package:sewasetu/modules/profile/profile.dart';
import 'package:sewasetu/modules/rental/rental.dart';
import 'package:sewasetu/modules/home_services/services.dart';
import 'package:sewasetu/modules/shop/shop.dart';
import 'package:sewasetu/modules/splash/splash.dart';
import 'package:sewasetu/modules/stay/stay.dart';
import 'package:sewasetu/modules/trips/trips.dart';
import 'package:sewasetu/modules/stay/wishlist/wishlist.dart';
import 'package:sewasetu/modules/connectivity/connectivity.dart';

/// Premium transition providing a smooth, fluid pop-in animation (scale 0.90 -> 1.0 with easeOutCubic + soft fade)
class SmoothPopTransition extends CustomTransition {
  @override
  Widget buildTransition(
    BuildContext context,
    Curve? curve,
    Alignment? alignment,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: const Interval(0.0, 0.75, curve: Curves.easeOut),
      ),
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.90, end: 1.0).animate(
          CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          ),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

/// Centralized GetPage definitions with bindings and transition animations
abstract class AppPages {
  static const String initial = AppRoutes.splash;

  static final List<GetPage> routes = [
    // Splash
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
      binding: SplashBinding(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),

    // Onboarding
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingScreen(),
      binding: OnboardingBinding(),
      customTransition: SmoothPopTransition(),
      transitionDuration: const Duration(milliseconds: 400),
    ),

    // Auth Pages
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
      binding: AuthBinding(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.signUp,
      page: () => const SignupScreen(),
      binding: AuthBinding(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.otpVerification,
      page: () => const OtpVerificationScreen(),
      binding: AuthBinding(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordScreen(),
      binding: AuthBinding(),
      transition: Transition.rightToLeftWithFade,
    ),

    // Main App Shell (Bottom Navigation)
    GetPage(
      name: AppRoutes.main,
      page: () => const MainNavigationShell(),
      binding: HomeBinding(),
      customTransition: SmoothPopTransition(),
      transitionDuration: const Duration(milliseconds: 400),
    ),

    // Home
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeScreen(),
      binding: HomeBinding(),
      transition: Transition.fadeIn,
    ),

    // Stay / Accommodation (Core Module)
    GetPage(
      name: AppRoutes.stayList,
      page: () => const Staylist(),
      binding: StayBinding(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.stayDetails,
      page: () => const PropertyDetailsScreen(),
      binding: PropertyDetailsBinding(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.fullScreenGallery,
      page: () => const FullScreenGalleryScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.staySearch,
      page: () => const SearchScreen(),
      binding: SearchBinding(),
      transition: Transition.downToUp,
    ),

    // Booking Flow
    GetPage(
      name: AppRoutes.bookingCheckout,
      page: () => const BookingCheckoutScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.bookingConfirmation,
      page: () => const BookingConfirmationScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.bookingDetails,
      page: () => const BookingDetailsScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.booking,
      page: () => const BookingsScreen(),
      binding: BookingsBinding(),
      transition: Transition.rightToLeftWithFade,
    ),

    // Wishlist
    GetPage(
      name: AppRoutes.wishlist,
      page: () => const WishlistScreen(),
      binding: WishlistBinding(),
      transition: Transition.rightToLeftWithFade,
    ),

    // Profile & Settings
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileScreen(),
      binding: ProfileBinding(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.editProfile,
      page: () => const EditProfileScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.coupons,
      page: () => const CouponsScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.wallet,
      page: () => const WalletHomeScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.walletHistory,
      page: () => const WalletHistoryScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.refer,
      page: () => const ReferEarnScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.addAddress,
      page: () => const AddEditAddressScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationsScreen(),
      transition: Transition.rightToLeftWithFade,
    ),

    // Secondary Marketplace Modules
    GetPage(
      name: AppRoutes.services,
      page: () => const ServicesScreen(),
      binding: ServicesBinding(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.electrician,
      page: () => const ElectricianScreen(),
      binding: ElectricianBinding(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.plumbing,
      page: () => const PlumbingScreen(),
      binding: PlumbingBinding(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.carpenter,
      page: () => const CarpenterScreen(),
      binding: CarpenterBinding(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: ServicePageRoutes.homeCleaning,
      page: () => const HomeCleaningScreen(),
      binding: HomeCleaningBinding(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: ServicePageRoutes.kitchenCleaning,
      page: () => const KitchenCleaningScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: ServicePageRoutes.myCart,
      page: () => const MyCartWidgets(),
      transition: Transition.downToUp,
    ),
    GetPage(
      name: AppRoutes.rentals,
      page: () => const RentalScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.trips,
      page: () => const TripsScreen(),
      binding: TripsBinding(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.shop,
      page: () => const ShopScreen(),
      binding: ShopBinding(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.payment,
      page: () => const PaymentMethodsScreen(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: AppRoutes.noInternet,
      page: () => const NoInternetScreen(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
  ];
}
