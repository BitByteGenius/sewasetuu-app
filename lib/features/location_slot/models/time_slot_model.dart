import 'package:intl/intl.dart';

/// Day part grouping used inside the Smart Slot Picker grid.
enum SlotPeriod {
  morning,
  afternoon,
  evening;

  String get displayLabel => switch (this) {
        SlotPeriod.morning => 'Morning',
        SlotPeriod.afternoon => 'Afternoon',
        SlotPeriod.evening => 'Evening',
      };

  String get rangeLabel => switch (this) {
        SlotPeriod.morning => '8 AM – 12 PM',
        SlotPeriod.afternoon => '12 PM – 4 PM',
        SlotPeriod.evening => '4 PM – 8 PM',
      };

  String get headerLabel => '$displayLabel ($rangeLabel)';

  static SlotPeriod fromName(String? value) {
    return SlotPeriod.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SlotPeriod.morning,
    );
  }
}

/// Real-time dispatch availability status for a time slot.
enum SlotAvailability {
  available,
  fillingFast,
  full,
  past;

  bool get isSelectable =>
      this == SlotAvailability.available ||
      this == SlotAvailability.fillingFast;

  static SlotAvailability fromName(String? value) {
    return SlotAvailability.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SlotAvailability.available,
    );
  }
}

/// Individual selectable service arrival slot.
class TimeSlotModel {
  final String slotId;
  final DateTime startTime;
  final DateTime endTime;
  final SlotPeriod period;
  final SlotAvailability status;
  final int remainingCapacity;
  final bool isExpress;

  const TimeSlotModel({
    required this.slotId,
    required this.startTime,
    required this.endTime,
    required this.period,
    required this.status,
    required this.remainingCapacity,
    this.isExpress = false,
  });

  bool get isSelectable => status.isSelectable && remainingCapacity > 0;

  /// Formatted start time chip label (e.g., `"09:00 AM"`).
  String get startTimeLabel => DateFormat('hh:mm a').format(startTime);

  /// Formatted end time label (e.g., `"10:30 AM"`).
  String get endTimeLabel => DateFormat('hh:mm a').format(endTime);

  /// Compact start-time window adjusted to service duration if provided.
  String formattedWindow({int? serviceDurationMins}) {
    final effectiveEnd = serviceDurationMins != null && serviceDurationMins > 0
        ? startTime.add(Duration(minutes: serviceDurationMins))
        : endTime;
    final startStr = DateFormat('h:mm a').format(startTime);
    final endStr = DateFormat('h:mm a').format(effectiveEnd);
    return '$startStr – $endStr';
  }

  TimeSlotModel copyWith({
    String? slotId,
    DateTime? startTime,
    DateTime? endTime,
    SlotPeriod? period,
    SlotAvailability? status,
    int? remainingCapacity,
    bool? isExpress,
  }) {
    return TimeSlotModel(
      slotId: slotId ?? this.slotId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      period: period ?? this.period,
      status: status ?? this.status,
      remainingCapacity: remainingCapacity ?? this.remainingCapacity,
      isExpress: isExpress ?? this.isExpress,
    );
  }

  factory TimeSlotModel.fromJson(Map<String, dynamic> json) {
    return TimeSlotModel(
      slotId: json['slotId']?.toString() ?? '',
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
      period: SlotPeriod.fromName(json['period']?.toString()),
      status: SlotAvailability.fromName(json['status']?.toString()),
      remainingCapacity: (json['remainingCapacity'] as num?)?.toInt() ?? 0,
      isExpress: json['isExpress'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'slotId': slotId,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime.toIso8601String(),
        'period': period.name,
        'status': status.name,
        'remainingCapacity': remainingCapacity,
        'isExpress': isExpress,
      };
}

/// Collection of time slots for a single calendar date.
class DaySlotScheduleModel {
  final DateTime date;
  final List<TimeSlotModel> slots;

  const DaySlotScheduleModel({
    required this.date,
    required this.slots,
  });

  bool get hasAvailableSlot => slots.any((s) => s.isSelectable);

  TimeSlotModel? get earliestAvailableSlot {
    for (final slot in slots) {
      if (slot.isSelectable) return slot;
    }
    return null;
  }

  bool isSameDay(DateTime other) =>
      date.year == other.year &&
      date.month == other.month &&
      date.day == other.day;

  bool isToday(DateTime now) => isSameDay(now);

  bool isTomorrow(DateTime now) =>
      isSameDay(DateTime(now.year, now.month, now.day + 1));

  /// Top label on the 7-day horizontal date card (`Today`, `Tomorrow`, or weekday).
  String dayTitle(DateTime now) {
    if (isToday(now)) return 'Today';
    if (isTomorrow(now)) return 'Tomorrow';
    return DateFormat('EEE').format(date);
  }

  /// Short date subtitle (e.g., `"2 Jan"`).
  String get shortDateLabel => DateFormat('d MMM').format(date);

  List<TimeSlotModel> slotsForPeriod(SlotPeriod period) =>
      slots.where((s) => s.period == period).toList(growable: false);

  factory DaySlotScheduleModel.fromJson(Map<String, dynamic> json) {
    final rawSlots = json['slots'] as List<dynamic>? ?? const [];
    return DaySlotScheduleModel(
      date: DateTime.parse(json['date'] as String),
      slots: rawSlots
          .map((e) => TimeSlotModel.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'slots': slots.map((s) => s.toJson()).toList(growable: false),
      };
}
