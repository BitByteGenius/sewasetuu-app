/// Result returned by `POST /api/v1/serviceability/check`.
class ServiceabilityResultModel {
  final bool isServiceable;
  final String? zoneId;
  final String? zoneName;
  final String? earliestSlotLabel;
  final String? unserviceableMessage;

  const ServiceabilityResultModel({
    required this.isServiceable,
    this.zoneId,
    this.zoneName,
    this.earliestSlotLabel,
    this.unserviceableMessage,
  });

  factory ServiceabilityResultModel.fromJson(Map<String, dynamic> json) {
    return ServiceabilityResultModel(
      isServiceable: json['isServiceable'] as bool? ?? false,
      zoneId: json['zoneId']?.toString(),
      zoneName: json['zoneName']?.toString(),
      earliestSlotLabel: json['earliestSlotLabel']?.toString(),
      unserviceableMessage: json['unserviceableMessage']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'isServiceable': isServiceable,
        'zoneId': zoneId,
        'zoneName': zoneName,
        'earliestSlotLabel': earliestSlotLabel,
        'unserviceableMessage': unserviceableMessage,
      };
}
