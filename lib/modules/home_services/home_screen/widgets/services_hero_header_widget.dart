import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sewasetu/app/routes/app_routes.dart';
import 'package:sewasetu/features/location_slot/location_slot.dart';
import 'package:sewasetu/features/wallet/controllers/wallet_controller.dart';
import 'package:sewasetu/modules/home/controllers/home_controller.dart';
import 'package:sewasetu/modules/home_services/controller/home_services_cart_controller.dart';
import 'package:sewasetu/modules/home_services/services_routes/service_page_routes.dart';
import '../models/festival_theme_config.dart';
import 'festival_hero_animation_layer.dart';
import 'festival_hero_artwork.dart';
import 'services_bento_grid_widget.dart';

/// Top scrollable Location + single frosted Notification bell strip.
/// Placed inside a `SliverToBoxAdapter` so it scrolls naturally offscreen.
class ServicesHeroLocationBar extends StatelessWidget {
  final FestivalThemeConfig festivalTheme;

  const ServicesHeroLocationBar({
    super.key,
    required this.festivalTheme,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final homeController = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : null;
    final locationSlotController = LocationSlotController.instance;
    final walletController = WalletController.instance;
    final gradientColors = festivalTheme.resolvedGradient(isDark: isDark);
    final useDarkText = !isDark && festivalTheme.usesDarkTextOnLight;
    final primaryTextColor =
        useDarkText ? const Color(0xFF0F172A) : Colors.white;
    final secondaryTextColor = useDarkText
        ? const Color(0xFF1E293B).withValues(alpha: 0.78)
        : Colors.white.withValues(alpha: 0.86);
    final pillFill = useDarkText
        ? Colors.white.withValues(alpha: 0.45)
        : Colors.white.withValues(alpha: 0.16);
    final pillBorder = useDarkText
        ? Colors.white.withValues(alpha: 0.72)
        : Colors.white.withValues(alpha: 0.28);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            gradientColors.first,
            gradientColors.length > 1
                ? gradientColors[1]
                : gradientColors.first,
          ],
        ),
      ),
      child: Stack(
        children: [
          // Whisper-thin top-edge cultural motif
          if (festivalTheme.motifFamily != FestivalMotifFamily.none)
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: FestivalAmbientLayer(
                    effectType: FestivalEffectType.ambientShimmer,
                    themeId: festivalTheme.id,
                    motifFamily: festivalTheme.motifFamily,
                  ),
                ),
              ),
            ),

          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Left: Expanded Location Block (short label + 6dp live status dot + 1-line address)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => SavedAddressesSheet.show(context),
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
                            child: Obx(() {
                              final saved =
                                  locationSlotController.selectedAddress.value;
                              final serviceability = locationSlotController
                                  .activeServiceability.value;
                              final isServiceable =
                                  serviceability?.isServiceable ?? true;

                              if (saved != null) {
                                return _LocationLabel(
                                  title: saved.shortHeaderTitle,
                                  subtitle: saved.formattedSingleLine,
                                  primaryColor: primaryTextColor,
                                  secondaryColor: secondaryTextColor,
                                  isServiceable: isServiceable,
                                  onUnserviceableDotTap: !isServiceable
                                      ? () => UnserviceableAreaSheet.show(
                                            context,
                                            address: saved,
                                          )
                                      : null,
                                );
                              }

                              if (homeController != null) {
                                final rawTitle =
                                    homeController.locationTitle.trim();
                                final title = _resolveShortLocationLabel(
                                  rawTitle,
                                );
                                final subtitle = homeController
                                        .locationService.isLocating.value
                                    ? 'Detecting location...'
                                    : homeController.locationSubtitle;
                                return _LocationLabel(
                                  title: title,
                                  subtitle: subtitle,
                                  primaryColor: primaryTextColor,
                                  secondaryColor: secondaryTextColor,
                                  isServiceable: isServiceable,
                                );
                              }

                              return _LocationLabel(
                                title: 'Location',
                                subtitle: 'Tap to select address',
                                primaryColor: primaryTextColor,
                                secondaryColor: secondaryTextColor,
                                isServiceable: isServiceable,
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Right: [ 🪙 ₹150 ] [ 🔔 ] cluster (8dp spacing)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 1. Elongated Frosted Wallet / Cashback Pill (height: 36, pill radius)
                      RepaintBoundary(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                            child: Material(
                              color: pillFill,
                              borderRadius: BorderRadius.circular(999),
                              child: InkWell(
                                onTap: () => Get.toNamed(AppRoutes.wallet),
                                borderRadius: BorderRadius.circular(999),
                                child: Container(
                                  height: 36,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    border:
                                        Border.all(color: pillBorder, width: 1),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.monetization_on_rounded,
                                        color: Color(0xFFFBBF24),
                                        size: 16,
                                      ),
                                      const SizedBox(width: 4),
                                      Obx(
                                        () => _buildWalletText(
                                          walletController.totalBalance,
                                          primaryTextColor,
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
                      const SizedBox(width: 8),

                      // 2. Compact Circular Frosted Notification Bell (36x36)
                      RepaintBoundary(
                        child: ClipOval(
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                            child: Material(
                              color: pillFill,
                              shape: const CircleBorder(),
                              child: InkWell(
                                onTap: () =>
                                    Get.toNamed(AppRoutes.notifications),
                                customBorder: const CircleBorder(),
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border:
                                        Border.all(color: pillBorder, width: 1),
                                  ),
                                  alignment: Alignment.center,
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Icon(
                                        Icons.notifications_none_rounded,
                                        color: primaryTextColor,
                                        size: 19,
                                      ),
                                      Positioned(
                                        top: 0,
                                        right: 0,
                                        child: Container(
                                          width: 7,
                                          height: 7,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFEF4444),
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: gradientColors.first,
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
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _resolveShortLocationLabel(String rawTitle) {
    if (rawTitle.isEmpty ||
        rawTitle.toLowerCase() == 'current location' ||
        rawTitle.toLowerCase() == 'your location') {
      return 'Location';
    }
    return rawTitle.split(',').first.trim();
  }

  Widget _buildWalletText(double balance, Color textColor) {
    final label =
        balance > 0 ? '₹${balance.toStringAsFixed(0)}' : 'Earn ₹100';
    return Text(
      label,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: textColor,
        letterSpacing: -0.1,
      ),
      maxLines: 1,
    );
  }
}

/// Pinned `SliverPersistentHeaderDelegate` keeping the Search Bar (with Mic)
/// and Cart Button sticky directly below the status bar on scroll.
///
/// Smoothly transitions from seamless transparent gradient blend (unscrolled)
/// to a selective-glassmorphism frosted sticky header (scrolled).
class ServicesStickySearchCartDelegate extends SliverPersistentHeaderDelegate {
  final FestivalThemeConfig festivalTheme;
  final double topPadding;
  final bool isPinned;
  final bool isDark;
  final VoidCallback onSearchTap;
  final VoidCallback onVoiceSearchTap;

  static const double barContentHeight = 56;

  ServicesStickySearchCartDelegate({
    required this.festivalTheme,
    required this.topPadding,
    required this.isPinned,
    required this.isDark,
    required this.onSearchTap,
    required this.onVoiceSearchTap,
  });

  @override
  double get minExtent => (isPinned ? topPadding : 0) + barContentHeight;

  @override
  double get maxExtent => (isPinned ? topPadding : 0) + barContentHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final gradientColors = festivalTheme.resolvedGradient(isDark: isDark);
    final useDarkText = !isDark && festivalTheme.usesDarkTextOnLight;
    final stuck = isPinned;

    final frostedBg = isDark
        ? const Color(0xFF0F172A).withValues(alpha: 0.80)
        : Colors.white.withValues(alpha: 0.84);
    final borderBottomColor = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : const Color(0xFFE2E8F0);

    final cartIconColor = stuck
        ? (isDark ? Colors.white : const Color(0xFF0F172A))
        : (useDarkText ? const Color(0xFF0F172A) : Colors.white);
    final cartFill = stuck
        ? (isDark
            ? const Color(0xFF1E293B).withValues(alpha: 0.85)
            : Colors.white.withValues(alpha: 0.92))
        : (useDarkText
            ? Colors.white.withValues(alpha: 0.45)
            : Colors.white.withValues(alpha: 0.16));
    final cartBorder = stuck
        ? (isDark
            ? Colors.white.withValues(alpha: 0.14)
            : const Color(0xFFE2E8F0))
        : (useDarkText
            ? Colors.white.withValues(alpha: 0.72)
            : Colors.white.withValues(alpha: 0.28));

    final rowContent = Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        (stuck ? topPadding : 0) + 5,
        16,
        7,
      ),
      child: _SearchAndCartRow(
        isDark: isDark,
        accentColor: festivalTheme.accentColor,
        searchHints: festivalTheme.searchHints,
        cartIconColor: cartIconColor,
        cartFill: cartFill,
        cartBorder: cartBorder,
        badgeBorderColor:
            stuck ? (isDark ? const Color(0xFF0F172A) : Colors.white) : gradientColors.first,
        onSearchTap: onSearchTap,
        onVoiceSearchTap: onVoiceSearchTap,
        elevatedBorder: stuck,
      ),
    );

    if (!stuck) {
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              gradientColors.first,
              gradientColors.length > 1
                  ? gradientColors[1]
                  : gradientColors.first,
            ],
          ),
        ),
        child: rowContent,
      );
    }

    return RepaintBoundary(
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: frostedBg,
              border: Border(
                bottom: BorderSide(color: borderBottomColor, width: 1),
              ),
            ),
            child: rowContent,
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant ServicesStickySearchCartDelegate oldDelegate) {
    return oldDelegate.festivalTheme.id != festivalTheme.id ||
        oldDelegate.festivalTheme.festivalTitle != festivalTheme.festivalTitle ||
        oldDelegate.isPinned != isPinned ||
        oldDelegate.isDark != isDark ||
        oldDelegate.topPadding != topPadding;
  }
}

/// Luminous multi-stop festival hero continuation wrapping the greeting,
/// larger seamless cultural artwork (`140dp`), Tap-to-Celebrate sparkle burst,
/// and the dynamically synced 5-card Bento Grid completely inside the gradient.
class ServicesHeroHeaderWidget extends StatefulWidget {
  final FestivalThemeConfig festivalTheme;
  final VoidCallback onSearchTap;
  final VoidCallback onVoiceSearchTap;
  final ValueChanged<ServiceBentoItem> onBentoTap;
  final VoidCallback? onCelebrateTap;
  final bool showLocationAndSearch;

  const ServicesHeroHeaderWidget({
    super.key,
    required this.festivalTheme,
    required this.onSearchTap,
    required this.onVoiceSearchTap,
    required this.onBentoTap,
    this.onCelebrateTap,
    this.showLocationAndSearch = false,
  });

  @override
  State<ServicesHeroHeaderWidget> createState() =>
      _ServicesHeroHeaderWidgetState();
}

class _ServicesHeroHeaderWidgetState extends State<ServicesHeroHeaderWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sparkleBurst;
  bool _showBurst = false;

  @override
  void initState() {
    super.initState();
    _sparkleBurst = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _showBurst = false);
        }
      });
  }

  @override
  void dispose() {
    _sparkleBurst.dispose();
    super.dispose();
  }

  void _triggerCelebrate() {
    HapticFeedback.lightImpact();
    setState(() => _showBurst = true);
    _sparkleBurst.forward(from: 0);
    widget.onCelebrateTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = widget.festivalTheme;
    final gradientColors = theme.resolvedGradient(isDark: isDark);
    final useDarkText = !isDark && theme.usesDarkTextOnLight;
    final primaryTextColor =
        useDarkText ? const Color(0xFF0F172A) : Colors.white;
    final secondaryTextColor = useDarkText
        ? const Color(0xFF1E293B).withValues(alpha: 0.80)
        : Colors.white.withValues(alpha: 0.88);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(26)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
            stops: gradientColors.length == 3
                ? const [0.0, 0.56, 1.0]
                : null,
          ),
        ),
        child: Stack(
          children: [
            // Soft radiant right-side glow positioned behind cultural artwork
            Positioned(
              top: -28,
              right: -24,
              child: IgnorePointer(
                child: Container(
                  width: 210,
                  height: 210,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        theme.glowColor.withValues(alpha: isDark ? 0.16 : 0.24),
                        theme.glowColor.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Safe-zone 60/120fps Festival Ambient Layer
            Positioned.fill(
              child: FestivalAmbientLayer(
                effectType: theme.effectType,
                themeId: theme.id,
              ),
            ),

            // Localized tap-to-celebrate sparkle burst overlay
            if (_showBurst)
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _TapSparkleBurstPainter(
                        progress: _sparkleBurst,
                        color: theme.glowColor,
                      ),
                    ),
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Optional inline search row (when rendered standalone outside CustomScrollView)
                  if (widget.showLocationAndSearch) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                      child: _SearchAndCartRow(
                        isDark: isDark,
                        accentColor: theme.accentColor,
                        searchHints: theme.searchHints,
                        cartIconColor: primaryTextColor,
                        cartFill: Colors.white.withValues(alpha: 0.16),
                        cartBorder: Colors.white.withValues(alpha: 0.26),
                        badgeBorderColor: gradientColors.first,
                        onSearchTap: widget.onSearchTap,
                        onVoiceSearchTap: widget.onVoiceSearchTap,
                        elevatedBorder: false,
                      ),
                    ),
                  ],

                  // Left 55% Crisp Display Copy + Right 45% Larger Seamless Cultural Artwork
                  GestureDetector(
                    onTap: _triggerCelebrate,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 2, 10, 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            flex: 55,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  theme.greetingPrefix,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.1,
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
                                const SizedBox(height: 1),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    theme.festivalTitle,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      color: primaryTextColor,
                                      letterSpacing: -0.55,
                                      height: 1.08,
                                      shadows: const [
                                        Shadow(
                                          color: Colors.black38,
                                          blurRadius: 10,
                                          offset: Offset(0, 2),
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
                                      alpha: useDarkText ? 0.08 : 0.24,
                                    ),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.28),
                                      width: 0.85,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          theme.tagline,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 10.6,
                                            fontWeight: FontWeight.w700,
                                            color: primaryTextColor,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        size: 13,
                                        color: primaryTextColor.withValues(
                                          alpha: 0.85,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 45,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: FestivalHeroArtwork(
                                theme: theme,
                                size: 128,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 5-Card Asymmetric Bento Grid dynamically synced per festival
                  ServicesBentoGridWidget(
                    onItemTap: widget.onBentoTap,
                    featuredCardTitle: theme.featuredCardTitle,
                    featuredCardSubtitle: theme.featuredCardSubtitle,
                    featuredBadge: theme.featuredBadge,
                    featuredAccentColor: theme.accentColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchAndCartRow extends StatelessWidget {
  final bool isDark;
  final Color accentColor;
  final List<String> searchHints;
  final Color cartIconColor;
  final Color cartFill;
  final Color cartBorder;
  final Color badgeBorderColor;
  final VoidCallback onSearchTap;
  final VoidCallback onVoiceSearchTap;
  final bool elevatedBorder;

  const _SearchAndCartRow({
    required this.isDark,
    required this.accentColor,
    required this.searchHints,
    required this.cartIconColor,
    required this.cartFill,
    required this.cartBorder,
    required this.badgeBorderColor,
    required this.onSearchTap,
    required this.onVoiceSearchTap,
    required this.elevatedBorder,
  });

  @override
  Widget build(BuildContext context) {
    final surfaceColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final dividerColor =
        isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final cartController = HomeServicesCartController.instance;

    return Row(
      children: [
        Expanded(
          child: Material(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(24),
            elevation: 0,
            child: InkWell(
              onTap: onSearchTap,
              borderRadius: BorderRadius.circular(24),
              child: Container(
                height: 44,
                padding: const EdgeInsets.only(left: 14, right: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: elevatedBorder
                        ? (isDark
                            ? Colors.white.withValues(alpha: 0.14)
                            : const Color(0xFFE2E8F0))
                        : Colors.white.withValues(alpha: isDark ? 0.08 : 0.85),
                    width: 1,
                  ),
                  boxShadow: elevatedBorder
                      ? null
                      : [
                          BoxShadow(
                            color: Colors.black
                                .withValues(alpha: isDark ? 0.25 : 0.08),
                            blurRadius: 12,
                            offset: const Offset(0, 3),
                          ),
                        ],
                ),
                child: Row(
                  children: [
                    Icon(Icons.search_rounded, color: accentColor, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _RotatingSearchHint(
                        isDark: isDark,
                        hints: searchHints,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 18,
                      color: dividerColor,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                    IconButton(
                      tooltip: 'Voice search',
                      constraints:
                          const BoxConstraints(minWidth: 36, minHeight: 36),
                      padding: EdgeInsets.zero,
                      icon: Icon(Icons.mic_rounded,
                          color: accentColor, size: 19),
                      onPressed: onVoiceSearchTap,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        RepaintBoundary(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Material(
                color: cartFill,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: () => Get.toNamed(ServicePageRoutes.myCart),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: cartBorder, width: 1),
                    ),
                    alignment: Alignment.center,
                    child: Obx(() {
                      final count = cartController.totalCartCount;
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Icon(
                            Icons.shopping_cart_outlined,
                            color: cartIconColor,
                            size: 20,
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
                                    color: badgeBorderColor,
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
  final bool isServiceable;
  final VoidCallback? onUnserviceableDotTap;

  const _LocationLabel({
    required this.title,
    required this.subtitle,
    required this.primaryColor,
    required this.secondaryColor,
    this.isServiceable = true,
    this.onUnserviceableDotTap,
  });

  @override
  Widget build(BuildContext context) {
    final dotColor =
        isServiceable ? const Color(0xFF22C55E) : const Color(0xFFF59E0B);

    final statusDot = Container(
      width: 6,
      height: 6,
      margin: const EdgeInsets.only(right: 5),
      decoration: BoxDecoration(
        color: dotColor,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: dotColor.withValues(alpha: 0.65),
            blurRadius: 5,
            spreadRadius: 1,
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Subtle 6dp glowing status dot (green = serviceable, amber = coming soon)
            if (onUnserviceableDotTap != null)
              GestureDetector(
                onTap: onUnserviceableDotTap,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: statusDot,
                ),
              )
            else
              statusDot,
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

class _RotatingSearchHint extends StatefulWidget {
  final bool isDark;
  final List<String> hints;

  const _RotatingSearchHint({
    required this.isDark,
    required this.hints,
  });

  @override
  State<_RotatingSearchHint> createState() => _RotatingSearchHintState();
}

class _RotatingSearchHintState extends State<_RotatingSearchHint> {
  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || widget.hints.isEmpty) return;
      setState(() => _index = (_index + 1) % widget.hints.length);
    });
  }

  @override
  void didUpdateWidget(covariant _RotatingSearchHint oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_index >= widget.hints.length) _index = 0;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hint = widget.hints.isNotEmpty
        ? widget.hints[_index % widget.hints.length]
        : 'Search services...';

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      child: Align(
        key: ValueKey<String>(hint),
        alignment: Alignment.centerLeft,
        child: Text(
          hint,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.8,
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

/// 1-second localized sparkle burst shown on Tap-to-Celebrate micro-interaction.
class _TapSparkleBurstPainter extends CustomPainter {
  final Animation<double> progress;
  final Color color;

  _TapSparkleBurstPainter({
    required this.progress,
    required this.color,
  }) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final p = progress.value;
    final fade = (1.0 - p).clamp(0.0, 1.0);
    final eased = 1.0 - math.pow(1.0 - p, 3).toDouble();
    final center = Offset(size.width * 0.72, size.height * 0.28);

    for (int i = 0; i < 12; i++) {
      final angle = (i * math.pi * 2) / 12;
      final r = 16 + eased * 64;
      final pt = Offset(
        center.dx + math.cos(angle) * r,
        center.dy + math.sin(angle) * r,
      );
      canvas.drawCircle(
        pt,
        3.2 * fade,
        Paint()..color = color.withValues(alpha: fade * 0.9),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TapSparkleBurstPainter old) => false;
}
