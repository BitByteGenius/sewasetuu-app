import 'package:get/get.dart';

/// Navigation controller managing the 4 fixed bottom navigation slots for the
/// dedicated Services Home experience:
///
/// 0: Home (Main Services Home UI)
/// 1: Bookings (Active & past service bookings)
/// 2: Categories (Service categories browser)
/// 3: Account (User Profile & Settings)
class InstantServicesNavigationController extends GetxController {
  final RxInt selectedIndex = 0.obs;

  void changeTab(int index) {
    if (index >= 0 && index <= 3) {
      selectedIndex.value = index;
    }
  }

  void toDiscover() => changeTab(0);
  void toHome() => changeTab(0);
  void toBookings() => changeTab(1);
  void toCategories() => changeTab(2);
  void toAccount() => changeTab(3);
  void toSaved() => changeTab(3);
}
