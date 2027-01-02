import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sewasetu/app/theme/app_colors.dart';
import '../controllers/location_slot_controller.dart';
import '../models/saved_address_model.dart';
import 'saved_addresses_sheet.dart';

/// Premium M3 "Not in Your City Yet" modal bottom sheet.
///
/// Shown automatically when a user selects an unserviceable address or taps
/// the amber indicator dot inside the Home location header — keeping the
/// Home festival hero gradient 100% continuous and unbroken at all times.
class UnserviceableAreaSheet extends StatelessWidget {
  final SavedAddressModel address;

  const UnserviceableAreaSheet({
    super.key,
    required this.address,
  });

  static Future<void> show(
    BuildContext context, {
    required SavedAddressModel address,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => UnserviceableAreaSheet(address: address),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final controller = LocationSlotController.instance;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    final sheetBg = isDark ? AppColors.surfaceDark : Colors.white;
    final titleColor =
        isDark ? AppColors.textPrimaryDark : const Color(0xFF0F172A);
    final mutedColor =
        isDark ? AppColors.textMutedDark : const Color(0xFF64748B);
    final accentColor = isDark ? AppColors.primaryLight : AppColors.primary;
    final borderColor =
        isDark ? AppColors.borderDark : const Color(0xFFE2E8F0);

    final areaName = address.city.trim().isNotEmpty
        ? address.city.trim()
        : address.shortHeaderTitle;

    return Container(
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.14),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 12, 24, bottomInset + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag Handle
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
            const SizedBox(height: 22),

            // Soft tonal concentric radar/location-pin illustration
            _RadarPinIllustration(isDark: isDark),
            const SizedBox(height: 20),

            // Bold Title
            Text(
              "We're not in $areaName yet",
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: titleColor,
                letterSpacing: -0.4,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 10),

            // Crisp Subtitle
            Text(
              "We're currently live in Patna & Guwahati and expanding fast. Get notified the moment we launch in your area.",
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: mutedColor,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),

            // Primary CTA: Notify Me When Live -> Priority Waitlist confirmation
            Obx(() {
              final notified =
                  controller.isAreaNotified(address.pincode, areaName);
              final submitting = controller.isSubmittingWaitlist.value;

              return SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: notified
                        ? (isDark
                            ? const Color(0xFF065F46)
                            : const Color(0xFFDCFCE7))
                        : accentColor,
                    foregroundColor: notified
                        ? (isDark
                            ? const Color(0xFF6EE7B7)
                            : const Color(0xFF15803D))
                        : Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: notified
                          ? BorderSide(
                              color: isDark
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFF86EFAC),
                            )
                          : BorderSide.none,
                    ),
                  ),
                  onPressed: (notified || submitting)
                      ? null
                      : () async {
                          HapticFeedback.lightImpact();
                          await controller.notifyMeWhenLive(
                            latitude: address.latitude,
                            longitude: address.longitude,
                            pincode: address.pincode,
                            areaLabel: areaName,
                            showSnackbar: false,
                          );
                        },
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: submitting
                        ? const SizedBox(
                            key: ValueKey('loading'),
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            notified
                                ? "✓ You're on the Priority Waitlist"
                                : 'Notify Me When Live',
                            key: ValueKey(notified),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 10),

            // Secondary CTA: Outlined M3 button -> Change Location
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: titleColor,
                  side: BorderSide(color: borderColor, width: 1.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(context).pop();
                  SavedAddressesSheet.show(context);
                },
                child: Text(
                  'Change Location',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),

            // Tertiary Link: Browse Services Anyway
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                foregroundColor: mutedColor,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
              ),
              child: Text(
                'Browse Services Anyway',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RadarPinIllustration extends StatelessWidget {
  final bool isDark;

  const _RadarPinIllustration({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final outerColor = isDark
        ? const Color(0xFFF59E0B).withValues(alpha: 0.10)
        : const Color(0xFFFFFBEB);
    final midColor = isDark
        ? const Color(0xFFF59E0B).withValues(alpha: 0.18)
        : const Color(0xFFFEF3C7);
    final innerColor = isDark
        ? const Color(0xFFD97706).withValues(alpha: 0.30)
        : const Color(0xFFFDE68A);
    final iconColor =
        isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309);

    return SizedBox(
      width: 112,
      height: 112,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              color: outerColor,
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              color: midColor,
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: innerColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.location_searching_rounded,
              color: iconColor,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }
}
