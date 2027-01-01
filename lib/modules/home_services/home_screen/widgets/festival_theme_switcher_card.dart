import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sewasetu/app/theme/app_colors.dart';
import 'package:sewasetu/shared/widgets/app_card.dart';
import '../controllers/festival_theme_controller.dart';
import '../models/festival_theme_config.dart';

/// Clean Material Design 3 preview card placed at the bottom of the Account
/// screen to test live switching of the API-driven [FestivalThemeConfig] and
/// preview custom text for the `Default` brand theme.
class FestivalThemeSwitcherCard extends StatefulWidget {
  const FestivalThemeSwitcherCard({super.key});

  @override
  State<FestivalThemeSwitcherCard> createState() =>
      _FestivalThemeSwitcherCardState();
}

class _FestivalThemeSwitcherCardState extends State<FestivalThemeSwitcherCard> {
  static const List<({String id, String label})> _options = [
    (id: FestivalThemeIds.defaultTheme, label: 'Default'),
    (id: FestivalThemeIds.newYear, label: 'Happy New Year'),
    (id: FestivalThemeIds.makarSankranti, label: 'Makar Sankranti'),
    (id: FestivalThemeIds.holi, label: 'Holi'),
    (id: FestivalThemeIds.diwali, label: 'Diwali'),
    (id: FestivalThemeIds.christmas, label: 'Christmas'),
  ];

  late final TextEditingController _titleController;
  late final TextEditingController _taglineController;

  @override
  void initState() {
    super.initState();
    final defaultTheme = SeasonalThemeProvider.resolve(
      overrideThemeId: FestivalThemeIds.defaultTheme,
    );
    _titleController = TextEditingController(text: defaultTheme.festivalTitle);
    _taglineController = TextEditingController(text: defaultTheme.tagline);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _taglineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeCtrl = FestivalThemeController.instance;

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: (isDark ? AppColors.primaryLight : AppColors.primary)
                      .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.palette_outlined,
                  size: 18,
                  color: isDark ? AppColors.primaryLight : AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Festival Theme Preview (API Mock)',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'Tap any theme to preview live animations on Home',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? AppColors.textMutedDark
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Obx(() {
            final currentId = themeCtrl.activeTheme.value.id;
            final isDefaultSelected =
                currentId == FestivalThemeIds.defaultTheme;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _options.map((option) {
                    final isSelected = currentId == option.id;
                    final previewTheme = SeasonalThemeProvider.resolve(
                      overrideThemeId: option.id,
                    );
                    final accent = previewTheme.accentColor;

                    return ChoiceChip(
                      label: Text(option.label),
                      selected: isSelected,
                      showCheckmark: false,
                      avatar: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              previewTheme.primaryGradientColor,
                              previewTheme.secondaryGradientColor,
                            ],
                          ),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.7),
                            width: 1,
                          ),
                        ),
                      ),
                      labelStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w600,
                        color: isSelected
                            ? (isDark ? Colors.white : accent)
                            : (isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textPrimaryLight),
                      ),
                      backgroundColor: isDark
                          ? AppColors.surfaceVariantDark.withValues(alpha: 0.5)
                          : const Color(0xFFF8FAFC),
                      selectedColor:
                          accent.withValues(alpha: isDark ? 0.30 : 0.14),
                      side: BorderSide(
                        color: isSelected
                            ? accent
                            : (isDark
                                ? AppColors.borderDark
                                : AppColors.borderLight),
                        width: isSelected ? 1.3 : 1,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onSelected: (_) {
                        // TODO: Replace local preset fetch with live API/Remote Config response
                        themeCtrl.selectThemeById(option.id);
                      },
                    );
                  }).toList(),
                ),

                // Inline customizer for the everyday Default brand theme
                if (isDefaultSelected) ...[
                  const SizedBox(height: 14),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  Text(
                    'Customize Default Theme',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _titleController,
                    onChanged: (value) =>
                        themeCtrl.updateCustomDefaultTheme(title: value),
                    decoration: InputDecoration(
                      labelText: 'Brand / Hero Title',
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _taglineController,
                    onChanged: (value) =>
                        themeCtrl.updateCustomDefaultTheme(tagline: value),
                    decoration: InputDecoration(
                      labelText: 'Hero Tagline',
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ],
            );
          }),
        ],
      ),
    );
  }
}
