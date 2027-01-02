/// Mock/API autocomplete suggestion returned while searching inside the
/// Add / Edit Address map preview screen.
class LocationSearchSuggestion {
  final String title;
  final String subtitle;
  final String streetColony;
  final String city;
  final String state;
  final String pincode;
  final double latitude;
  final double longitude;
  final String? landmark;

  const LocationSearchSuggestion({
    required this.title,
    required this.subtitle,
    required this.streetColony,
    required this.city,
    required this.state,
    required this.pincode,
    required this.latitude,
    required this.longitude,
    this.landmark,
  });

  factory LocationSearchSuggestion.fromJson(Map<String, dynamic> json) {
    return LocationSearchSuggestion(
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
      streetColony: json['streetColony']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      pincode: json['pincode']?.toString() ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      landmark: json['landmark']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'subtitle': subtitle,
        'streetColony': streetColony,
        'city': city,
        'state': state,
        'pincode': pincode,
        'latitude': latitude,
        'longitude': longitude,
        'landmark': landmark,
      };
}
