import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sewasetu/app/theme/app_colors.dart';
import 'package:sewasetu/shared/widgets/app_card.dart';
import '../controllers/festival_theme_controller.dart';
import '../models/festival_theme_config.dart';

/// Clean Material Design 3 preview card placed at the bottom of the Account
/// screen for live switching across all **18** API-driven festival themes.
///
/// Uses an uncluttered horizontally scrollable chip strip + compact `"View all"`
/// bottom-sheet picker, plus inline Title/Tagline editors when `Default` is active.
class FestivalThemeSwitcherCard extends StatefulWidget {
  const FestivalThemeSwitcherCard({super.key});

  @override
  State<FestivalThemeSwitcherCard> createState() =>
      _FestivalThemeSwitcherCardState();
}

class _FestivalThemeSwitcherCardState extends State<FestivalThemeSwitcherCard> {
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
      child: Obx(() {
        final active = themeCtrl.activeTheme.value;
        final themes = themeCtrl.allThemes.isNotEmpty
            ? themeCtrl.allThemes
            : SeasonalThemeProvider.parseThemes();
        final isDefaultSelected = active.id == FestivalThemeIds.defaultTheme;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row + active theme pill badge
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: active.accentColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.palette_outlined,
                    size: 18,
                    color: isDark
                        ? Color.lerp(active.accentColor, Colors.white, 0.35)
                        : active.accentColor,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Festival Theme Preview',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimaryLight,
                        ),
                      ),
                      Text(
                        '18 presets • API / Remote Config ready',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: isDark
                              ? AppColors.textMutedDark
                              : AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      _showAllThemesSheet(context, themes, themeCtrl, isDark),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: Text(
                    'All (${themes.length})',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.primaryLight
                          : AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Currently active theme indicator pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: active.accentColor.withValues(alpha: isDark ? 0.22 : 0.10),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          active.primaryGradientColor,
                          active.secondaryGradientColor,
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Active: ${active.chipLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? Color.lerp(active.accentColor, Colors.white, 0.35)
                            : active.accentColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Clean horizontally scrollable chip strip (uncluttered for 18 themes)
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: themes.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final theme = themes[index];
                  final isSelected = active.id == theme.id;
                  return _buildThemeChip(
                    theme: theme,
                    isSelected: isSelected,
                    isDark: isDark,
                    onTap: () => themeCtrl.selectThemeById(theme.id),
                  );
                },
              ),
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
    );
  }

  Widget _buildThemeChip({
    required FestivalThemeConfig theme,
    required bool isSelected,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    final accent = theme.accentColor;
    return ChoiceChip(
      label: Text(theme.chipLabel),
      selected: isSelected,
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      avatar: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [
              theme.primaryGradientColor,
              theme.secondaryGradientColor,
            ],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.75),
            width: 0.8,
          ),
        ),
      ),
      labelStyle: GoogleFonts.plusJakartaSans(
        fontSize: 11.5,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
        color: isSelected
            ? (isDark ? Colors.white : accent)
            : (isDark
                ? AppColors.textSecondaryDark
                : AppColors.textPrimaryLight),
      ),
      backgroundColor: isDark
          ? AppColors.surfaceVariantDark.withValues(alpha: 0.5)
          : const Color(0xFFF8FAFC),
      selectedColor: accent.withValues(alpha: isDark ? 0.30 : 0.14),
      side: BorderSide(
        color: isSelected
            ? accent
            : (isDark ? AppColors.borderDark : AppColors.borderLight),
        width: isSelected ? 1.2 : 1,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      onSelected: (_) => onTap(),
    );
  }

  void _showAllThemesSheet(
    BuildContext context,
    List<FestivalThemeConfig> themes,
    FestivalThemeController themeCtrl,
    bool isDark,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.72,
        ),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(top: 12, bottom: 10),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.borderDark : const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Choose Festival Theme (${themes.length})',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimaryLight,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: themes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final theme = themes[index];
                    final isSelected =
                        themeCtrl.activeTheme.value.id == theme.id;
                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: isSelected
                              ? theme.accentColor
                              : (isDark
                                  ? AppColors.borderDark
                                  : AppColors.borderLight),
                        ),
                      ),
                      tileColor: isSelected
                          ? theme.accentColor
                              .withValues(alpha: isDark ? 0.18 : 0.08)
                          : null,
                      leading: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              theme.primaryGradientColor,
                              theme.secondaryGradientColor,
                            ],
                          ),
                        ),
                      ),
                      title: Text(
                        theme.chipLabel,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        theme.tagline,
                        style: GoogleFonts.plusJakartaSans(fontSize: 11.5),
                      ),
                      trailing: isSelected
                          ? Icon(
                              Icons.check_circle_rounded,
                              color: theme.accentColor,
                            )
                          : null,
                      onTap: () {
                        themeCtrl.selectThemeById(theme.id);
                        Navigator.of(context).pop();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
