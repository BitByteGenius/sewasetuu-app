import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sewasetu/app/theme/app_colors.dart';
import '../controllers/location_slot_controller.dart';
import '../models/slot_availability_calculator.dart';
import '../models/time_slot_model.dart';

/// Flow C: Smart Slot Picker Modal Bottom Sheet with 7-day horizontal date strip,
/// optional 1-tap Express pill, and grouped 3-column time-slot grid.
class SlotPickerSheet extends StatelessWidget {
  const SlotPickerSheet({super.key});

  static Future<TimeSlotModel?> show(BuildContext context) {
    return showModalBottomSheet<TimeSlotModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const SlotPickerSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final controller = LocationSlotController.instance;
    final maxHeight = MediaQuery.of(context).size.height * 0.86;

    final sheetBg = isDark ? AppColors.surfaceDark : Colors.white;
    final borderColor =
        isDark ? AppColors.borderDark : const Color(0xFFE2E8F0);
    final titleColor =
        isDark ? AppColors.textPrimaryDark : const Color(0xFF0F172A);
    final mutedColor =
        isDark ? AppColors.textMutedDark : const Color(0xFF64748B);
    final accentColor = isDark ? AppColors.primaryLight : AppColors.primary;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.14),
            blurRadius: 24,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.22)
                  : const Color(0xFFCBD5E1),
              borderRadius: BorderRadius.circular(999),
            ),
          ),

          // Header: "Select Date & Time" + Duration Chip + Close button
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 10, 12),
            child: Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Select Date & Time',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: titleColor,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Obx(() {
                        final label =
                            SlotAvailabilityCalculator.formatDurationEstimate(
                          controller.serviceDurationMins.value,
                        );
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(
                              alpha: isDark ? 0.2 : 0.1,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 12,
                                color: accentColor,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                label,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: accentColor,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: 'Close',
                  icon: Icon(
                    Icons.close_rounded,
                    color: isDark ? Colors.white70 : const Color(0xFF475569),
                    size: 22,
                  ),
                ),
              ],
            ),
          ),

          Divider(height: 1, color: borderColor),

          // Scrollable Date Strip + Express Pill + 3-Col Grouped Slots Grid
          Flexible(
            child: Obx(() {
              final week = controller.weekSchedule;
              final selectedDayIdx = controller.selectedDayIndex.value;
              final selectedSlot = controller.selectedSlot.value;
              final fastestIdx = controller.fastestDayIndex;
              final earliestSummary = controller.earliestAvailableSlotSummary;

              if (controller.isLoadingSlots.value && week.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              if (week.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(28),
                  child: Text(
                    'No slots available for the selected address.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: mutedColor,
                    ),
                  ),
                );
              }

              final safeDayIdx = selectedDayIdx.clamp(0, week.length - 1);
              final activeDay = week[safeDayIdx];
              final now = controller.currentNow;

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 7-Day Horizontal Date Strip
                    SizedBox(
                      height: 82,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: week.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final day = week[index];
                          final isSelected = index == safeDayIdx;
                          final isFastest = index == fastestIdx && day.hasAvailableSlot;
                          final isDisabled = !day.hasAvailableSlot;

                          return _DateStripCard(
                            dayTitle: day.dayTitle(now),
                            dateLabel: day.shortDateLabel,
                            isSelected: isSelected,
                            isFastest: isFastest,
                            isDisabled: isDisabled,
                            isDark: isDark,
                            accentColor: accentColor,
                            onTap: isDisabled
                                ? null
                                : () {
                                    HapticFeedback.selectionClick();
                                    controller.selectDay(index);
                                  },
                          );
                        },
                      ),
                    ),

                    // Optional Express 1-Tap Chip
                    if (earliestSummary != null) ...[
                      const SizedBox(height: 14),
                      InkWell(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          controller.selectEarliestAvailableSlot();
                        },
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF451A03).withValues(alpha: 0.7)
                                : const Color(0xFFFFFBEB),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: selectedSlot?.slotId ==
                                      earliestSummary.slot.slotId
                                  ? const Color(0xFFD97706)
                                  : (isDark
                                      ? const Color(0xFFB45309)
                                      : const Color(0xFFFDE68A)),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  '⚡ Earliest Available · ${earliestSummary.label}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: isDark
                                        ? const Color(0xFFFCD34D)
                                        : const Color(0xFF92400E),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 18),

                    // Grouped 3-Column Time-Slot Grids
                    ...SlotPeriod.values.map((period) {
                      final slots = activeDay.slotsForPeriod(period);
                      if (slots.isEmpty) return const SizedBox.shrink();

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              period.headerLabel,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 10),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: slots.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                                childAspectRatio: 2.05,
                              ),
                              itemBuilder: (context, idx) {
                                final slot = slots[idx];
                                final isSelected =
                                    selectedSlot?.slotId == slot.slotId;
                                return _SlotChipTile(
                                  slot: slot,
                                  isSelected: isSelected,
                                  isDark: isDark,
                                  accentColor: accentColor,
                                  onTap: slot.isSelectable
                                      ? () {
                                          HapticFeedback.selectionClick();
                                          controller.selectSlot(slot);
                                        }
                                      : null,
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              );
            }),
          ),

          // Sticky Footer Bar: Selected window + "Confirm Slot" CTA
          Container(
            decoration: BoxDecoration(
              color: sheetBg,
              border: Border(top: BorderSide(color: borderColor)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Obx(() {
                  final windowText = controller.selectedSlotWindowLabel;
                  final hasSlot = controller.hasValidSelectedSlot;

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (windowText != null) ...[
                        Row(
                          children: [
                            Icon(
                              Icons.event_available_rounded,
                              size: 16,
                              color: accentColor,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                windowText,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: titleColor,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                      ],
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accentColor,
                            disabledBackgroundColor: isDark
                                ? const Color(0xFF334155)
                                : const Color(0xFFE2E8F0),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: hasSlot
                              ? () {
                                  HapticFeedback.mediumImpact();
                                  Navigator.of(context).pop(
                                    controller.selectedSlot.value,
                                  );
                                }
                              : null,
                          child: Text(
                            'Confirm Slot',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DateStripCard extends StatelessWidget {
  final String dayTitle;
  final String dateLabel;
  final bool isSelected;
  final bool isFastest;
  final bool isDisabled;
  final bool isDark;
  final Color accentColor;
  final VoidCallback? onTap;

  const _DateStripCard({
    required this.dayTitle,
    required this.dateLabel,
    required this.isSelected,
    required this.isFastest,
    required this.isDisabled,
    required this.isDark,
    required this.accentColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isSelected
        ? accentColor
        : (isDisabled
            ? (isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9))
            : (isDark ? const Color(0xFF0F172A) : Colors.white));
    final border = isSelected
        ? accentColor
        : (isDark ? AppColors.borderDark : const Color(0xFFE2E8F0));
    final fgPrimary = isSelected
        ? Colors.white
        : (isDisabled
            ? (isDark ? const Color(0xFF475569) : const Color(0xFF94A3B8))
            : (isDark ? Colors.white : const Color(0xFF0F172A)));
    final fgSecondary = isSelected
        ? Colors.white.withValues(alpha: 0.88)
        : (isDisabled
            ? (isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1))
            : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)));

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 78,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border, width: isSelected ? 1.4 : 1.0),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isFastest)
              Container(
                margin: const EdgeInsets.only(bottom: 3),
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.24)
                      : const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Fastest',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    color: isSelected ? Colors.white : const Color(0xFF15803D),
                  ),
                ),
              ),
            Text(
              dayTitle,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: fgPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 1),
            Text(
              dateLabel,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: fgSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _SlotChipTile extends StatelessWidget {
  final TimeSlotModel slot;
  final bool isSelected;
  final bool isDark;
  final Color accentColor;
  final VoidCallback? onTap;

  const _SlotChipTile({
    required this.slot,
    required this.isSelected,
    required this.isDark,
    required this.accentColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isFillingFast = slot.status == SlotAvailability.fillingFast;
    final isDisabled = !slot.isSelectable;

    final bg = isSelected
        ? accentColor
        : (isDisabled
            ? (isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9))
            : (isDark ? const Color(0xFF0F172A) : Colors.white));
    final border = isSelected
        ? accentColor
        : (isFillingFast
            ? const Color(0xFFF59E0B).withValues(alpha: 0.65)
            : (isDark ? AppColors.borderDark : const Color(0xFFE2E8F0)));
    final textColor = isSelected
        ? Colors.white
        : (isDisabled
            ? (isDark ? const Color(0xFF475569) : const Color(0xFF94A3B8))
            : (isDark ? Colors.white : const Color(0xFF0F172A)));

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border, width: isSelected ? 1.4 : 1.0),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                slot.startTimeLabel,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
                  color: textColor,
                ),
                maxLines: 1,
              ),
            ),
            if (isFillingFast) ...[
              const SizedBox(height: 1),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 4.5,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFFDE68A)
                          : const Color(0xFFD97706),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '${slot.remainingCapacity} left',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: isSelected
                          ? const Color(0xFFFEF3C7)
                          : const Color(0xFFB45309),
                    ),
                  ),
                ],
              ),
            ] else if (slot.status == SlotAvailability.full) ...[
              Text(
                'Full',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? const Color(0xFF64748B)
                      : const Color(0xFF94A3B8),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
