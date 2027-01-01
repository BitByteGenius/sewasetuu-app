import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sewasetu/app/theme/app_colors.dart';
import 'package:sewasetu/app/theme/app_radius.dart';

/// Data model describing a single destination inside [AppFloatingNavBar].
@immutable
class AppNavBarItem {
  final IconData outlineIcon;
  final IconData activeIcon;
  final String label;
  final int? badgeCount;
  final Color? activeColor;

  const AppNavBarItem({
    required this.outlineIcon,
    required this.activeIcon,
    required this.label,
    this.badgeCount,
    this.activeColor,
  });
}

/// Single reusable floating frosted-glass bottom navigation bar shared across
/// all marketplace modules (`Services`, `Stays`, `Trips`, `Shop`, `Rental`).
///
/// Selective glassmorphism (blur + translucent fill + 1px hairline border) is
/// applied strictly to this floating overlay navigation bar.
class AppFloatingNavBar extends StatelessWidget {
  final List<AppNavBarItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final Color? accentColor;
  final EdgeInsetsGeometry margin;
  final double height;

  const AppFloatingNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.accentColor,
    this.margin = const EdgeInsets.fromLTRB(16, 0, 16, 10),
    this.height = 64,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeAccent =
        accentColor ?? (isDark ? AppColors.primaryLight : AppColors.primary);
    final borderRadius = BorderRadius.circular(height / 2);

    return SafeArea(
      top: false,
      child: Padding(
        padding: margin,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.42 : 0.10),
                blurRadius: 24,
                offset: const Offset(0, 8),
                spreadRadius: -2,
              ),
              BoxShadow(
                color: themeAccent.withValues(alpha: isDark ? 0.10 : 0.06),
                blurRadius: 14,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: RepaintBoundary(
            child: ClipRRect(
              borderRadius: borderRadius,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.surfaceDark.withValues(alpha: 0.76)
                        : Colors.white.withValues(alpha: 0.80),
                    borderRadius: borderRadius,
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.14)
                          : Colors.white.withValues(alpha: 0.85),
                      width: 1,
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: List.generate(items.length, (index) {
                      final item = items[index];
                      return AppFloatingNavItem(
                        outlineIcon: item.outlineIcon,
                        activeIcon: item.activeIcon,
                        label: item.label,
                        badgeCount: item.badgeCount,
                        activeColor: item.activeColor ?? themeAccent,
                        isSelected: currentIndex == index,
                        onTap: () => onTap(index),
                      );
                    }),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Reusable animated destination item rendered inside [AppFloatingNavBar].
class AppFloatingNavItem extends StatelessWidget {
  final IconData outlineIcon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final int? badgeCount;
  final Color? activeColor;

  const AppFloatingNavItem({
    super.key,
    required this.outlineIcon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.badgeCount,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveActiveColor =
        activeColor ?? (isDark ? AppColors.primaryLight : AppColors.primary);
    final inactiveColor =
        isDark ? AppColors.textMutedDark : AppColors.textSecondaryLight;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
          decoration: BoxDecoration(
            color: isSelected
                ? effectiveActiveColor.withValues(alpha: isDark ? 0.18 : 0.10)
                : Colors.transparent,
            borderRadius: AppRadius.radiusPill,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedScale(
                      scale: isSelected ? 1.08 : 1.0,
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutBack,
                      child: Icon(
                        isSelected ? activeIcon : outlineIcon,
                        size: 21,
                        color: isSelected ? effectiveActiveColor : inactiveColor,
                      ),
                    ),
                    if (badgeCount != null && badgeCount! > 0)
                      Positioned(
                        top: -5,
                        right: -8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4.5,
                            vertical: 1.0,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 15,
                            minHeight: 15,
                          ),
                          decoration: BoxDecoration(
                            color: effectiveActiveColor,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    effectiveActiveColor.withValues(alpha: 0.4),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              badgeCount! > 9 ? '9+' : '$badgeCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9.0,
                                fontWeight: FontWeight.w800,
                                height: 1.1,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: isSelected ? 11.0 : 10.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? effectiveActiveColor : inactiveColor,
                    letterSpacing: -0.2,
                    height: 1.15,
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
