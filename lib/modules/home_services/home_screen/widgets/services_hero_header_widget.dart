import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sewasetu/app/routes/app_routes.dart';
import 'package:sewasetu/modules/home/controllers/home_controller.dart';
import 'package:sewasetu/modules/home/widgets/location_selector_modal.dart';
import 'package:sewasetu/modules/home_services/controller/home_services_cart_controller.dart';
import 'package:sewasetu/modules/home_services/services_routes/service_page_routes.dart';
import '../models/festival_theme_config.dart';
import 'festival_hero_animation_layer.dart';
import 'festival_hero_artwork.dart';
import 'services_bento_grid_widget.dart';

/// Dynamic Festival Hero Header container.
///
/// Wraps **all 5 Bento cards completely inside** the dynamic festival hero
/// gradient with clean `16dp` bottom padding before transitioning into the
/// off-white Material 3 `Our Services` surface.
///
/// Selective glassmorphism is applied strictly to the single top frosted
/// notification bell pill wrapped in [RepaintBoundary] for 60/120fps scrolling.
class ServicesHeroHeaderWidget extends StatelessWidget {
  final FestivalThemeConfig festivalTheme;
  final VoidCallback onSearchTap;
  final VoidCallback onVoiceSearchTap;
  final ValueChanged<ServiceBentoItem> onBentoTap;
  final bool showLocationAndSearch;

  const ServicesHeroHeaderWidget({
    super.key,
    required this.festivalTheme,
    required this.onSearchTap,
    required this.onVoiceSearchTap,
    required this.onBentoTap,
    this.showLocationAndSearch = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final homeController = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : null;
    final gradientColors = festivalTheme.resolvedGradient(isDark: isDark);
    final useDarkText = !isDark && festivalTheme.usesDarkTextOnLight;
    final primaryTextColor =
        useDarkText ? const Color(0xFF0F172A) : Colors.white;
    final secondaryTextColor = useDarkText
        ? const Color(0xFF1E293B).withValues(alpha: 0.78)
        : Colors.white.withValues(alpha: 0.86);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(26),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
        ),
        child: Stack(
          children: [
            // Subtle ambient circles confined to hero container
            Positioned(
              top: -48,
              right: -32,
              child: IgnorePointer(
                child: Container(
                  width: 175,
                  height: 175,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: isDark ? 0.04 : 0.12),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 84,
              left: -46,
              child: IgnorePointer(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: isDark ? 0.03 : 0.08),
                  ),
                ),
              ),
            ),

            // 60/120fps Festival Ambient Layer (RepaintBoundary + IgnorePointer)
            Positioned.fill(
              child: FestivalAmbientLayer(
                effectType: festivalTheme.effectType,
                themeId: festivalTheme.id,
              ),
            ),

            // Main hero content (all 5 Bento cards fully contained inside + 16dp bottom padding)
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (showLocationAndSearch) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. Minimal Location Row + single frosted notification bell
                            _buildLocationRow(
                              context,
                              homeController,
                              primaryTextColor,
                              secondaryTextColor,
                              gradientColors.first,
                              useDarkText,
                            ),
                            const SizedBox(height: 10),

                            // 2. Shortened Search Bar (with Mic) + Frosted Cart Button
                            _buildSearchAndCartRow(
                              isDark: isDark,
                              accentColor: festivalTheme.accentColor,
                              primaryTextColor: primaryTextColor,
                              dotBorderColor: gradientColors.first,
                              useDarkText: useDarkText,
                            ),
                            const SizedBox(height: 12),

                            // 3. Left 55% Festival Copy + Right 45% Seamless Cultural Artwork
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  flex: 55,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        festivalTheme.greetingPrefix,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          color: secondaryTextColor,
                                          height: 1.15,
                                          shadows: const [
                                            Shadow(
                                              color: Colors.black26,
                                              blurRadius: 6,
                                              offset: Offset(0, 1),
                                            ),
                                          ],
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          festivalTheme.festivalTitle,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 22.5,
                                            fontWeight: FontWeight.w800,
                                            color: primaryTextColor,
                                            letterSpacing: -0.45,
                                            height: 1.12,
                                            shadows: const [
                                              Shadow(
                                                color: Colors.black26,
                                                blurRadius: 8,
                                                offset: Offset(0, 1),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 3.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(
                                            alpha: useDarkText ? 0.08 : 0.22,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          border: Border.all(
                                            color: Colors.white.withValues(
                                              alpha: 0.18,
                                            ),
                                            width: 0.8,
                                          ),
                                        ),
                                        child: Text(
                                          festivalTheme.tagline,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 10.8,
                                            fontWeight: FontWeight.w700,
                                            color: primaryTextColor,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  flex: 45,
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: FestivalHeroArtwork(
                                      theme: festivalTheme,
                                      size: 118,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // 4. All 5 Bento Cards cleanly wrapped INSIDE hero gradient
                    ServicesBentoGridWidget(onItemTap: onBentoTap),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationRow(
    BuildContext context,
    HomeController? homeController,
    Color primaryTextColor,
    Color secondaryTextColor,
    Color dotBorderColor,
    bool useDarkText,
  ) {
    final pillFill = useDarkText
        ? Colors.white.withValues(alpha: 0.45)
        : Colors.white.withValues(alpha: 0.16);
    final pillBorder = useDarkText
        ? Colors.white.withValues(alpha: 0.72)
        : Colors.white.withValues(alpha: 0.24);

    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => LocationSelectorModal.show(context),
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: [
                Icon(
                  Icons.location_on_rounded,
                  color: primaryTextColor,
                  size: 19,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: homeController != null
                      ? Obx(() {
                          final title = homeController.locationTitle.isNotEmpty
                              ? homeController.locationTitle
                              : 'Your Location';
                          final subtitle = homeController
                                  .locationService.isLocating.value
                              ? 'Detecting location...'
                              : homeController.locationSubtitle;
                          return _LocationLabel(
                            title: title,
                            subtitle: subtitle,
                            primaryColor: primaryTextColor,
                            secondaryColor: secondaryTextColor,
                          );
                        })
                      : _LocationLabel(
                          title: 'Your Location',
                          subtitle: 'Tap to select address',
                          primaryColor: primaryTextColor,
                          secondaryColor: secondaryTextColor,
                        ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),

        // Single frosted-glass notification bell pill isolated with RepaintBoundary
        RepaintBoundary(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Material(
                color: pillFill,
                borderRadius: BorderRadius.circular(13),
                child: InkWell(
                  onTap: () => Get.toNamed(AppRoutes.notifications),
                  borderRadius: BorderRadius.circular(13),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: pillBorder, width: 1),
                    ),
                    alignment: Alignment.center,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Icon(
                          Icons.notifications_none_rounded,
                          color: primaryTextColor,
                          size: 20,
                        ),
                        Positioned(
                          top: -1,
                          right: -1,
                          child: Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFB7185),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: dotBorderColor,
                                width: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchAndCartRow({
    required bool isDark,
    required Color accentColor,
    required Color primaryTextColor,
    required Color dotBorderColor,
    required bool useDarkText,
  }) {
    final surfaceColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final dividerColor =
        isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final pillFill = useDarkText
        ? Colors.white.withValues(alpha: 0.45)
        : Colors.white.withValues(alpha: 0.16);
    final pillBorder = useDarkText
        ? Colors.white.withValues(alpha: 0.72)
        : Colors.white.withValues(alpha: 0.28);
    final cartController = HomeServicesCartController.instance;

    return Row(
      children: [
        // Left (Expanded): Rounded white pill search bar with Mic inside right end
        Expanded(
          child: Material(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(24),
            elevation: 0,
            child: InkWell(
              onTap: onSearchTap,
              borderRadius: BorderRadius.circular(24),
              child: Container(
                height: 46,
                padding: const EdgeInsets.only(left: 14, right: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.white.withValues(alpha: 0.85),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color:
                          Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(Icons.search_rounded, color: accentColor, size: 21),
                    const SizedBox(width: 9),
                    Expanded(child: _RotatingSearchHint(isDark: isDark)),
                    Container(
                      width: 1,
                      height: 20,
                      color: dividerColor,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                    IconButton(
                      tooltip: 'Voice search',
                      constraints:
                          const BoxConstraints(minWidth: 38, minHeight: 38),
                      padding: EdgeInsets.zero,
                      icon: Icon(Icons.mic_rounded,
                          color: accentColor, size: 20),
                      onPressed: onVoiceSearchTap,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),

        // Right (48x48): Selective frosted-glass Cart button with live badge
        RepaintBoundary(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Material(
                color: pillFill,
                borderRadius: BorderRadius.circular(15),
                child: InkWell(
                  onTap: () => Get.toNamed(ServicePageRoutes.myCart),
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: pillBorder, width: 1),
                    ),
                    alignment: Alignment.center,
                    child: Obx(() {
                      final count = cartController.totalCartCount;
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Icon(
                            Icons.shopping_cart_outlined,
                            color: primaryTextColor,
                            size: 21,
                          ),
                          if (count > 0)
                            Positioned(
                              top: -6,
                              right: -8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4.5,
                                  vertical: 1.5,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 16,
                                  minHeight: 16,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFB7185),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: dotBorderColor,
                                    width: 1.2,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    count > 9 ? '9+' : '$count',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      height: 1.0,
                                    ),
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
            ),
          ),
        ),
      ],
    );
  }
}

class _LocationLabel extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color primaryColor;
  final Color secondaryColor;

  const _LocationLabel({
    required this.title,
    required this.subtitle,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: primaryColor,
                  letterSpacing: -0.2,
                  height: 1.12,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: primaryColor,
              size: 17,
            ),
          ],
        ),
        Text(
          subtitle,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: secondaryColor,
            height: 1.12,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

/// Isolated stateful hint widget so rotating placeholder text never rebuilds
/// the hero gradient, greeting, or 5-card Bento Grid.
class _RotatingSearchHint extends StatefulWidget {
  final bool isDark;

  const _RotatingSearchHint({required this.isDark});

  @override
  State<_RotatingSearchHint> createState() => _RotatingSearchHintState();
}

class _RotatingSearchHintState extends State<_RotatingSearchHint> {
  static const List<String> _hints = [
    'Search for AC service, cleaning...',
    'Search washroom, kitchen cleaning...',
    'Search plumbing, pest control...',
    'Search doorstep car wash...',
  ];

  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      setState(() => _index = (_index + 1) % _hints.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      child: Align(
        key: ValueKey<int>(_index),
        alignment: Alignment.centerLeft,
        child: Text(
          _hints[_index],
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: widget.isDark
                ? const Color(0xFF94A3B8)
                : const Color(0xFF64748B),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
