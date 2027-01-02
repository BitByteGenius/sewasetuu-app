import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sewasetu/app/routes/app_routes.dart';
import 'package:sewasetu/features/location_slot/location_slot.dart';
import 'package:sewasetu/modules/home_services/common_widgets/my_cart_widgets.dart';
import 'package:sewasetu/modules/home_services/controller/home_services_cart_controller.dart';
import 'package:sewasetu/modules/home_services/home_cleaning/models/kitchen_cleaning_model.dart';
import 'package:sewasetu/modules/home_services/home_screen/models/festival_theme_config.dart';
import 'package:sewasetu/modules/home_services/home_screen/widgets/services_hero_header_widget.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.reset();
  });

  tearDown(() {
    Get.reset();
  });

  group('Domain models JSON round-trip', () {
    test('SavedAddressModel serializes and computes helpers cleanly', () {
      const original = SavedAddressModel(
        id: 'addr_1',
        label: 'Home',
        houseFlatFloor: 'Flat 302',
        streetColony: 'Boring Road',
        landmark: 'Crossing',
        city: 'Patna',
        state: 'Bihar',
        pincode: '800001',
        latitude: 25.6127,
        longitude: 85.1186,
        receiverName: 'Aman',
        receiverPhone: '9876543210',
        isDefault: true,
      );

      final decoded = SavedAddressModel.fromJson(original.toJson());
      expect(decoded, original);
      expect(decoded.shortHeaderTitle, 'Home');
      expect(decoded.displayLabel, 'Home');
      expect(decoded.isForSomeoneElse, isTrue);
      expect(decoded.formattedSingleLine, contains('Boring Road'));
      expect(decoded.formattedSingleLine, contains('800001'));

      final other = original.copyWith(label: 'Other', customLabel: null, clearCustomLabel: true);
      expect(other.shortHeaderTitle, 'Boring Road');

      // Ensure landmark already starting with "Near" never becomes "Near Near"
      final withNearPrefix = original.copyWith(landmark: 'Near Boring Road Crossing');
      expect(withNearPrefix.formattedSingleLine, contains('Near Boring Road Crossing'));
      expect(withNearPrefix.formattedSingleLine, isNot(contains('Near Near')));
    });

    test('ServiceabilityResultModel & TimeSlotModel round-trip cleanly', () {
      const serv = ServiceabilityResultModel(
        isServiceable: true,
        zoneId: 'zone_patna_boring',
        zoneName: 'Boring Road Hub',
        earliestSlotLabel: 'Today, 3:00 PM',
      );
      final decodedServ = ServiceabilityResultModel.fromJson(serv.toJson());
      expect(decodedServ.isServiceable, isTrue);
      expect(decodedServ.zoneId, 'zone_patna_boring');
      expect(decodedServ.earliestSlotLabel, 'Today, 3:00 PM');

      final slot = TimeSlotModel(
        slotId: 's_1',
        startTime: DateTime(2027, 1, 2, 15, 0),
        endTime: DateTime(2027, 1, 2, 16, 30),
        period: SlotPeriod.afternoon,
        status: SlotAvailability.fillingFast,
        remainingCapacity: 2,
        isExpress: true,
      );
      final day = DaySlotScheduleModel(
        date: DateTime(2027, 1, 2),
        slots: [slot],
      );
      final decodedDay = DaySlotScheduleModel.fromJson(day.toJson());
      expect(decodedDay.slots.length, 1);
      expect(decodedDay.slots.first.status, SlotAvailability.fillingFast);
      expect(decodedDay.slots.first.remainingCapacity, 2);
      expect(decodedDay.slots.first.isExpress, isTrue);
    });
  });

  group('SlotAvailabilityCalculator Smart Lead-Time Engine', () {
    test('disables slots starting before now + 60 mins', () {
      final now = DateTime(2027, 1, 2, 13, 30); // cutoff = 14:30
      final week = SlotAvailabilityCalculator.generateWeekSchedule(
        now: now,
        zoneId: 'zone_patna_boring',
        leadTimeMinutes: 60,
        serviceDurationMins: 90,
      );

      expect(week.length, 7);
      final today = week.first;
      // 8 AM .. 2 PM (14:00) must all be marked past because 14:00 < 14:30
      for (final slot in today.slots) {
        if (slot.startTime.hour <= 14) {
          expect(
            slot.status,
            SlotAvailability.past,
            reason: 'Slot at ${slot.startTime.hour}:00 should be past',
          );
          expect(slot.isSelectable, isFalse);
        }
      }
      // 3 PM (15:00) is after 14:30 so it must be selectable
      final slot3pm = today.slots.firstWhere((s) => s.startTime.hour == 15);
      expect(slot3pm.isSelectable, isTrue);
      expect(slot3pm.formattedWindow(serviceDurationMins: 90), '3:00 PM – 4:30 PM');
    });

    test('auto-selects Tomorrow and its earliest slot when Today has none left', () {
      final lateNow = DateTime(2027, 1, 2, 19, 15); // cutoff = 20:15 (all today slots past)
      final week = SlotAvailabilityCalculator.generateWeekSchedule(
        now: lateNow,
        zoneId: 'zone_patna_boring',
        leadTimeMinutes: 60,
      );

      expect(week[0].hasAvailableSlot, isFalse);
      expect(week[1].hasAvailableSlot, isTrue);

      final initial = SlotAvailabilityCalculator.resolveInitialSelection(week);
      expect(initial.dayIndex, 1);
      expect(initial.slot, isNotNull);
      expect(initial.slot!.startTime.day, 3);
      expect(week[1].dayTitle(lateNow), 'Tomorrow');
      expect(SlotAvailabilityCalculator.fastestAvailableDayIndex(week), 1);
    });

    test('parses service durations accurately', () {
      expect(SlotAvailabilityCalculator.parseServiceDurationMins('45 mins'), 45);
      expect(SlotAvailabilityCalculator.parseServiceDurationMins('1 hr 30 mins'), 90);
      expect(SlotAvailabilityCalculator.parseServiceDurationMins('2 hrs'), 120);
      expect(SlotAvailabilityCalculator.formatDurationEstimate(90), '~90 mins');
    });
  });

  group('MockLocationSlotRepository CRUD, Serviceability & Waitlist', () {
    test('checks serviceable Patna/Guwahati areas and unserviceable test area', () async {
      final repo = MockLocationSlotRepository();
      final now = DateTime(2027, 1, 2, 13, 0);

      final patna = await repo.checkServiceability(
        latitude: 25.6127,
        longitude: 85.1186,
        pincode: '800001',
        areaHint: 'Boring Road Patna',
        now: now,
      );
      expect(patna.isServiceable, isTrue);
      expect(patna.zoneId, 'zone_patna_boring');

      final danapur = await repo.checkServiceability(
        latitude: 25.6223,
        longitude: 85.0439,
        pincode: '801503',
        areaHint: 'Danapur',
        now: now,
      );
      expect(danapur.isServiceable, isTrue);

      final ghy = await repo.checkServiceability(
        latitude: 26.1508,
        longitude: 91.7770,
        pincode: '781005',
        areaHint: 'Christian Basti Guwahati',
        now: now,
      );
      expect(ghy.isServiceable, isTrue);

      final unserv = await repo.checkServiceability(
        latitude: 25.5612,
        longitude: 84.8615,
        pincode: '801103',
        areaHint: 'Bihta Outskirts',
        now: now,
      );
      expect(unserv.isServiceable, isFalse);
      expect(unserv.unserviceableMessage, isNotNull);
    });

    test('create, update, delete addresses and submit waitlist notify-me', () async {
      final repo = MockLocationSlotRepository();
      final initialCount = (await repo.fetchAddresses()).length;

      final created = await repo.createAddress(
        const SavedAddressModel(
          id: '',
          label: 'Other',
          customLabel: 'Studio',
          houseFlatFloor: 'Floor 2',
          streetColony: 'Kankarbagh Main Road',
          city: 'Patna',
          state: 'Bihar',
          pincode: '800020',
          latitude: 25.5985,
          longitude: 85.1574,
        ),
      );
      expect(created.id, isNotEmpty);
      expect((await repo.fetchAddresses()).length, initialCount + 1);

      final updated = await repo.updateAddress(created.copyWith(isDefault: true));
      expect(updated.isDefault, isTrue);

      await repo.deleteAddress(created.id);
      expect((await repo.fetchAddresses()).length, initialCount);

      final wl = await repo.notifyMeWhenServiceable(
        latitude: 25.5612,
        longitude: 84.8615,
        pincode: '801103',
        areaLabel: 'Bihta',
      );
      expect(wl.requestId, isNotEmpty);
      expect(repo.waitlistEntries.length, 1);
    });
  });

  group('UI flows & Checkout Validation Gate (360x800)', () {
    void setPhoneViewport(WidgetTester tester) {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    LocationSlotController registerController({DateTime? fixedNow}) {
      return Get.put(
        LocationSlotController(
          repository: MockLocationSlotRepository(),
          nowProvider: fixedNow != null ? () => fixedNow : null,
        ),
        permanent: true,
      );
    }

    testWidgets('SavedAddressesSheet has zero duplicate +, zero (Test), zero Near Near, and opens UnserviceableAreaSheet', (tester) async {
      setPhoneViewport(tester);
      final ctrl = registerController(fixedNow: DateTime(2027, 1, 2, 13, 0));

      await tester.pumpWidget(
        GetMaterialApp(
          getPages: [
            GetPage(
              name: AppRoutes.addAddress,
              page: () => const AddEditAddressScreen(),
            ),
          ],
          home: Scaffold(
            body: ServicesHeroLocationBar(
              festivalTheme: SeasonalThemeProvider.resolve(
                overrideThemeId: FestivalThemeIds.defaultTheme,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Default Home address is serviceable
      expect(find.text('Home'), findsOneWidget);

      // Open Saved Addresses Bottom Sheet via Home Location bar
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();

      expect(find.text('Select Service Location'), findsOneWidget);
      expect(find.text('Use Current Location'), findsOneWidget);
      expect(find.text('Add New Address'), findsOneWidget);
      expect(find.text('+ Add New Address'), findsNothing);
      expect(find.textContaining('(Test)'), findsNothing);
      expect(find.textContaining('Near Near'), findsNothing);
      expect(find.text('Serviceable'), findsWidgets);
      expect(find.text('Unavailable'), findsOneWidget);

      // Select unserviceable address -> automatically launches UnserviceableAreaSheet modal
      await tester.tap(find.text('Bihta Outskirts'));
      await tester.pumpAndSettle();

      expect(find.text("We're not in Bihta yet"), findsOneWidget);
      expect(find.text('Notify Me When Live'), findsOneWidget);
      expect(find.text('Change Location'), findsOneWidget);
      expect(find.text('Browse Services Anyway'), findsOneWidget);

      // Tap Notify Me When Live -> transitions to Priority Waitlist confirmation
      await tester.tap(find.text('Notify Me When Live'));
      await tester.pumpAndSettle();
      expect(ctrl.isAreaNotified('801103', 'Bihta'), isTrue);
      expect(find.text("✓ You're on the Priority Waitlist"), findsOneWidget);

      // Dismiss cleanly via Browse Services Anyway
      await tester.tap(find.text('Browse Services Anyway'));
      await tester.pumpAndSettle();
      expect(find.text("We're not in Bihta yet"), findsNothing);
      expect(find.text('Bihta Outskirts'), findsOneWidget);
    });

    testWidgets('AddEditAddressScreen renders real ServiceMapView with dark status bar and zero raw coordinates', (tester) async {
      setPhoneViewport(tester);
      registerController(fixedNow: DateTime(2027, 1, 2, 13, 0));

      await tester.pumpWidget(
        const GetMaterialApp(
          home: AddEditAddressScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Real map wrapper rendered
      expect(find.byType(ServiceMapView), findsOneWidget);

      // Status bar uses dark icons over light map
      final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
        find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
      );
      expect(region.value.statusBarIconBrightness, Brightness.dark);

      // Zero raw coordinate strings visible
      expect(find.textContaining('25.6127'), findsNothing);
      expect(find.textContaining('85.1186'), findsNothing);

      expect(find.text('Locate Me'), findsOneWidget);
      expect(find.text('✓ Serviceable'), findsOneWidget);
      expect(find.text('Save & Use Address'), findsOneWidget);

      // Search for unserviceable area via autocomplete
      await tester.enterText(
        find.widgetWithText(TextField, 'Search area, colony, or landmark...'),
        'Bihta',
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Bihta Outskirts'));
      await tester.pumpAndSettle();

      expect(find.text('Coming Soon'), findsOneWidget);
      expect(find.text('Notify Me'), findsOneWidget);

      // Tapping Notify Me confirms waitlist
      await tester.tap(find.text('Notify Me'));
      await tester.pumpAndSettle();
      expect(find.text('Notified ✓'), findsOneWidget);

      // Drain snackbar timers
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('SlotPickerSheet displays 7-day strip, duration chip, groups, and auto-selects Tomorrow late night', (tester) async {
      setPhoneViewport(tester);
      final ctrl = registerController(fixedNow: DateTime(2027, 1, 2, 19, 30));

      await tester.pumpWidget(
        GetMaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => SlotPickerSheet.show(context),
                child: const Text('Open Slots'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      ctrl.updateServiceDuration(90);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Slots'));
      await tester.pumpAndSettle();

      expect(find.text('Select Date & Time'), findsOneWidget);
      expect(find.text('~90 mins'), findsOneWidget);
      expect(find.text('Fastest'), findsOneWidget);
      expect(find.text('Morning (8 AM – 12 PM)'), findsOneWidget);
      expect(find.text('Afternoon (12 PM – 4 PM)'), findsOneWidget);
      expect(find.text('Evening (4 PM – 8 PM)'), findsOneWidget);
      // Since time is 7:30 PM, Tomorrow must be pre-selected
      expect(ctrl.selectedDayIndex.value, 1);

      await tester.tap(find.text('Confirm Slot'));
      await tester.pumpAndSettle();
      expect(find.text('Select Date & Time'), findsNothing);
    });

    testWidgets('MyCartWidgets gates Proceed to Pay until serviceable address AND valid slot exist', (tester) async {
      setPhoneViewport(tester);
      final locCtrl = registerController(fixedNow: DateTime(2027, 1, 2, 13, 0));
      final cartCtrl = HomeServicesCartController.instance;
      cartCtrl.cartItems.add(
        KitchenCartItem(
          service: const KitchenCleaningServiceItem(
            id: 'svc_kitchen_1',
            sectionId: 'occupied',
            title: 'Full Kitchen Cleaning',
            rating: 4.8,
            ratingCount: '2K+',
            duration: '90 mins',
            price: 600,
          ),
          quantity: 1,
        ),
      );

      await tester.pumpWidget(
        const GetMaterialApp(
          home: MyCartWidgets(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Service at Home'), findsOneWidget);
      expect(find.text('Service Date & Time'), findsOneWidget);
      expect(find.text('Proceed to Pay'), findsOneWidget);

      ElevatedButton payButton() => tester.widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, 'Proceed to Pay'),
          );

      // Both serviceable address and auto-selected valid slot exist -> enabled
      expect(payButton().onPressed, isNotNull);

      // Clear slot -> Proceed to Pay disabled with inline helper label
      locCtrl.clearSelectedSlot();
      await tester.pumpAndSettle();
      expect(payButton().onPressed, isNull);
      expect(
        find.text('Select an available date & time slot to continue'),
        findsOneWidget,
      );

      // Switch to unserviceable address -> still disabled with unserviceable message
      final unserv = locCtrl.addresses.firstWhere((a) => a.pincode == '801103');
      await locCtrl.selectAddress(unserv);
      await tester.pumpAndSettle();
      expect(payButton().onPressed, isNull);
      expect(
        find.textContaining('outside our service zone'),
        findsOneWidget,
      );
      expect(find.text('Unavailable in this zone'), findsOneWidget);

      // Drain snackbar timers from cart add
      await tester.pump(const Duration(seconds: 2));
    });
  });
}
