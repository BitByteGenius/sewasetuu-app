import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:sewasetu/core/services/location_service.dart';
import '../data/location_slot_repository.dart';
import '../data/mock_location_slot_repository.dart';
import '../models/location_search_suggestion.dart';
import '../models/saved_address_model.dart';
import '../models/serviceability_result_model.dart';
import '../models/slot_availability_calculator.dart';
import '../models/time_slot_model.dart';

/// Global reactive controller powering:
/// - Home top-left location header & unserviceable inline banner
/// - Saved Addresses Bottom Sheet (Flow A)
/// - Add / Edit Address Screen (Flow B)
/// - Smart Slot Picker Bottom Sheet (Flow C)
/// - Cart / Checkout address + slot cards & Proceed to Pay validation gate
class LocationSlotController extends GetxController {
  final LocationSlotRepository _repository;
  final DateTime Function() _nowProvider;
  final int leadTimeMinutes;

  LocationSlotController({
    LocationSlotRepository? repository,
    DateTime Function()? nowProvider,
    this.leadTimeMinutes = SlotAvailabilityCalculator.defaultLeadTimeMinutes,
  })  // TODO: Swap MockLocationSlotRepository with live REST/Geospatial API repository
  : _repository = repository ?? MockLocationSlotRepository(),
        _nowProvider = nowProvider ?? DateTime.now;

  static LocationSlotController get instance {
    if (Get.isRegistered<LocationSlotController>()) {
      return Get.find<LocationSlotController>();
    }
    return Get.put(LocationSlotController(), permanent: true);
  }

  /// Current clock (injectable in unit/widget tests for deterministic lead-time checks).
  DateTime get currentNow => _nowProvider();

  LocationSlotRepository get repository => _repository;

  // --- Reactive Address & Serviceability State ---
  final RxList<SavedAddressModel> addresses = <SavedAddressModel>[].obs;
  final RxMap<String, ServiceabilityResultModel> addressServiceability =
      <String, ServiceabilityResultModel>{}.obs;
  final Rxn<SavedAddressModel> selectedAddress = Rxn<SavedAddressModel>();
  final Rxn<ServiceabilityResultModel> activeServiceability =
      Rxn<ServiceabilityResultModel>();
  final RxSet<String> notifiedWaitlistKeys = <String>{}.obs;

  // --- Reactive Slot Schedule State ---
  final RxList<DaySlotScheduleModel> weekSchedule =
      <DaySlotScheduleModel>[].obs;
  final RxInt selectedDayIndex = 0.obs;
  final Rxn<TimeSlotModel> selectedSlot = Rxn<TimeSlotModel>();
  final RxInt serviceDurationMins = 60.obs;

  // --- Loading Flags ---
  final RxBool isLoadingAddresses = false.obs;
  final RxBool isLoadingSlots = false.obs;
  final RxBool isLocatingGps = false.obs;
  final RxBool isSubmittingWaitlist = false.obs;

  /// Whether the active address is verified serviceable.
  bool get isCurrentAddressServiceable =>
      activeServiceability.value?.isServiceable ?? false;

  /// Whether the selected slot is currently valid and selectable.
  bool get hasValidSelectedSlot =>
      selectedSlot.value != null && selectedSlot.value!.isSelectable;

  /// Checkout validation gate: both serviceable address AND valid slot required.
  bool get canProceedToPay =>
      selectedAddress.value != null &&
      isCurrentAddressServiceable &&
      hasValidSelectedSlot;

  /// Clear inline helper label explaining what is missing before Proceed to Pay.
  String? get checkoutMissingReason {
    if (selectedAddress.value == null) {
      return 'Select a service address to continue';
    }
    if (!isCurrentAddressServiceable) {
      return 'Selected address is outside our service zone — change address';
    }
    if (!hasValidSelectedSlot) {
      return 'Select an available date & time slot to continue';
    }
    return null;
  }

  /// Index of the earliest day in [weekSchedule] with at least one open slot.
  int get fastestDayIndex =>
      SlotAvailabilityCalculator.fastestAvailableDayIndex(weekSchedule);

  /// Earliest selectable slot across the 7-day schedule (for Express 1-tap pill).
  ({int dayIndex, TimeSlotModel slot, String label})?
      get earliestAvailableSlotSummary {
    if (weekSchedule.isEmpty) return null;
    final initial = SlotAvailabilityCalculator.resolveInitialSelection(
      weekSchedule,
    );
    final slot = initial.slot;
    if (slot == null || initial.dayIndex >= weekSchedule.length) return null;
    final dayLabel = weekSchedule[initial.dayIndex].dayTitle(currentNow);
    final timeStr = DateFormat('h:mm a').format(slot.startTime);
    return (
      dayIndex: initial.dayIndex,
      slot: slot,
      label: '$dayLabel, $timeStr',
    );
  }

  /// Human-readable selected slot summary (e.g., `"Today · 3:00 PM – 4:30 PM"`).
  String? get selectedSlotWindowLabel {
    final slot = selectedSlot.value;
    if (slot == null || weekSchedule.isEmpty) return null;
    final idx = selectedDayIndex.value.clamp(0, weekSchedule.length - 1);
    final dayTitle = weekSchedule[idx].dayTitle(currentNow);
    final window = slot.formattedWindow(
      serviceDurationMins: serviceDurationMins.value,
    );
    return '$dayTitle · $window';
  }

  /// Selected day label + short date (e.g., `"Today, 2 Jan"`).
  String? get selectedDayFullLabel {
    if (weekSchedule.isEmpty) return null;
    final idx = selectedDayIndex.value.clamp(0, weekSchedule.length - 1);
    final day = weekSchedule[idx];
    return '${day.dayTitle(currentNow)}, ${day.shortDateLabel}';
  }

  @override
  void onInit() {
    super.onInit();
    refreshAddresses();
  }

  /// Fetches saved addresses and evaluates live serviceability for each card.
  Future<void> refreshAddresses() async {
    isLoadingAddresses.value = true;
    try {
      final fetched = await _repository.fetchAddresses();
      addresses.assignAll(fetched);

      // Evaluate serviceability for every saved address in parallel
      final checks = await Future.wait(
        fetched.map(
          (addr) => _repository.checkServiceability(
            latitude: addr.latitude,
            longitude: addr.longitude,
            pincode: addr.pincode,
            areaHint: '${addr.streetColony} ${addr.city}',
            now: currentNow,
          ),
        ),
      );

      final Map<String, ServiceabilityResultModel> nextMap = {};
      for (int i = 0; i < fetched.length; i++) {
        nextMap[fetched[i].id] = checks[i];
      }
      addressServiceability.assignAll(nextMap);

      // Keep current selection if still present; otherwise pick default or first
      final currentId = selectedAddress.value?.id;
      SavedAddressModel? nextSelected;
      if (currentId != null) {
        nextSelected = fetched.firstWhereOrNull((a) => a.id == currentId);
      }
      nextSelected ??=
          fetched.firstWhereOrNull((a) => a.isDefault) ?? fetched.firstOrNull;

      if (nextSelected != null) {
        await selectAddress(nextSelected, showFeedback: false);
      } else {
        selectedAddress.value = null;
        activeServiceability.value = null;
        weekSchedule.clear();
        selectedSlot.value = null;
      }
    } finally {
      isLoadingAddresses.value = false;
    }
  }

  /// Checks serviceability for any raw coordinate/pincode (e.g., map drag).
  Future<ServiceabilityResultModel> checkPinServiceability({
    required double latitude,
    required double longitude,
    required String pincode,
    String? areaHint,
  }) {
    return _repository.checkServiceability(
      latitude: latitude,
      longitude: longitude,
      pincode: pincode,
      areaHint: areaHint,
      now: currentNow,
    );
  }

  /// Selects an address, updates Home header + legacy LocationService + slot grid.
  Future<void> selectAddress(
    SavedAddressModel address, {
    bool showFeedback = false,
  }) async {
    selectedAddress.value = address;
    final cached = addressServiceability[address.id];
    final result = cached ??
        await _repository.checkServiceability(
          latitude: address.latitude,
          longitude: address.longitude,
          pincode: address.pincode,
          areaHint: '${address.streetColony} ${address.city}',
          now: currentNow,
        );

    addressServiceability[address.id] = result;
    activeServiceability.value = result;

    // Keep legacy LocationService synchronized if registered
    if (Get.isRegistered<LocationService>()) {
      final legacy = Get.find<LocationService>();
      legacy.selectedArea.value = address.shortHeaderTitle;
      legacy.selectedCity.value =
          '${address.streetColony}, ${address.city}, ${address.state}';
      legacy.selectedLat.value = address.latitude;
      legacy.selectedLng.value = address.longitude;
    }

    if (result.isServiceable && result.zoneId != null) {
      await loadSlotsForZone(
        result.zoneId!,
        durationMins: serviceDurationMins.value,
      );
    } else {
      weekSchedule.clear();
      selectedSlot.value = null;
      selectedDayIndex.value = 0;
    }

    if (showFeedback) {
      Get.snackbar(
        result.isServiceable ? 'Service Location Updated' : 'Area Coming Soon',
        result.isServiceable
            ? '${address.displayLabel} selected · Next slot ${result.earliestSlotLabel ?? 'available'}'
            : 'We\'re not live in ${address.city.isNotEmpty ? address.city : address.displayLabel} yet.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: result.isServiceable
            ? const Color(0xFF0F766E)
            : const Color(0xFFB45309),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 2),
      );
    }
  }

  /// Adds a new address via `POST /api/v1/addresses`, checks serviceability,
  /// and activates it immediately.
  Future<SavedAddressModel> addAddress(SavedAddressModel draft) async {
    final created = await _repository.createAddress(draft);
    await refreshAddresses();
    final updated =
        addresses.firstWhereOrNull((a) => a.id == created.id) ?? created;
    await selectAddress(updated, showFeedback: false);
    return updated;
  }

  /// Updates an existing address via `PUT /api/v1/addresses/:id`.
  Future<SavedAddressModel> updateAddress(SavedAddressModel draft) async {
    final saved = await _repository.updateAddress(draft);
    await refreshAddresses();
    final updated =
        addresses.firstWhereOrNull((a) => a.id == saved.id) ?? saved;
    await selectAddress(updated, showFeedback: false);
    return updated;
  }

  /// Marks an address as the default address.
  Future<void> setDefaultAddress(String addressId) async {
    final target = addresses.firstWhereOrNull((a) => a.id == addressId);
    if (target == null) return;
    await _repository.updateAddress(target.copyWith(isDefault: true));
    await refreshAddresses();
  }

  /// Deletes an address via `DELETE /api/v1/addresses/:id`.
  Future<void> deleteAddress(String addressId) async {
    await _repository.deleteAddress(addressId);
    addressServiceability.remove(addressId);
    await refreshAddresses();
  }

  /// Uses GPS via [LocationService] when available, falling back gracefully
  /// without crashing when GPS permissions or native plugins are unavailable.
  Future<bool> useCurrentGpsLocation() async {
    isLocatingGps.value = true;
    try {
      double lat = 25.6127;
      double lng = 85.1186;

      if (Get.isRegistered<LocationService>()) {
        try {
          final legacy = Get.find<LocationService>();
          final ok = await legacy.useCurrentGpsLocation();
          if (ok &&
              legacy.selectedLat.value != null &&
              legacy.selectedLng.value != null) {
            lat = legacy.selectedLat.value!;
            lng = legacy.selectedLng.value!;
          }
        } catch (_) {
          // Graceful fallback to reverse-geocoded serviceable demo coordinates
        }
      }

      final place = await _repository.reverseGeocodePin(
        latitude: lat,
        longitude: lng,
      );

      final gpsAddress = SavedAddressModel(
        id: 'addr_gps_current',
        label: 'Other',
        customLabel: 'Current Location',
        houseFlatFloor: 'GPS Pin',
        streetColony: place.streetColony,
        landmark: place.landmark,
        city: place.city,
        state: place.state,
        pincode: place.pincode,
        latitude: place.latitude,
        longitude: place.longitude,
        isDefault: false,
      );

      final existing =
          addresses.firstWhereOrNull((a) => a.id == gpsAddress.id);
      if (existing != null) {
        await updateAddress(gpsAddress);
      } else {
        await addAddress(gpsAddress);
      }
      return true;
    } catch (_) {
      return false;
    } finally {
      isLocatingGps.value = false;
    }
  }

  /// Captures waitlist demand via `POST /api/v1/serviceability/notify-me`.
  Future<WaitlistNotifyResult?> notifyMeWhenLive({
    required double latitude,
    required double longitude,
    required String pincode,
    required String areaLabel,
    String? contactPhone,
    bool showSnackbar = true,
  }) async {
    final key = '${pincode.trim()}_${areaLabel.trim().toLowerCase()}';
    isSubmittingWaitlist.value = true;
    try {
      final result = await _repository.notifyMeWhenServiceable(
        latitude: latitude,
        longitude: longitude,
        pincode: pincode,
        areaLabel: areaLabel,
        contactPhone: contactPhone,
      );
      notifiedWaitlistKeys.add(key);

      if (showSnackbar) {
        Get.snackbar(
          'Waitlist Confirmed',
          result.message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF0F766E),
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
          duration: const Duration(seconds: 3),
        );
      }
      return result;
    } finally {
      isSubmittingWaitlist.value = false;
    }
  }

  bool isAreaNotified(String pincode, String areaLabel) {
    final key = '${pincode.trim()}_${areaLabel.trim().toLowerCase()}';
    return notifiedWaitlistKeys.contains(key);
  }

  /// Updates the estimated service duration from Cart and refreshes slot windows.
  void updateServiceDuration(int minutes) {
    final normalized = minutes > 0 ? minutes : 60;
    if (serviceDurationMins.value == normalized) return;
    serviceDurationMins.value = normalized;
    final zoneId = activeServiceability.value?.zoneId;
    if (zoneId != null && isCurrentAddressServiceable) {
      loadSlotsForZone(zoneId, durationMins: normalized, preserveSelection: true);
    }
  }

  /// Loads a 7-day schedule for [zoneId] and enforces minimum lead time.
  /// Automatically pre-selects Tomorrow (and its earliest slot) when Today
  /// has no selectable slots remaining.
  Future<void> loadSlotsForZone(
    String zoneId, {
    int? durationMins,
    bool preserveSelection = false,
  }) async {
    isLoadingSlots.value = true;
    try {
      final now = currentNow;
      final baseDate = DateTime(now.year, now.month, now.day);
      final effectiveDuration = durationMins ?? serviceDurationMins.value;

      final previousSlotId = preserveSelection ? selectedSlot.value?.slotId : null;

      final days = await Future.wait(
        List.generate(SlotAvailabilityCalculator.defaultScheduleDays, (offset) {
          final target = baseDate.add(Duration(days: offset));
          return _repository.fetchSlotsForDate(
            zoneId: zoneId,
            date: target,
            serviceDurationMins: effectiveDuration,
            now: now,
            leadTimeMinutes: leadTimeMinutes,
          );
        }),
      );

      weekSchedule.assignAll(days);

      // Re-match previous selection if still valid
      if (previousSlotId != null) {
        for (int i = 0; i < days.length; i++) {
          final match = days[i].slots.firstWhereOrNull(
                (s) => s.slotId == previousSlotId && s.isSelectable,
              );
          if (match != null) {
            selectedDayIndex.value = i;
            selectedSlot.value = match;
            return;
          }
        }
      }

      // Smart Lead-Time Auto-Selection (Tomorrow if Today is empty/past)
      final initial = SlotAvailabilityCalculator.resolveInitialSelection(days);
      selectedDayIndex.value = initial.dayIndex;
      selectedSlot.value = initial.slot;
    } finally {
      isLoadingSlots.value = false;
    }
  }

  /// Switches the active date tab inside the Slot Picker bottom sheet.
  void selectDay(int index) {
    if (index < 0 || index >= weekSchedule.length) return;
    selectedDayIndex.value = index;
    final day = weekSchedule[index];
    final current = selectedSlot.value;
    final stillInDay =
        current != null && day.slots.any((s) => s.slotId == current.slotId);
    if (!stillInDay) {
      selectedSlot.value = day.earliestAvailableSlot;
    }
  }

  /// Selects a specific available slot. Ignores `past` or `full` slots safely.
  void selectSlot(TimeSlotModel slot) {
    if (!slot.isSelectable) return;
    selectedSlot.value = slot;
    final dayIdx = weekSchedule.indexWhere(
      (d) => d.slots.any((s) => s.slotId == slot.slotId),
    );
    if (dayIdx >= 0) {
      selectedDayIndex.value = dayIdx;
    }
  }

  /// 1-tap Express selection of the earliest available slot across the week.
  void selectEarliestAvailableSlot() {
    final earliest = earliestAvailableSlotSummary;
    if (earliest == null) return;
    selectedDayIndex.value = earliest.dayIndex;
    selectedSlot.value = earliest.slot;
  }

  /// Clears slot selection (handy for testing Checkout Validation Gate).
  void clearSelectedSlot() {
    selectedSlot.value = null;
  }

  /// Proxy autocomplete search for Add / Edit Address screen.
  Future<List<LocationSearchSuggestion>> searchAddressSuggestions(String query) {
    return _repository.searchAddressSuggestions(query);
  }

  /// Proxy reverse geocoding for dragged map pin.
  Future<LocationSearchSuggestion> reverseGeocodePin({
    required double latitude,
    required double longitude,
  }) {
    return _repository.reverseGeocodePin(
      latitude: latitude,
      longitude: longitude,
    );
  }
}
