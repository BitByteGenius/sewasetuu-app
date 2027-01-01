import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sewasetu/app/theme/app_colors.dart';
import 'services_illustrations.dart';

/// Data model for a card inside the 5-card asymmetric Services Bento Grid.
@immutable
class ServiceBentoItem {
  final String id;
  final String title;
  final String subtitle;
  final String? badgeText;
  final ServiceIllustrationType illustration;
  final Color subtitleColor;
  final String categoryKey;
  final String? deepLinkRoute;
  // Kept optional for hot-reload compatibility with older VM snapshots.
  final IconData? icon;
  final Color? tint;

  const ServiceBentoItem({
    required this.id,
    required this.title,
    required this.subtitle,
    this.badgeText,
    required this.illustration,
    required this.subtitleColor,
    required this.categoryKey,
    this.deepLinkRoute,
    this.icon,
    this.tint,
  });
}

/// 5-Card Asymmetric Bento Grid sitting **completely inside** the dynamic
/// Festival Hero gradient container.
///
/// Exact geometry:
/// - **~38% Left Tall Card** (`flex: 38`, spans 2 rows)
/// - **~62% Right 2x2 Grid** (`flex: 62`, 10dp gap)
/// - Pure crisp white M3 cards (`borderRadius: 18dp`, subtle elevation)
/// - Zero text truncation (`FittedBox.scaleDown`) down to `360px` screen width.
class ServicesBentoGridWidget extends StatelessWidget {
  final ValueChanged<ServiceBentoItem> onItemTap;
  final List<ServiceBentoItem>? items;
  final String? featuredCardTitle;
  final String? featuredCardSubtitle;
  final String? featuredBadge;
  final Color? featuredAccentColor;

  const ServicesBentoGridWidget({
    super.key,
    required this.onItemTap,
    this.items,
    this.featuredCardTitle,
    this.featuredCardSubtitle,
    this.featuredBadge,
    this.featuredAccentColor,
  });

  static const List<ServiceBentoItem> defaultItems = [
    ServiceBentoItem(
      id: 'bento_home_cleaning',
      title: 'Home\nCleaning',
      subtitle: 'Best Deals',
      badgeText: 'SPECIAL',
      illustration: ServiceIllustrationType.bentoHomeCleaning,
      subtitleColor: Color(0xFFE11D48),
      categoryKey: 'Home Cleaning',
    ),
    ServiceBentoItem(
      id: 'bento_top_services',
      title: 'Top Services',
      subtitle: 'Most Booked',
      illustration: ServiceIllustrationType.bentoTopServices,
      subtitleColor: Color(0xFF0F766E),
      categoryKey: 'Instant Services',
    ),
    ServiceBentoItem(
      id: 'bento_flat_deals',
      title: 'Flat Deals',
      subtitle: 'Coupons',
      illustration: ServiceIllustrationType.bentoFlatDeals,
      subtitleColor: Color(0xFFE11D48),
      categoryKey: 'Offers',
    ),
    ServiceBentoItem(
      id: 'bento_car_bike',
      title: 'Car & Bike',
      subtitle: 'Doorstep',
      illustration: ServiceIllustrationType.bentoCarBike,
      subtitleColor: Color(0xFF0284C7),
      categoryKey: 'Car Wash',
    ),
    ServiceBentoItem(
      id: 'bento_ac_repair',
      title: 'AC & Repair',
      subtitle: 'Expert Care',
      illustration: ServiceIllustrationType.bentoAcRepair,
      subtitleColor: Color(0xFF4F46E5),
      categoryKey: 'AC Service & Appliances',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseData = items != null && items!.length >= 5 ? items! : defaultItems;
    final heroOverride = ServiceBentoItem(
      id: baseData[0].id,
      title: featuredCardTitle ?? baseData[0].title,
      subtitle: featuredCardSubtitle ?? baseData[0].subtitle,
      badgeText: featuredBadge ?? baseData[0].badgeText,
      illustration: baseData[0].illustration,
      subtitleColor: featuredAccentColor ?? baseData[0].subtitleColor,
      categoryKey: baseData[0].categoryKey,
      deepLinkRoute: baseData[0].deepLinkRoute,
    );
    const double gridHeight = 172;
    const double gap = 9;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: gridHeight,
        child: Row(
          children: [
            // ~38% Left Tall Card (spans 2 rows, dynamically synced per festival)
            Expanded(
              flex: 38,
              child: _buildTallCard(heroOverride, isDark),
            ),
            const SizedBox(width: gap),

            // ~62% Right 2x2 Compact Grid
            Expanded(
              flex: 62,
              child: Column(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(child: _buildCompactCard(baseData[1], isDark)),
                        const SizedBox(width: gap),
                        Expanded(child: _buildCompactCard(baseData[2], isDark)),
                      ],
                    ),
                  ),
                  const SizedBox(height: gap),
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(child: _buildCompactCard(baseData[3], isDark)),
                        const SizedBox(width: gap),
                        Expanded(child: _buildCompactCard(baseData[4], isDark)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTallCard(ServiceBentoItem item, bool isDark) {
    final surface = isDark ? AppColors.surfaceDark : Colors.white;
    final border = isDark ? AppColors.borderDark : const Color(0xFFE2E8F0);

    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(18),
      elevation: 0,
      child: InkWell(
        onTap: () => onItemTap(item),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border, width: 0.8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dark pill badge "SPECIAL"
              if (item.badgeText != null && item.badgeText!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFFF8FAFC)
                        : const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    item.badgeText!,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                      color: isDark ? const Color(0xFF0F172A) : Colors.white,
                    ),
                  ),
                ),
              const SizedBox(height: 6),

              // Title (never truncates)
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  item.title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    height: 1.12,
                    letterSpacing: -0.3,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
              ),
              const SizedBox(height: 2),

              // Coral subtitle
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  item.subtitle,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: item.subtitleColor,
                  ),
                ),
              ),

              const SizedBox(height: 4),

              // Crisp illustrated cleaning visual anchored bottom-right (overflow-safe)
              Expanded(
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ServiceIllustration(
                      type: item.illustration,
                      size: 62,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactCard(ServiceBentoItem item, bool isDark) {
    final surface = isDark ? AppColors.surfaceDark : Colors.white;
    final border = isDark ? AppColors.borderDark : const Color(0xFFE2E8F0);

    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(18),
      elevation: 0,
      child: InkWell(
        onTap: () => onItemTap(item),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(9, 7, 7, 5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border, width: 0.8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.06),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Zero-truncation title
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  item.title,
                  maxLines: 1,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                    letterSpacing: -0.25,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
              ),
              const SizedBox(height: 1),

              // Zero-truncation subtitle
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  item.subtitle,
                  maxLines: 1,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.textMutedDark
                        : AppColors.textSecondaryLight,
                  ),
                ),
              ),

              const SizedBox(height: 2),

              // Flexible bottom-right illustration (eliminates 0.1px overflow on all font scales)
              Expanded(
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ServiceIllustration(
                      type: item.illustration,
                      size: 34,
                    ),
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
