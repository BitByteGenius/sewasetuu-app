import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sewasetu/app/theme/app_colors.dart';
import '../controllers/location_slot_controller.dart';
import '../models/slot_availability_calculator.dart';
import 'saved_addresses_sheet.dart';
import 'slot_picker_sheet.dart';

/// Compact, scannable M3 cards at the top of Cart / Checkout (above Wallet
/// Redemption Strip and Bill Summary):
/// 1. Service Address Card (selected address + Change button)
/// 2. Service Date & Time Card (selected window & duration + Change button)
class CheckoutLocationSlotCards extends StatelessWidget {
  final int estimatedDurationMins;

  const CheckoutLocationSlotCards({
    super.key,
    required this.estimatedDurationMins,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final controller = LocationSlotController.instance;

    // Keep slot duration synchronized cleanly after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.updateServiceDuration(estimatedDurationMins);
    });

    final cardBg = isDark ? AppColors.surfaceDark : Colors.white;
    final borderColor =
        isDark ? AppColors.borderDark : const Color(0xFFE2E8F0);
    final titleColor =
        isDark ? AppColors.textPrimaryDark : const Color(0xFF0F172A);
    final mutedColor =
        isDark ? AppColors.textMutedDark : const Color(0xFF64748B);
    final accentColor = isDark ? AppColors.primaryLight : AppColors.primary;

    return Obx(() {
      final address = controller.selectedAddress.value;
      final isServiceable = controller.isCurrentAddressServiceable;
      final slotWindow = controller.selectedSlotWindowLabel;
      final hasSlot = controller.hasValidSelectedSlot;
      final durationLabel = SlotAvailabilityCalculator.formatDurationEstimate(
        estimatedDurationMins,
      );

      final addressBorder = address != null && !isServiceable
          ? const Color(0xFFF59E0B)
          : borderColor;

      return Column(
        children: [
          // 1. Service Address Card
          _CheckoutInfoCard(
            cardBg: cardBg,
            borderColor: addressBorder,
            icon: Icons.location_on_rounded,
            iconColor: address != null && !isServiceable
                ? const Color(0xFFD97706)
                : accentColor,
            iconBgColor: (address != null && !isServiceable
                    ? const Color(0xFFF59E0B)
                    : accentColor)
                .withValues(alpha: isDark ? 0.2 : 0.12),
            title: address != null
                ? 'Service at ${address.displayLabel}'
                : 'Service Address',
            subtitle: address != null
                ? address.formattedSingleLine
                : 'Tap Change to select a service address',
            statusPill: address != null && !isServiceable
                ? 'Unavailable in this zone'
                : null,
            actionLabel: 'Change',
            accentColor: accentColor,
            titleColor: titleColor,
            mutedColor: mutedColor,
            onActionTap: () => SavedAddressesSheet.show(context),
          ),

          const SizedBox(height: 10),

          // 2. Service Date & Time Card
          _CheckoutInfoCard(
            cardBg: cardBg,
            borderColor: borderColor,
            icon: Icons.calendar_today_rounded,
            iconColor: hasSlot ? accentColor : const Color(0xFFD97706),
            iconBgColor: (hasSlot ? accentColor : const Color(0xFFF59E0B))
                .withValues(alpha: isDark ? 0.2 : 0.12),
            title: 'Service Date & Time',
            subtitle: hasSlot && slotWindow != null
                ? '$slotWindow  ·  $durationLabel'
                : 'Select a time slot ($durationLabel)',
            actionLabel: hasSlot ? 'Change' : 'Select',
            accentColor: accentColor,
            titleColor: titleColor,
            mutedColor: mutedColor,
            onActionTap: isServiceable
                ? () => SlotPickerSheet.show(context)
                : () => SavedAddressesSheet.show(context),
          ),
        ],
      );
    });
  }
}

class _CheckoutInfoCard extends StatelessWidget {
  final Color cardBg;
  final Color borderColor;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final String subtitle;
  final String? statusPill;
  final String actionLabel;
  final Color accentColor;
  final Color titleColor;
  final Color mutedColor;
  final VoidCallback onActionTap;

  const _CheckoutInfoCard({
    required this.cardBg,
    required this.borderColor,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    required this.subtitle,
    this.statusPill,
    required this.actionLabel,
    required this.accentColor,
    required this.titleColor,
    required this.mutedColor,
    required this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onActionTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 19, color: iconColor),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.8,
                        fontWeight: FontWeight.w500,
                        color: mutedColor,
                        height: 1.25,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (statusPill != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        statusPill!,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? const Color(0xFFFCD34D)
                              : const Color(0xFFB45309),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 6),
              TextButton(
                onPressed: onActionTap,
                style: TextButton.styleFrom(
                  foregroundColor: accentColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: const Size(0, 32),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  actionLabel,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
