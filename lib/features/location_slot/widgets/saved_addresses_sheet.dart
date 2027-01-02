import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sewasetu/app/routes/app_routes.dart';
import 'package:sewasetu/app/theme/app_colors.dart';
import '../controllers/location_slot_controller.dart';
import '../models/saved_address_model.dart';
import '../models/serviceability_result_model.dart';
import 'unserviceable_area_sheet.dart';

/// Flow A: M3 Draggable Modal Bottom Sheet for managing & selecting saved
/// service addresses, using GPS, or navigating to `/address/add`.
class SavedAddressesSheet extends StatelessWidget {
  const SavedAddressesSheet({super.key});

  static Future<SavedAddressModel?> show(BuildContext context) {
    return showModalBottomSheet<SavedAddressModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const SavedAddressesSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final controller = LocationSlotController.instance;

    final sheetBg = isDark ? AppColors.surfaceDark : Colors.white;
    final borderColor =
        isDark ? AppColors.borderDark : const Color(0xFFE2E8F0);
    final titleColor =
        isDark ? AppColors.textPrimaryDark : const Color(0xFF0F172A);
    final mutedColor =
        isDark ? AppColors.textMutedDark : const Color(0xFF64748B);
    final accentColor = isDark ? AppColors.primaryLight : AppColors.primary;

    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return Container(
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
            children: [
              // Drag Handle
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

              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Select Service Location',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: titleColor,
                          letterSpacing: -0.3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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

              // Scrollable body
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.fromLTRB(
                    16,
                    16,
                    16,
                    MediaQuery.of(context).padding.bottom + 20,
                  ),
                  children: [
                    // Top Action Card: Use Current Location + Add New Address
                    _TopActionCard(
                      controller: controller,
                      isDark: isDark,
                      accentColor: accentColor,
                      borderColor: borderColor,
                      titleColor: titleColor,
                      mutedColor: mutedColor,
                      onAddAddress: () {
                        Navigator.of(context).pop();
                        Get.toNamed(AppRoutes.addAddress);
                      },
                      onGpsSelected: () {
                        if (context.mounted) {
                          Navigator.of(context).pop(
                            controller.selectedAddress.value,
                          );
                        }
                      },
                    ),

                    const SizedBox(height: 18),

                    Text(
                      'SAVED ADDRESSES',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: mutedColor,
                      ),
                    ),
                    const SizedBox(height: 10),

                    Obx(() {
                      final items = controller.addresses;
                      final selectedId = controller.selectedAddress.value?.id;
                      final isLoading = controller.isLoadingAddresses.value;

                      if (isLoading && items.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      if (items.isEmpty) {
                        return _EmptyAddressState(
                          isDark: isDark,
                          mutedColor: mutedColor,
                          titleColor: titleColor,
                        );
                      }

                      return Column(
                        children: items.map((address) {
                          final serviceability =
                              controller.addressServiceability[address.id];
                          final isSelected = selectedId == address.id;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _SavedAddressCard(
                              address: address,
                              serviceability: serviceability,
                              isSelected: isSelected,
                              isDark: isDark,
                              accentColor: accentColor,
                              onTap: () async {
                                HapticFeedback.selectionClick();
                                final isServiceableNow =
                                    serviceability?.isServiceable ?? true;
                                await controller.selectAddress(
                                  address,
                                  showFeedback: false,
                                );
                                if (!context.mounted) return;
                                final rootNavigator = Navigator.of(
                                  context,
                                  rootNavigator: false,
                                );
                                final hostContext = rootNavigator.context;
                                rootNavigator.pop(address);
                                if (!isServiceableNow && hostContext.mounted) {
                                  UnserviceableAreaSheet.show(
                                    hostContext,
                                    address: address,
                                  );
                                }
                              },
                              onEdit: () {
                                Navigator.of(context).pop();
                                Get.toNamed(
                                  AppRoutes.addAddress,
                                  arguments: address,
                                );
                              },
                              onDelete: () => _confirmDelete(
                                context,
                                controller,
                                address,
                              ),
                              onSetDefault: () async {
                                HapticFeedback.lightImpact();
                                await controller.setDefaultAddress(address.id);
                              },
                            ),
                          );
                        }).toList(),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    LocationSlotController controller,
    SavedAddressModel address,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Address?'),
        content: Text(
          'Remove "${address.displayLabel}" from your saved addresses?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.deleteAddress(address.id);
    }
  }
}

class _TopActionCard extends StatelessWidget {
  final LocationSlotController controller;
  final bool isDark;
  final Color accentColor;
  final Color borderColor;
  final Color titleColor;
  final Color mutedColor;
  final VoidCallback onAddAddress;
  final VoidCallback onGpsSelected;

  const _TopActionCard({
    required this.controller,
    required this.isDark,
    required this.accentColor,
    required this.borderColor,
    required this.titleColor,
    required this.mutedColor,
    required this.onAddAddress,
    required this.onGpsSelected,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg =
        isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Obx(() {
            final isLocating = controller.isLocatingGps.value;
            return InkWell(
              onTap: isLocating
                  ? null
                  : () async {
                      HapticFeedback.lightImpact();
                      final ok = await controller.useCurrentGpsLocation();
                      if (ok) onGpsSelected();
                    },
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(18)),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: isDark ? 0.2 : 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: isLocating
                          ? Padding(
                              padding: const EdgeInsets.all(9),
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: accentColor,
                              ),
                            )
                          : Icon(
                              Icons.my_location_rounded,
                              color: accentColor,
                              size: 20,
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isLocating
                                ? 'Detecting Current Location...'
                                : 'Use Current Location',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: accentColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 1),
                          Text(
                            'Using GPS',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: mutedColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: mutedColor,
                      size: 20,
                    ),
                  ],
                ),
              ),
            );
          }),
          Divider(height: 1, color: borderColor),
          InkWell(
            onTap: onAddAddress,
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor),
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      color: titleColor,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Add New Address',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: mutedColor,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SavedAddressCard extends StatelessWidget {
  final SavedAddressModel address;
  final ServiceabilityResultModel? serviceability;
  final bool isSelected;
  final bool isDark;
  final Color accentColor;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onSetDefault;

  const _SavedAddressCard({
    required this.address,
    required this.serviceability,
    required this.isSelected,
    required this.isDark,
    required this.accentColor,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.onSetDefault,
  });

  IconData _tagIcon() {
    switch (address.label.trim().toLowerCase()) {
      case 'home':
        return Icons.home_rounded;
      case 'work':
        return Icons.work_rounded;
      default:
        return Icons.location_on_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isServiceable = serviceability?.isServiceable ?? true;
    final cardBg = isSelected
        ? (isDark
            ? const Color(0xFF0D2523)
            : AppColors.primaryContainer.withValues(alpha: 0.28))
        : (isDark ? const Color(0xFF0F172A) : Colors.white);
    final borderColor = isSelected
        ? accentColor
        : (isDark ? AppColors.borderDark : const Color(0xFFE2E8F0));
    final titleColor =
        isDark ? AppColors.textPrimaryDark : const Color(0xFF0F172A);
    final mutedColor =
        isDark ? AppColors.textMutedDark : const Color(0xFF64748B);

    final badgeBg = isServiceable
        ? (isDark
            ? const Color(0xFF064E3B).withValues(alpha: 0.7)
            : const Color(0xFFDCFCE7))
        : (isDark
            ? const Color(0xFF78350F).withValues(alpha: 0.7)
            : const Color(0xFFFEF3C7));
    final badgeFg = isServiceable
        ? (isDark ? const Color(0xFF4ADE80) : const Color(0xFF15803D))
        : (isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309));

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 13, 6, 13),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: borderColor,
              width: isSelected ? 1.4 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tag icon badge
              Container(
                width: 38,
                height: 38,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? accentColor
                      : (isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : const Color(0xFFF1F5F9)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _tagIcon(),
                  size: 19,
                  color: isSelected ? Colors.white : mutedColor,
                ),
              ),
              const SizedBox(width: 12),

              // Main details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          address.displayLabel,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: titleColor,
                          ),
                        ),
                        if (address.isDefault)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(
                                alpha: isDark ? 0.25 : 0.12,
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Default',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: accentColor,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      address.formattedSingleLine,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.2,
                        fontWeight: FontWeight.w500,
                        color: mutedColor,
                        height: 1.32,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isServiceable
                                    ? Icons.check_circle_rounded
                                    : Icons.info_outline_rounded,
                                size: 12,
                                color: badgeFg,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isServiceable ? 'Serviceable' : 'Unavailable',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: badgeFg,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (address.isForSomeoneElse)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'For ${address.receiverName ?? 'Guest'}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: mutedColor,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // Overflow menu: Edit / Set as Default / Delete
              PopupMenuButton<String>(
                tooltip: 'Address options',
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: mutedColor,
                  size: 20,
                ),
                onSelected: (value) {
                  if (value == 'edit') onEdit();
                  if (value == 'default') onSetDefault();
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  if (!address.isDefault)
                    const PopupMenuItem(
                      value: 'default',
                      child: Row(
                        children: [
                          Icon(Icons.bookmark_added_outlined, size: 18),
                          SizedBox(width: 8),
                          Text('Set as Default'),
                        ],
                      ),
                    ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: AppColors.error,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Delete',
                          style: TextStyle(color: AppColors.error),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyAddressState extends StatelessWidget {
  final bool isDark;
  final Color titleColor;
  final Color mutedColor;

  const _EmptyAddressState({
    required this.isDark,
    required this.titleColor,
    required this.mutedColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(Icons.location_off_outlined, size: 36, color: mutedColor),
          const SizedBox(height: 10),
          Text(
            'No saved addresses yet',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Add your home or work location to see live service slots.',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              color: mutedColor,
            ),
          ),
        ],
      ),
    );
  }
}
