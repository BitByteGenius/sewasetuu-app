import '../models/location_search_suggestion.dart';
import '../models/saved_address_model.dart';
import '../models/serviceability_result_model.dart';
import '../models/time_slot_model.dart';

/// Response returned by `POST /api/v1/serviceability/notify-me`.
class WaitlistNotifyResult {
  final String requestId;
  final String areaLabel;
  final String pincode;
  final String message;

  const WaitlistNotifyResult({
    required this.requestId,
    required this.areaLabel,
    required this.pincode,
    required this.message,
  });

  factory WaitlistNotifyResult.fromJson(Map<String, dynamic> json) {
    return WaitlistNotifyResult(
      requestId: json['requestId']?.toString() ?? '',
      areaLabel: json['areaLabel']?.toString() ?? '',
      pincode: json['pincode']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'requestId': requestId,
        'areaLabel': areaLabel,
        'pincode': pincode,
        'message': message,
      };
}

/// API-ready repository contract for Smart Address, Geospatial Serviceability,
/// and Dynamic Slot Scheduling.
///
/// Expected backend endpoints:
/// - `GET    /api/v1/addresses`                              -> [fetchAddresses]
/// - `POST   /api/v1/addresses`                              -> [createAddress]
/// - `PUT    /api/v1/addresses/:id`                          -> [updateAddress]
/// - `DELETE /api/v1/addresses/:id`                          -> [deleteAddress]
/// - `POST   /api/v1/serviceability/check`                   -> [checkServiceability]
/// - `POST   /api/v1/serviceability/notify-me`               -> [notifyMeWhenServiceable]
/// - `GET    /api/v1/slots?zoneId=&date=&serviceDurationMins=` -> [fetchSlotsForDate]
abstract class LocationSlotRepository {
  /// `GET /api/v1/addresses`
  Future<List<SavedAddressModel>> fetchAddresses();

  /// `POST /api/v1/addresses`
  Future<SavedAddressModel> createAddress(SavedAddressModel address);

  /// `PUT /api/v1/addresses/:id`
  Future<SavedAddressModel> updateAddress(SavedAddressModel address);

  /// `DELETE /api/v1/addresses/:id`
  Future<void> deleteAddress(String addressId);

  /// `POST /api/v1/serviceability/check`
  Future<ServiceabilityResultModel> checkServiceability({
    required double latitude,
    required double longitude,
    required String pincode,
    String? areaHint,
    DateTime? now,
  });

  /// `POST /api/v1/serviceability/notify-me`
  Future<WaitlistNotifyResult> notifyMeWhenServiceable({
    required double latitude,
    required double longitude,
    required String pincode,
    required String areaLabel,
    String? contactPhone,
  });

  /// `GET /api/v1/slots?zoneId=&date=&serviceDurationMins=`
  Future<DaySlotScheduleModel> fetchSlotsForDate({
    required String zoneId,
    required DateTime date,
    required int serviceDurationMins,
    DateTime? now,
    int leadTimeMinutes = 60,
  });

  /// Local/API autocomplete helper for the map pin search bar.
  Future<List<LocationSearchSuggestion>> searchAddressSuggestions(String query);

  /// Reverse-geocodes a dragged map pin into street/city/state/pincode metadata.
  Future<LocationSearchSuggestion> reverseGeocodePin({
    required double latitude,
    required double longitude,
  });
}
