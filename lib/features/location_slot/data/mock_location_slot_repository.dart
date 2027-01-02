import 'dart:math' as math;

import '../models/location_search_suggestion.dart';
import '../models/saved_address_model.dart';
import '../models/serviceability_result_model.dart';
import '../models/slot_availability_calculator.dart';
import '../models/time_slot_model.dart';
import 'location_slot_repository.dart';

/// In-memory mock implementation of [LocationSlotRepository] covering both
/// serviceable zones (Patna, Danapur, Boring Road, Kankarbagh, Guwahati) and
/// one unserviceable test area (`801103` / Bihta Outskirts).
// TODO: Swap with live REST/Geospatial API
class MockLocationSlotRepository implements LocationSlotRepository {
  final List<SavedAddressModel> _addresses = [
    const SavedAddressModel(
      id: 'addr_home_patna',
      label: 'Home',
      houseFlatFloor: 'Flat 302, Shanti Enclave',
      streetColony: 'Boring Road, Sri Krishna Puri',
      landmark: 'Near Boring Road Crossing',
      city: 'Patna',
      state: 'Bihar',
      pincode: '800001',
      latitude: 25.6127,
      longitude: 85.1186,
      isDefault: true,
    ),
    const SavedAddressModel(
      id: 'addr_work_ghy',
      label: 'Work',
      houseFlatFloor: '4th Floor, Brahmaputra Hub',
      streetColony: 'Christian Basti, GS Road',
      landmark: 'Opposite Central Mall',
      city: 'Guwahati',
      state: 'Assam',
      pincode: '781005',
      latitude: 26.1508,
      longitude: 91.7770,
      isDefault: false,
    ),
    const SavedAddressModel(
      id: 'addr_other_unserv',
      label: 'Other',
      customLabel: 'Bihta Outskirts',
      houseFlatFloor: 'Plot 14, Green Acres',
      streetColony: 'Bihta Outskirts, NH-30',
      landmark: 'Near Canal Bridge',
      city: 'Bihta',
      state: 'Bihar',
      pincode: '801103',
      latitude: 25.5612,
      longitude: 84.8615,
      isDefault: false,
    ),
  ];

  final List<Map<String, dynamic>> _waitlistEntries = [];
  int _nextId = 100;

  static const Set<String> _unserviceablePincodes = {'801103', '801109', '844101'};

  static const List<LocationSearchSuggestion> _mockPlaces = [
    LocationSearchSuggestion(
      title: 'Boring Road Crossing',
      subtitle: 'Sri Krishna Puri, Patna, Bihar 800001',
      streetColony: 'Boring Road, Sri Krishna Puri',
      city: 'Patna',
      state: 'Bihar',
      pincode: '800001',
      latitude: 25.6127,
      longitude: 85.1186,
      landmark: 'Boring Road Crossing',
    ),
    LocationSearchSuggestion(
      title: 'Kankarbagh Main Road',
      subtitle: 'Kankarbagh, Patna, Bihar 800020',
      streetColony: 'Kankarbagh Main Road',
      city: 'Patna',
      state: 'Bihar',
      pincode: '800020',
      latitude: 25.5985,
      longitude: 85.1574,
      landmark: 'Near Kendriya Vidyalaya',
    ),
    LocationSearchSuggestion(
      title: 'Danapur Cantt',
      subtitle: 'Saguna More, Danapur, Patna, Bihar 801503',
      streetColony: 'Saguna More, Danapur',
      city: 'Danapur',
      state: 'Bihar',
      pincode: '801503',
      latitude: 25.6223,
      longitude: 85.0439,
      landmark: 'Saguna More Flyover',
    ),
    LocationSearchSuggestion(
      title: 'Patna Junction Area',
      subtitle: 'Fraser Road, Patna, Bihar 800001',
      streetColony: 'Fraser Road, Station Area',
      city: 'Patna',
      state: 'Bihar',
      pincode: '800001',
      latitude: 25.6022,
      longitude: 85.1376,
      landmark: 'Dakbunglow Chowk',
    ),
    LocationSearchSuggestion(
      title: 'Christian Basti',
      subtitle: 'GS Road, Guwahati, Assam 781005',
      streetColony: 'Christian Basti, GS Road',
      city: 'Guwahati',
      state: 'Assam',
      pincode: '781005',
      latitude: 26.1508,
      longitude: 91.7770,
      landmark: 'Central Mall',
    ),
    LocationSearchSuggestion(
      title: 'Kamakhya Gate',
      subtitle: 'Maligaon, Guwahati, Assam 781009',
      streetColony: 'Kamakhya Gate, Maligaon',
      city: 'Guwahati',
      state: 'Assam',
      pincode: '781009',
      latitude: 26.1557,
      longitude: 91.7088,
      landmark: 'Kamakhya Temple Road',
    ),
    LocationSearchSuggestion(
      title: 'Bihta Outskirts',
      subtitle: 'NH-30 Rural Belt, Bihta, Bihar 801103',
      streetColony: 'Bihta Outskirts, NH-30',
      city: 'Bihta',
      state: 'Bihar',
      pincode: '801103',
      latitude: 25.5612,
      longitude: 84.8615,
      landmark: 'Canal Bridge',
    ),
  ];

  /// Exposed for testing/verification of submitted waitlist requests.
  List<Map<String, dynamic>> get waitlistEntries =>
      List.unmodifiable(_waitlistEntries);

  @override
  Future<List<SavedAddressModel>> fetchAddresses() async {
    return List<SavedAddressModel>.unmodifiable(_addresses);
  }

  @override
  Future<SavedAddressModel> createAddress(SavedAddressModel address) async {
    final assignedId = address.id.isNotEmpty
        ? address.id
        : 'addr_${++_nextId}_${DateTime.now().millisecondsSinceEpoch}';
    final shouldBeDefault = address.isDefault || _addresses.isEmpty;

    if (shouldBeDefault) {
      for (int i = 0; i < _addresses.length; i++) {
        if (_addresses[i].isDefault) {
          _addresses[i] = _addresses[i].copyWith(isDefault: false);
        }
      }
    }

    final created = address.copyWith(id: assignedId, isDefault: shouldBeDefault);
    _addresses.insert(0, created);
    return created;
  }

  @override
  Future<SavedAddressModel> updateAddress(SavedAddressModel address) async {
    final index = _addresses.indexWhere((a) => a.id == address.id);
    if (index == -1) {
      return createAddress(address);
    }

    if (address.isDefault) {
      for (int i = 0; i < _addresses.length; i++) {
        if (_addresses[i].isDefault && i != index) {
          _addresses[i] = _addresses[i].copyWith(isDefault: false);
        }
      }
    }

    _addresses[index] = address;
    return address;
  }

  @override
  Future<void> deleteAddress(String addressId) async {
    final index = _addresses.indexWhere((a) => a.id == addressId);
    if (index == -1) return;
    final wasDefault = _addresses[index].isDefault;
    _addresses.removeAt(index);
    if (wasDefault && _addresses.isNotEmpty) {
      _addresses[0] = _addresses[0].copyWith(isDefault: true);
    }
  }

  @override
  Future<ServiceabilityResultModel> checkServiceability({
    required double latitude,
    required double longitude,
    required String pincode,
    String? areaHint,
    DateTime? now,
  }) async {
    final cleanPin = pincode.trim();
    final hint = (areaHint ?? '').toLowerCase();
    final effectiveNow = now ?? DateTime.now();

    final isExplicitTestUnserviceable =
        _unserviceablePincodes.contains(cleanPin) ||
            hint.contains('bihta') ||
            hint.contains('outskirts') ||
            hint.contains('unserviceable');

    if (isExplicitTestUnserviceable) {
      return const ServiceabilityResultModel(
        isServiceable: false,
        zoneId: null,
        zoneName: null,
        earliestSlotLabel: null,
        unserviceableMessage:
            'We are not live in this area yet. Tap Notify Me to get early access!',
      );
    }

    // Check Patna / Danapur / Boring Road / Kankarbagh cluster
    final inPatnaPincode = cleanPin.startsWith('800') || cleanPin == '801503';
    final inPatnaGeo = (latitude >= 25.55 && latitude <= 25.67) &&
        (longitude >= 85.00 && longitude <= 85.22);
    final inPatnaName = hint.contains('patna') ||
        hint.contains('danapur') ||
        hint.contains('boring road') ||
        hint.contains('kankarbagh') ||
        hint.contains('fraser');

    if (inPatnaPincode || inPatnaGeo || inPatnaName) {
      final zoneId = _resolvePatnaZoneId(cleanPin, hint);
      final zoneName = _resolvePatnaZoneName(zoneId);
      final week = SlotAvailabilityCalculator.generateWeekSchedule(
        now: effectiveNow,
        zoneId: zoneId,
      );
      final earliest =
          SlotAvailabilityCalculator.formatEarliestSlotLabel(week, effectiveNow);
      return ServiceabilityResultModel(
        isServiceable: true,
        zoneId: zoneId,
        zoneName: zoneName,
        earliestSlotLabel: earliest ?? 'Tomorrow, 8:00 AM',
      );
    }

    // Check Guwahati cluster
    final inGuwahatiPincode = cleanPin.startsWith('781');
    final inGuwahatiGeo = (latitude >= 26.08 && latitude <= 26.22) &&
        (longitude >= 91.64 && longitude <= 91.85);
    final inGuwahatiName = hint.contains('guwahati') ||
        hint.contains('christian basti') ||
        hint.contains('kamakhya') ||
        hint.contains('gs road');

    if (inGuwahatiPincode || inGuwahatiGeo || inGuwahatiName) {
      const zoneId = 'zone_ghy_central';
      final week = SlotAvailabilityCalculator.generateWeekSchedule(
        now: effectiveNow,
        zoneId: zoneId,
      );
      final earliest =
          SlotAvailabilityCalculator.formatEarliestSlotLabel(week, effectiveNow);
      return ServiceabilityResultModel(
        isServiceable: true,
        zoneId: zoneId,
        zoneName: 'Guwahati Central',
        earliestSlotLabel: earliest ?? 'Tomorrow, 8:00 AM',
      );
    }

    return const ServiceabilityResultModel(
      isServiceable: false,
      zoneId: null,
      zoneName: null,
      earliestSlotLabel: null,
      unserviceableMessage:
          'We are expanding fast, but this location is outside our active service zone.',
    );
  }

  String _resolvePatnaZoneId(String pin, String hint) {
    if (pin == '801503' || hint.contains('danapur')) return 'zone_patna_danapur';
    if (pin == '800020' || hint.contains('kankarbagh')) {
      return 'zone_patna_kankarbagh';
    }
    return 'zone_patna_boring';
  }

  String _resolvePatnaZoneName(String zoneId) => switch (zoneId) {
        'zone_patna_danapur' => 'Danapur Hub',
        'zone_patna_kankarbagh' => 'Kankarbagh Hub',
        _ => 'Boring Road Hub',
      };

  @override
  Future<WaitlistNotifyResult> notifyMeWhenServiceable({
    required double latitude,
    required double longitude,
    required String pincode,
    required String areaLabel,
    String? contactPhone,
  }) async {
    final requestId = 'wl_${DateTime.now().millisecondsSinceEpoch}';
    _waitlistEntries.add({
      'requestId': requestId,
      'latitude': latitude,
      'longitude': longitude,
      'pincode': pincode,
      'areaLabel': areaLabel,
      'contactPhone': contactPhone,
      'createdAt': DateTime.now().toIso8601String(),
    });
    return WaitlistNotifyResult(
      requestId: requestId,
      areaLabel: areaLabel,
      pincode: pincode,
      message:
          'You\'re on the list! We\'ll notify you as soon as we launch in $areaLabel.',
    );
  }

  @override
  Future<DaySlotScheduleModel> fetchSlotsForDate({
    required String zoneId,
    required DateTime date,
    required int serviceDurationMins,
    DateTime? now,
    int leadTimeMinutes = SlotAvailabilityCalculator.defaultLeadTimeMinutes,
  }) async {
    final effectiveNow = now ?? DateTime.now();
    final today = DateTime(effectiveNow.year, effectiveNow.month, effectiveNow.day);
    final target = DateTime(date.year, date.month, date.day);
    final dayOffset = target.difference(today).inDays.clamp(0, 30);

    return SlotAvailabilityCalculator.buildDaySchedule(
      now: effectiveNow,
      targetDate: target,
      zoneId: zoneId,
      leadTimeMinutes: leadTimeMinutes,
      serviceDurationMins: serviceDurationMins,
      dayOffset: dayOffset,
    );
  }

  @override
  Future<List<LocationSearchSuggestion>> searchAddressSuggestions(
    String query,
  ) async {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return _mockPlaces;

    return _mockPlaces.where((place) {
      return place.title.toLowerCase().contains(trimmed) ||
          place.subtitle.toLowerCase().contains(trimmed) ||
          place.pincode.contains(trimmed) ||
          place.city.toLowerCase().contains(trimmed);
    }).toList(growable: false);
  }

  @override
  Future<LocationSearchSuggestion> reverseGeocodePin({
    required double latitude,
    required double longitude,
  }) async {
    LocationSearchSuggestion nearest = _mockPlaces.first;
    double bestDist = double.infinity;

    for (final place in _mockPlaces) {
      final dLat = place.latitude - latitude;
      final dLng = place.longitude - longitude;
      final dist = math.sqrt(dLat * dLat + dLng * dLng);
      if (dist < bestDist) {
        bestDist = dist;
        nearest = place;
      }
    }

    return LocationSearchSuggestion(
      title: nearest.title,
      subtitle: nearest.subtitle,
      streetColony: nearest.streetColony,
      city: nearest.city,
      state: nearest.state,
      pincode: nearest.pincode,
      latitude: latitude,
      longitude: longitude,
      landmark: nearest.landmark,
    );
  }
}
