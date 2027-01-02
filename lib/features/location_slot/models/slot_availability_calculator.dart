import 'package:intl/intl.dart';
import 'time_slot_model.dart';

/// Selected day & slot pair returned by [SlotAvailabilityCalculator.resolveInitialSelection].
class InitialSlotSelection {
  final int dayIndex;
  final TimeSlotModel? slot;

  const InitialSlotSelection({
    required this.dayIndex,
    required this.slot,
  });
}

/// Pure, deterministic Smart Lead-Time Engine powering the 7-day Slot Picker.
///
/// Rules:
/// - Generates a 7-day schedule starting from `now`.
/// - Enforces a configurable minimum dispatch lead time (default `60 minutes`):
///   any slot starting before `now + leadTimeMinutes` is automatically marked
///   [SlotAvailability.past] (disabled).
/// - If all slots for Today are `past` or `full`, automatically pre-selects
///   Tomorrow (or the earliest upcoming day with an open slot) and its
///   earliest available slot.
class SlotAvailabilityCalculator {
  SlotAvailabilityCalculator._();

  static const int defaultLeadTimeMinutes = 60;
  static const int defaultScheduleDays = 7;

  /// Hourly slot starts from 8 AM to 7 PM (covers Morning, Afternoon, Evening).
  static const List<int> defaultStartHours = [
    8, 9, 10, 11, // Morning (8 AM – 12 PM)
    12, 13, 14, 15, // Afternoon (12 PM – 4 PM)
    16, 17, 18, 19, // Evening (4 PM – 8 PM)
  ];

  static SlotPeriod periodForHour(int hour) {
    if (hour < 12) return SlotPeriod.morning;
    if (hour < 16) return SlotPeriod.afternoon;
    return SlotPeriod.evening;
  }

  /// Generates a single day's slots with lead-time enforcement applied.
  static DaySlotScheduleModel buildDaySchedule({
    required DateTime now,
    required DateTime targetDate,
    required String zoneId,
    int leadTimeMinutes = defaultLeadTimeMinutes,
    int serviceDurationMins = 60,
    int dayOffset = 0,
  }) {
    final dayStart = DateTime(targetDate.year, targetDate.month, targetDate.day);
    final cutoff = now.add(Duration(minutes: leadTimeMinutes));
    final effectiveDuration = serviceDurationMins > 0 ? serviceDurationMins : 60;

    final slots = <TimeSlotModel>[];
    bool expressAssigned = false;

    for (final hour in defaultStartHours) {
      final startTime = DateTime(dayStart.year, dayStart.month, dayStart.day, hour);
      final endTime = startTime.add(Duration(minutes: effectiveDuration));
      final period = periodForHour(hour);
      final dateKey = DateFormat('yyyyMMdd').format(dayStart);
      final slotId = '${zoneId}_${dateKey}_${hour.toString().padLeft(2, '0')}00';

      final isPast = startTime.isBefore(cutoff);
      SlotAvailability status;
      int remainingCapacity;

      if (isPast) {
        status = SlotAvailability.past;
        remainingCapacity = 0;
      } else {
        // Deterministic realistic demand curve for demo/mock schedules.
        final seed = (zoneId.hashCode.abs() + dayOffset * 7 + hour * 3) % 11;
        if (dayOffset == 0 && (hour == 11 || hour == 18) && seed < 6) {
          status = SlotAvailability.full;
          remainingCapacity = 0;
        } else if (seed <= 2 || (dayOffset == 0 && hour == 17)) {
          status = SlotAvailability.fillingFast;
          remainingCapacity = (seed % 2) + 1; // 1 or 2 left
        } else if (seed == 10 && dayOffset == 1) {
          status = SlotAvailability.full;
          remainingCapacity = 0;
        } else {
          status = SlotAvailability.available;
          remainingCapacity = 3 + (seed % 4); // 3 to 6 left
        }
      }

      bool isExpress = false;
      if (!expressAssigned &&
          dayOffset == 0 &&
          status.isSelectable &&
          remainingCapacity > 0) {
        isExpress = true;
        expressAssigned = true;
      }

      slots.add(
        TimeSlotModel(
          slotId: slotId,
          startTime: startTime,
          endTime: endTime,
          period: period,
          status: status,
          remainingCapacity: remainingCapacity,
          isExpress: isExpress,
        ),
      );
    }

    return DaySlotScheduleModel(date: dayStart, slots: slots);
  }

  /// Generates a 7-day schedule starting from [now].
  static List<DaySlotScheduleModel> generateWeekSchedule({
    required DateTime now,
    required String zoneId,
    int leadTimeMinutes = defaultLeadTimeMinutes,
    int serviceDurationMins = 60,
    int days = defaultScheduleDays,
  }) {
    final baseDate = DateTime(now.year, now.month, now.day);
    return List.generate(days, (offset) {
      final targetDate = baseDate.add(Duration(days: offset));
      return buildDaySchedule(
        now: now,
        targetDate: targetDate,
        zoneId: zoneId,
        leadTimeMinutes: leadTimeMinutes,
        serviceDurationMins: serviceDurationMins,
        dayOffset: offset,
      );
    });
  }

  /// Re-applies the minimum dispatch lead-time cutoff to any existing slot list
  /// (useful when swapping in a live backend response).
  static List<TimeSlotModel> applyLeadTimeCutoff({
    required List<TimeSlotModel> slots,
    required DateTime now,
    int leadTimeMinutes = defaultLeadTimeMinutes,
  }) {
    final cutoff = now.add(Duration(minutes: leadTimeMinutes));
    return slots.map((slot) {
      if (slot.startTime.isBefore(cutoff)) {
        return slot.copyWith(
          status: SlotAvailability.past,
          remainingCapacity: 0,
          isExpress: false,
        );
      }
      if (slot.remainingCapacity <= 0) {
        return slot.copyWith(
          status: SlotAvailability.full,
          isExpress: false,
        );
      }
      return slot;
    }).toList(growable: false);
  }

  /// Returns the index of the earliest day that has at least one selectable slot.
  static int fastestAvailableDayIndex(List<DaySlotScheduleModel> week) {
    for (int i = 0; i < week.length; i++) {
      if (week[i].hasAvailableSlot) return i;
    }
    return 0;
  }

  /// Pre-selects Today if it has any available slot; otherwise automatically
  /// advances to Tomorrow (or the earliest day with an available slot).
  static InitialSlotSelection resolveInitialSelection(
    List<DaySlotScheduleModel> week,
  ) {
    if (week.isEmpty) {
      return const InitialSlotSelection(dayIndex: 0, slot: null);
    }

    for (int i = 0; i < week.length; i++) {
      final earliest = week[i].earliestAvailableSlot;
      if (earliest != null) {
        return InitialSlotSelection(dayIndex: i, slot: earliest);
      }
    }

    return const InitialSlotSelection(dayIndex: 0, slot: null);
  }

  /// Human-readable label for the earliest available slot (e.g., `"Today, 3:00 PM"`).
  static String? formatEarliestSlotLabel(
    List<DaySlotScheduleModel> week,
    DateTime now,
  ) {
    final initial = resolveInitialSelection(week);
    final slot = initial.slot;
    if (slot == null || initial.dayIndex >= week.length) return null;
    final dayLabel = week[initial.dayIndex].dayTitle(now);
    final timeLabel = DateFormat('h:mm a').format(slot.startTime);
    return '$dayLabel, $timeLabel';
  }

  /// Parses duration strings like `"45 mins"`, `"1 hr 30 mins"`, `"2 hrs"`.
  static int parseServiceDurationMins(String raw) {
    final lower = raw.toLowerCase();
    int total = 0;

    final hourMatch = RegExp(r'(\d+)\s*(?:hr|hrs|hour|hours|h)\b').firstMatch(lower);
    if (hourMatch != null) {
      total += (int.tryParse(hourMatch.group(1)!) ?? 0) * 60;
    }

    final minMatch = RegExp(r'(\d+)\s*(?:min|mins|minute|minutes|m)\b').firstMatch(lower);
    if (minMatch != null) {
      total += int.tryParse(minMatch.group(1)!) ?? 0;
    }

    if (total == 0) {
      final digits = RegExp(r'(\d+)').firstMatch(lower);
      if (digits != null) {
        total = int.tryParse(digits.group(1)!) ?? 45;
      }
    }

    return total > 0 ? total : 45;
  }

  /// Formats minutes compactly (e.g., `"~90 mins"`, `"~60 mins"`).
  static String formatDurationEstimate(int minutes) {
    final safe = minutes > 0 ? minutes : 60;
    return '~$safe mins';
  }
}
