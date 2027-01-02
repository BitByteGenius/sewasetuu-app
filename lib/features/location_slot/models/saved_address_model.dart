/// Represents a user-saved service address with coordinates and optional
/// receiver details for "Booking for someone else" orders.
class SavedAddressModel {
  final String id;
  final String label; // "Home", "Work", "Other"
  final String? customLabel;
  final String houseFlatFloor;
  final String streetColony;
  final String? landmark;
  final String city;
  final String state;
  final String pincode;
  final double latitude;
  final double longitude;
  final String? receiverName;
  final String? receiverPhone;
  final bool isDefault;

  const SavedAddressModel({
    required this.id,
    required this.label,
    this.customLabel,
    required this.houseFlatFloor,
    required this.streetColony,
    this.landmark,
    required this.city,
    required this.state,
    required this.pincode,
    required this.latitude,
    required this.longitude,
    this.receiverName,
    this.receiverPhone,
    this.isDefault = false,
  });

  /// Display title used on Saved Address cards (e.g., `"Home"`, `"Work"`, or custom label).
  String get displayLabel {
    if (label.toLowerCase() == 'other' &&
        customLabel != null &&
        customLabel!.trim().isNotEmpty) {
      return customLabel!.trim();
    }
    return label.trim().isNotEmpty ? label.trim() : 'Other';
  }

  /// Short label for the Home top-left location header.
  /// Returns `"Home"`, `"Work"`, or the area/city name when `"Other"`.
  String get shortHeaderTitle {
    final normalized = label.trim().toLowerCase();
    if (normalized == 'home') return 'Home';
    if (normalized == 'work') return 'Work';
    if (customLabel != null && customLabel!.trim().isNotEmpty) {
      return customLabel!.trim();
    }
    final firstColonyToken = streetColony.split(',').first.trim();
    if (firstColonyToken.isNotEmpty) return firstColonyToken;
    return city.trim().isNotEmpty ? city.trim() : 'Location';
  }

  /// Single-line compact address string for headers and checkout cards.
  String get formattedSingleLine {
    String? sanitizedLandmark;
    if (landmark != null && landmark!.trim().isNotEmpty) {
      final raw = landmark!.trim();
      final startsWithNear = raw.toLowerCase().startsWith('near ') ||
          raw.toLowerCase() == 'near';
      sanitizedLandmark = startsWithNear ? raw : 'Near $raw';
    }

    final parts = <String>[
      if (houseFlatFloor.trim().isNotEmpty) houseFlatFloor.trim(),
      if (streetColony.trim().isNotEmpty) streetColony.trim(),
      if (sanitizedLandmark != null) sanitizedLandmark,
      if (city.trim().isNotEmpty) city.trim(),
      if (pincode.trim().isNotEmpty) pincode.trim(),
    ];
    return parts.join(', ');
  }

  /// Whether this booking is intended for another recipient.
  bool get isForSomeoneElse =>
      (receiverName != null && receiverName!.trim().isNotEmpty) ||
      (receiverPhone != null && receiverPhone!.trim().isNotEmpty);

  SavedAddressModel copyWith({
    String? id,
    String? label,
    String? customLabel,
    bool clearCustomLabel = false,
    String? houseFlatFloor,
    String? streetColony,
    String? landmark,
    bool clearLandmark = false,
    String? city,
    String? state,
    String? pincode,
    double? latitude,
    double? longitude,
    String? receiverName,
    bool clearReceiverName = false,
    String? receiverPhone,
    bool clearReceiverPhone = false,
    bool? isDefault,
  }) {
    return SavedAddressModel(
      id: id ?? this.id,
      label: label ?? this.label,
      customLabel: clearCustomLabel ? null : (customLabel ?? this.customLabel),
      houseFlatFloor: houseFlatFloor ?? this.houseFlatFloor,
      streetColony: streetColony ?? this.streetColony,
      landmark: clearLandmark ? null : (landmark ?? this.landmark),
      city: city ?? this.city,
      state: state ?? this.state,
      pincode: pincode ?? this.pincode,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      receiverName:
          clearReceiverName ? null : (receiverName ?? this.receiverName),
      receiverPhone:
          clearReceiverPhone ? null : (receiverPhone ?? this.receiverPhone),
      isDefault: isDefault ?? this.isDefault,
    );
  }

  factory SavedAddressModel.fromJson(Map<String, dynamic> json) {
    return SavedAddressModel(
      id: json['id']?.toString() ?? '',
      label: json['label']?.toString() ?? 'Other',
      customLabel: json['customLabel']?.toString(),
      houseFlatFloor: json['houseFlatFloor']?.toString() ?? '',
      streetColony: json['streetColony']?.toString() ?? '',
      landmark: json['landmark']?.toString(),
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      pincode: json['pincode']?.toString() ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      receiverName: json['receiverName']?.toString(),
      receiverPhone: json['receiverPhone']?.toString(),
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'customLabel': customLabel,
        'houseFlatFloor': houseFlatFloor,
        'streetColony': streetColony,
        'landmark': landmark,
        'city': city,
        'state': state,
        'pincode': pincode,
        'latitude': latitude,
        'longitude': longitude,
        'receiverName': receiverName,
        'receiverPhone': receiverPhone,
        'isDefault': isDefault,
      };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SavedAddressModel &&
        other.id == id &&
        other.label == label &&
        other.customLabel == customLabel &&
        other.houseFlatFloor == houseFlatFloor &&
        other.streetColony == streetColony &&
        other.landmark == landmark &&
        other.city == city &&
        other.state == state &&
        other.pincode == pincode &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.receiverName == receiverName &&
        other.receiverPhone == receiverPhone &&
        other.isDefault == isDefault;
  }

  @override
  int get hashCode => Object.hash(
        id,
        label,
        customLabel,
        houseFlatFloor,
        streetColony,
        landmark,
        city,
        state,
        pincode,
        latitude,
        longitude,
        receiverName,
        receiverPhone,
        isDefault,
      );
}
