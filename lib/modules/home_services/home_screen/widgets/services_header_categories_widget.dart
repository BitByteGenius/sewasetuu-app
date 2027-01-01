import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sewasetu/app/theme/app_colors.dart';
import '../models/service_category_item.dart';
import 'services_illustrations.dart';
import 'services_section_header.dart';

/// Descriptor for the clean 4-column, 2-row "Our Services" illustrated grid.
@immutable
class _ServiceGridTile {
  final String label;
  final String categoryKey;
  final ServiceIllustrationType illustration;
  final Color pastelBg;
  // Kept optional for hot-reload compatibility with older VM snapshots.
  final IconData? icon;
  final Color? tint;

  const _ServiceGridTile({
    required this.label,
    required this.categoryKey,
    required this.illustration,
    required this.pastelBg,
  })  : icon = null,
        tint = null;
}

/// "Our Services" 4-column, 2-row grid featuring soft pastel squircle
/// containers (`borderRadius: 16`) and rich custom illustrated icons.
class ServicesHeaderCategoriesWidget extends StatelessWidget {
  final List<ServiceCategoryItem> categories;
  final ValueChanged<String> onCategoryTap;
  final VoidCallback? onSeeAllTap;
  final Color? accentColor;

  const ServicesHeaderCategoriesWidget({
    super.key,
    required this.categories,
    required this.onCategoryTap,
    this.onSeeAllTap,
    this.accentColor,
  });

  static const List<_ServiceGridTile> _tiles = [
    _ServiceGridTile(
      label: 'Washroom\nCleaning',
      categoryKey: 'Home Cleaning',
      illustration: ServiceIllustrationType.washroomCleaning,
      pastelBg: Color(0xFFE0F2FE),
    ),
    _ServiceGridTile(
      label: 'Tank\nCleaning',
      categoryKey: 'Home Cleaning',
      illustration: ServiceIllustrationType.tankCleaning,
      pastelBg: Color(0xFFCCFBF1),
    ),
    _ServiceGridTile(
      label: 'Kitchen\nCleaning',
      categoryKey: 'Home Cleaning',
      illustration: ServiceIllustrationType.kitchenCleaning,
      pastelBg: Color(0xFFFEF3C7),
    ),
    _ServiceGridTile(
      label: 'Sofa\nCleaning',
      categoryKey: 'Home Cleaning',
      illustration: ServiceIllustrationType.sofaCleaning,
      pastelBg: Color(0xFFEDE9FE),
    ),
    _ServiceGridTile(
      label: 'Pest\nControl',
      categoryKey: 'Pest Control',
      illustration: ServiceIllustrationType.pestControl,
      pastelBg: Color(0xFFFEE2E2),
    ),
    _ServiceGridTile(
      label: 'AC\nService',
      categoryKey: 'AC Service & Appliances',
      illustration: ServiceIllustrationType.acService,
      pastelBg: Color(0xFFDBEAFE),
    ),
    _ServiceGridTile(
      label: 'Plumbing',
      categoryKey: 'Home Repair',
      illustration: ServiceIllustrationType.plumbing,
      pastelBg: Color(0xFFD1FAE5),
    ),
    _ServiceGridTile(
      label: 'Car\nWash',
      categoryKey: 'Car Wash',
      illustration: ServiceIllustrationType.carWash,
      pastelBg: Color(0xFFFCE7F3),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ServicesSectionHeader(
          title: 'Our Services',
          accentColor: accentColor,
          actionLabel: onSeeAllTap != null ? 'See all' : null,
          onActionTap: onSeeAllTap,
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: _tiles.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 0.84,
              mainAxisSpacing: 10,
              crossAxisSpacing: 8,
            ),
            itemBuilder: (context, index) => _buildTile(_tiles[index], isDark),
          ),
        ),
      ],
    );
  }

  Widget _buildTile(_ServiceGridTile tile, bool isDark) {
    final bgColor =
        isDark ? tile.pastelBg.withValues(alpha: 0.14) : tile.pastelBg;

    return InkWell(
      onTap: () => onCategoryTap(tile.categoryKey),
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(15),
            ),
            alignment: Alignment.center,
            child: ServiceIllustration(
              type: tile.illustration,
              size: 36,
            ),
          ),
          const SizedBox(height: 5),
          Expanded(
            child: Text(
              tile.label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10.8,
                fontWeight: FontWeight.w600,
                height: 1.15,
                letterSpacing: -0.15,
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
