import 'package:flutter/material.dart';

/// Reusable 60/120fps ambient effect presets for [FestivalAmbientLayer].
enum FestivalEffectType {
  fireworksAndEmbers,
  floatingPetalsAndSparkles,
  snowfallAndTwinkle,
  glidingKites,
  gulalColorPuffs,
  monsoonRainAndGlow,
  lanternsAndStars,
  tricolourRibbons,
  ambientShimmer;

  static FestivalEffectType fromKey(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final value in FestivalEffectType.values) {
      if (value.name.toLowerCase() == normalized) return value;
    }
    return FestivalEffectType.ambientShimmer;
  }
}

/// Subtle whisper-thin (8–10% opacity) cultural top-edge motif family.
enum FestivalMotifFamily {
  toran,
  gamosa,
  lights,
  arch,
  tricolour,
  none;

  static FestivalMotifFamily fromKey(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final value in FestivalMotifFamily.values) {
      if (value.name.toLowerCase() == normalized) return value;
    }
    return FestivalMotifFamily.none;
  }
}

/// All 18 Pan-India, regional, and custom brand theme identifiers.
abstract final class FestivalThemeIds {
  static const String defaultTheme = 'default';
  static const String ganeshChaturthi = 'ganesh_chaturthi';
  static const String diwali = 'diwali';
  static const String chhathPuja = 'chhath_puja';
  static const String saraswatiPuja = 'saraswati_puja';
  static const String durgaPuja = 'durga_puja';
  static const String bihu = 'bihu';
  static const String sawan = 'sawan';
  static const String holi = 'holi';
  static const String eid = 'eid';
  static const String christmas = 'christmas';
  static const String newYear = 'new_year';
  static const String makarSankranti = 'makar_sankranti';
  static const String rakshaBandhan = 'raksha_bandhan';
  static const String janmashtami = 'janmashtami';
  static const String dussehra = 'dussehra';
  static const String republicDay = 'republic_day';
  static const String independenceDay = 'independence_day';
}

/// API/JSON-ready configuration for the Pan-India Festival Theme Engine.
///
/// Drives luminous 3-stop gradients, cultural artwork, top-edge motifs,
/// safe-zone ambient effects, festival-specific featured Bento copy,
/// contextual search placeholder hints, and dynamic bottom-nav accents.
@immutable
class FestivalThemeConfig {
  final String id;
  final String chipLabel;
  final String greetingPrefix;
  final String festivalTitle;
  final String tagline;
  final String? heroArtworkAsset;
  final String? artworkUrl;
  final String artworkType;
  final FestivalEffectType effectType;
  final FestivalMotifFamily motifFamily;
  final List<String> gradientHexColors;
  final String accentHex;
  final String glowHex;
  final String featuredCardTitle;
  final String featuredCardSubtitle;
  final String featuredBadge;
  final List<String> searchHints;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final String? deepLinkRoute;

  const FestivalThemeConfig({
    required this.id,
    String? chipLabel,
    required this.greetingPrefix,
    required this.festivalTitle,
    required this.tagline,
    this.heroArtworkAsset,
    this.artworkUrl,
    required this.artworkType,
    this.effectType = FestivalEffectType.ambientShimmer,
    this.motifFamily = FestivalMotifFamily.none,
    required this.gradientHexColors,
    required this.accentHex,
    String? glowHex,
    this.featuredCardTitle = 'Home\nCleaning',
    this.featuredCardSubtitle = 'Best Deals',
    this.featuredBadge = 'SPECIAL',
    this.searchHints = const [
      'Search for AC service, cleaning...',
      'Search washroom, kitchen cleaning...',
      'Search plumbing, pest control...',
      'Search doorstep car wash...',
    ],
    required this.startDate,
    required this.endDate,
    this.isActive = true,
    this.deepLinkRoute,
  })  : chipLabel = chipLabel ?? festivalTitle,
        glowHex = glowHex ?? '#FDE68A';

  factory FestivalThemeConfig.fromJson(Map<String, dynamic> json) {
    final rawColors = json['gradient_colors'] as List<dynamic>?;
    final rawHints = json['search_hints'] as List<dynamic>?;
    final title = json['festival_title'] as String? ?? 'Oji One';
    return FestivalThemeConfig(
      id: json['id'] as String? ?? FestivalThemeIds.defaultTheme,
      chipLabel: json['chip_label'] as String? ?? title,
      greetingPrefix: json['greeting_prefix'] as String? ?? 'Welcome to',
      festivalTitle: title,
      tagline: json['tagline'] as String? ?? 'Trusted Experts at Your Doorstep',
      heroArtworkAsset: json['hero_artwork_asset'] as String?,
      artworkUrl: json['artwork_url'] as String?,
      artworkType: json['artwork_type'] as String? ?? 'default',
      effectType: FestivalEffectType.fromKey(json['effect_type'] as String?),
      motifFamily: FestivalMotifFamily.fromKey(json['motif_family'] as String?),
      gradientHexColors: rawColors != null && rawColors.isNotEmpty
          ? rawColors.map((e) => e.toString()).toList()
          : const ['#064E3B', '#0F766E', '#14B8A6'],
      accentHex: json['accent_hex'] as String? ?? '#0F766E',
      glowHex: json['glow_hex'] as String? ?? '#FDE68A',
      featuredCardTitle:
          json['featured_card_title'] as String? ?? 'Home\nCleaning',
      featuredCardSubtitle:
          json['featured_card_subtitle'] as String? ?? 'Best Deals',
      featuredBadge: json['featured_badge'] as String? ?? 'SPECIAL',
      searchHints: rawHints != null && rawHints.isNotEmpty
          ? rawHints.map((e) => e.toString()).toList()
          : const [
              'Search for AC service, cleaning...',
              'Search washroom, kitchen cleaning...',
              'Search plumbing, pest control...',
              'Search doorstep car wash...',
            ],
      startDate: DateTime.tryParse(json['start_date'] as String? ?? '') ??
          DateTime(2020, 1, 1),
      endDate: DateTime.tryParse(json['end_date'] as String? ?? '') ??
          DateTime(2099, 12, 31),
      isActive: json['is_active'] as bool? ?? true,
      deepLinkRoute: json['deep_link_route'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'chip_label': chipLabel,
        'greeting_prefix': greetingPrefix,
        'festival_title': festivalTitle,
        'tagline': tagline,
        'hero_artwork_asset': heroArtworkAsset,
        'artwork_url': artworkUrl,
        'artwork_type': artworkType,
        'effect_type': effectType.name,
        'motif_family': motifFamily.name,
        'gradient_colors': gradientHexColors,
        'accent_hex': accentHex,
        'glow_hex': glowHex,
        'featured_card_title': featuredCardTitle,
        'featured_card_subtitle': featuredCardSubtitle,
        'featured_badge': featuredBadge,
        'search_hints': searchHints,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'is_active': isActive,
        'deep_link_route': deepLinkRoute,
      };

  FestivalThemeConfig copyWith({
    String? festivalTitle,
    String? tagline,
    String? greetingPrefix,
    List<String>? gradientHexColors,
    String? accentHex,
    String? artworkUrl,
  }) {
    return FestivalThemeConfig(
      id: id,
      chipLabel: chipLabel,
      greetingPrefix: greetingPrefix ?? this.greetingPrefix,
      festivalTitle: festivalTitle ?? this.festivalTitle,
      tagline: tagline ?? this.tagline,
      heroArtworkAsset: heroArtworkAsset,
      artworkUrl: artworkUrl ?? this.artworkUrl,
      artworkType: artworkType,
      effectType: effectType,
      motifFamily: motifFamily,
      gradientHexColors: gradientHexColors ?? this.gradientHexColors,
      accentHex: accentHex ?? this.accentHex,
      glowHex: glowHex,
      featuredCardTitle: featuredCardTitle,
      featuredCardSubtitle: featuredCardSubtitle,
      featuredBadge: featuredBadge,
      searchHints: searchHints,
      startDate: startDate,
      endDate: endDate,
      isActive: isActive,
      deepLinkRoute: deepLinkRoute,
    );
  }

  bool isActiveOn(DateTime date) {
    if (!isActive) return false;
    final day = DateTime(date.year, date.month, date.day);
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    return !day.isBefore(start) && !day.isAfter(end);
  }

  Color get accentColor => _parseHex(accentHex, const Color(0xFF0F766E));
  Color get glowColor => _parseHex(glowHex, const Color(0xFFFDE68A));

  Color get primaryGradientColor => _parseHex(
        gradientHexColors.isNotEmpty ? gradientHexColors.first : '#064E3B',
        const Color(0xFF064E3B),
      );

  Color get secondaryGradientColor => _parseHex(
        gradientHexColors.length > 1 ? gradientHexColors[1] : '#0F766E',
        const Color(0xFF0F766E),
      );

  Color get tertiaryGradientColor => _parseHex(
        gradientHexColors.length > 2
            ? gradientHexColors[2]
            : gradientHexColors.last,
        secondaryGradientColor,
      );

  List<Color> resolvedGradient({required bool isDark}) {
    final raw = gradientHexColors
        .map((hex) => _parseHex(hex, const Color(0xFF0F766E)))
        .toList();
    if (!isDark) return raw;
    return raw
        .asMap()
        .entries
        .map(
          (entry) => Color.lerp(
            const Color(0xFF0B1418),
            entry.value,
            entry.key == 0 ? 0.50 : 0.44,
          )!,
        )
        .toList();
  }

  /// Ensures crisp white text over the left-side hero gradient.
  bool get usesDarkTextOnLight {
    final l1 = primaryGradientColor.computeLuminance();
    final l2 = secondaryGradientColor.computeLuminance();
    return ((l1 + l2) / 2) > 0.62;
  }
}

/// Alias matching alternate naming conventions.
typedef FestivalThemeModel = FestivalThemeConfig;

/// Centralized Pan-India festival preset catalog & resolver (18 total presets).
abstract final class SeasonalThemeProvider {
  static const String? activeThemeId = null;

  static const List<Map<String, dynamic>> presetsJson = [
    // 1. Default (Custom Brand Theme)
    {
      'id': FestivalThemeIds.defaultTheme,
      'chip_label': 'Default',
      'greeting_prefix': 'Welcome to',
      'festival_title': 'Oji One',
      'tagline': 'Trusted Experts at Your Doorstep',
      'artwork_type': 'default',
      'effect_type': 'ambientShimmer',
      'motif_family': 'none',
      'gradient_colors': ['#064E3B', '#0F766E', '#0D9488'],
      'accent_hex': '#0F766E',
      'glow_hex': '#5EEAD4',
      'featured_card_title': 'Home\nCleaning',
      'featured_card_subtitle': 'Best Deals',
      'featured_badge': 'SPECIAL',
      'search_hints': [
        'Search for AC service, cleaning...',
        'Search washroom, kitchen cleaning...',
        'Search plumbing, pest control...',
        'Search doorstep car wash...',
      ],
      'start_date': '2020-01-01T00:00:00',
      'end_date': '2099-12-31T23:59:59',
      'is_active': true,
    },
    // 2. Ganesh Chaturthi (Ganpati) — Flagship Theme
    {
      'id': FestivalThemeIds.ganeshChaturthi,
      'chip_label': 'Ganpati',
      'greeting_prefix': 'Ganpati Bappa Morya!',
      'festival_title': 'Ganesh Chaturthi',
      'tagline': 'Spotless Home to Welcome Bappa',
      'hero_artwork_asset': 'assets/festivals/ganesh_chaturthi.jpg',
      'artwork_type': 'ganpati',
      'effect_type': 'floatingPetalsAndSparkles',
      'motif_family': 'toran',
      'gradient_colors': ['#7C2D12', '#C2410C', '#EA580C'],
      'accent_hex': '#C2410C',
      'glow_hex': '#FDE047',
      'featured_card_title': 'Bappa\nHome Prep',
      'featured_card_subtitle': 'Festive Clean',
      'featured_badge': 'GANPATI',
      'search_hints': [
        'Search pooja room & home cleaning...',
        'Search kitchen, sofa, bathroom clean...',
        'Search lighting & electrician...',
      ],
      'start_date': '2027-09-02T00:00:00',
      'end_date': '2027-09-14T23:59:59',
      'is_active': true,
    },
    // 3. Diwali
    {
      'id': FestivalThemeIds.diwali,
      'chip_label': 'Diwali',
      'greeting_prefix': 'Happy',
      'festival_title': 'Diwali',
      'tagline': 'Light Up a Spotless Home!',
      'hero_artwork_asset': 'assets/festivals/diwali.jpg',
      'artwork_type': 'diya',
      'effect_type': 'fireworksAndEmbers',
      'motif_family': 'lights',
      'gradient_colors': ['#1E1B4B', '#4C1D95', '#B45309'],
      'accent_hex': '#D97706',
      'glow_hex': '#FDE047',
      'featured_card_title': 'Diwali\nSparkle',
      'featured_card_subtitle': 'Full Home Clean',
      'featured_badge': 'DIWALI',
      'search_hints': [
        'Search full home deep cleaning...',
        'Search home painting & polish...',
        'Search fairy lights electrician...',
      ],
      'start_date': '2027-10-20T00:00:00',
      'end_date': '2027-11-05T23:59:59',
      'is_active': true,
    },
    // 4. Chhath Puja
    {
      'id': FestivalThemeIds.chhathPuja,
      'chip_label': 'Chhath Puja',
      'greeting_prefix': 'Happy',
      'festival_title': 'Chhath Puja',
      'tagline': 'Pure & Sacred Home Care',
      'hero_artwork_asset': 'assets/festivals/chhath_puja.jpg',
      'artwork_type': 'chhath',
      'effect_type': 'lanternsAndStars',
      'motif_family': 'toran',
      'gradient_colors': ['#4C0519', '#B45309', '#EA580C'],
      'accent_hex': '#C2410C',
      'glow_hex': '#FDE047',
      'featured_card_title': 'Chhath\nDeep Clean',
      'featured_card_subtitle': 'Kitchen & Home',
      'featured_badge': 'SACRED',
      'search_hints': [
        'Search kitchen, tank, full home clean...',
        'Search sacred pooja area cleaning...',
        'Search washroom sanitization...',
      ],
      'start_date': '2027-11-06T00:00:00',
      'end_date': '2027-11-12T23:59:59',
      'is_active': true,
    },
    // 5. Saraswati Puja (Basant Panchami)
    {
      'id': FestivalThemeIds.saraswatiPuja,
      'chip_label': 'Saraswati Puja',
      'greeting_prefix': 'Happy',
      'festival_title': 'Saraswati Puja',
      'tagline': 'Bright, Pure & Blessed Beginnings',
      'hero_artwork_asset': 'assets/festivals/saraswati_puja.jpg',
      'artwork_type': 'saraswati',
      'effect_type': 'floatingPetalsAndSparkles',
      'motif_family': 'toran',
      'gradient_colors': ['#78350F', '#B45309', '#D97706'],
      'accent_hex': '#B45309',
      'glow_hex': '#FEF08A',
      'featured_card_title': 'Festive\nCleaning',
      'featured_card_subtitle': 'Bright & Pure',
      'featured_badge': 'BASANT',
      'search_hints': [
        'Search study & home deep cleaning...',
        'Search sofa, floor & kitchen clean...',
        'Search home tuition & repairs...',
      ],
      'start_date': '2027-02-09T00:00:00',
      'end_date': '2027-02-14T23:59:59',
      'is_active': true,
    },
    // 6. Durga Puja / Navratri
    {
      'id': FestivalThemeIds.durgaPuja,
      'chip_label': 'Durga Puja',
      'greeting_prefix': 'Shubho',
      'festival_title': 'Durga Puja',
      'tagline': 'Get Your Home Festive-Ready!',
      'hero_artwork_asset': 'assets/festivals/durga_puja.jpg',
      'artwork_type': 'durga',
      'effect_type': 'floatingPetalsAndSparkles',
      'motif_family': 'toran',
      'gradient_colors': ['#4C0519', '#991B1B', '#B45309'],
      'accent_hex': '#B91C1C',
      'glow_hex': '#FDE047',
      'featured_card_title': 'Puja Ready\nHome',
      'featured_card_subtitle': 'Deep Cleaning',
      'featured_badge': 'PUJA',
      'search_hints': [
        'Search full home puja cleaning...',
        'Search sofa & curtain cleaning...',
        'Search festive painting touch-up...',
      ],
      'start_date': '2027-10-05T00:00:00',
      'end_date': '2027-10-12T23:59:59',
      'is_active': true,
    },
    // 7. Bihu (Rongali / Magh Bihu)
    {
      'id': FestivalThemeIds.bihu,
      'chip_label': 'Bihu',
      'greeting_prefix': 'Happy',
      'festival_title': 'Bihu',
      'tagline': 'Celebrate Spring with a Fresh Home!',
      'hero_artwork_asset': 'assets/festivals/bihu.jpg',
      'artwork_type': 'bihu',
      'effect_type': 'floatingPetalsAndSparkles',
      'motif_family': 'gamosa',
      'gradient_colors': ['#4C0519', '#991B1B', '#065F46'],
      'accent_hex': '#B91C1C',
      'glow_hex': '#FDE68A',
      'featured_card_title': 'Bihu\nHome Care',
      'featured_card_subtitle': 'Festive Deals',
      'featured_badge': 'BIHU',
      'search_hints': [
        'Search kitchen & guest room clean...',
        'Search doorstep car & bike wash...',
        'Search AC service before summer...',
      ],
      'start_date': '2027-04-12T00:00:00',
      'end_date': '2027-04-18T23:59:59',
      'is_active': true,
    },
    // 8. Sawan (Shravan)
    {
      'id': FestivalThemeIds.sawan,
      'chip_label': 'Sawan',
      'greeting_prefix': 'Shubh',
      'festival_title': 'Sawan',
      'tagline': 'Monsoon-Proof Home & Car Care',
      'hero_artwork_asset': 'assets/festivals/sawan.jpg',
      'artwork_type': 'sawan',
      'effect_type': 'monsoonRainAndGlow',
      'motif_family': 'none',
      'gradient_colors': ['#022C22', '#065F46', '#0D9488'],
      'accent_hex': '#047857',
      'glow_hex': '#6EE7B7',
      'featured_card_title': 'Monsoon\nCare',
      'featured_card_subtitle': 'Tank & Car Wash',
      'featured_badge': 'SAWAN',
      'search_hints': [
        'Search tank cleaning, doorstep car wash...',
        'Search pest control & seepage fix...',
        'Search washroom deep cleaning...',
      ],
      'start_date': '2027-07-18T00:00:00',
      'end_date': '2027-08-10T23:59:59',
      'is_active': true,
    },
    // 9. Holi
    {
      'id': FestivalThemeIds.holi,
      'chip_label': 'Holi',
      'greeting_prefix': 'Happy',
      'festival_title': 'Holi',
      'tagline': 'Pre & Post-Holi Deep Cleaning Ready!',
      'artwork_type': 'holi',
      'effect_type': 'gulalColorPuffs',
      'motif_family': 'none',
      'gradient_colors': ['#701A75', '#BE185D', '#0D9488'],
      'accent_hex': '#BE185D',
      'glow_hex': '#FDE047',
      'featured_card_title': 'Post-Holi\nWash',
      'featured_card_subtitle': 'Sofa & Floors',
      'featured_badge': 'HOLI',
      'search_hints': [
        'Search sofa, floor, car wash...',
        'Search stain removal & balcony clean...',
        'Search washroom deep cleaning...',
      ],
      'start_date': '2027-03-18T00:00:00',
      'end_date': '2027-03-26T23:59:59',
      'is_active': true,
    },
    // 10. Eid (Eid-ul-Fitr / Eid-ul-Adha)
    {
      'id': FestivalThemeIds.eid,
      'chip_label': 'Eid',
      'greeting_prefix': 'Eid Mubarak',
      'festival_title': 'Eid Celebrations',
      'tagline': 'Sparkle & Shine for Your Guests!',
      'hero_artwork_asset': 'assets/festivals/eid.jpg',
      'artwork_type': 'eid',
      'effect_type': 'lanternsAndStars',
      'motif_family': 'arch',
      'gradient_colors': ['#022C22', '#065F46', '#1E3A5F'],
      'accent_hex': '#0F766E',
      'glow_hex': '#FDE047',
      'featured_card_title': 'Guest-Ready\nHome',
      'featured_card_subtitle': 'Sofa & Kitchen',
      'featured_badge': 'EID',
      'search_hints': [
        'Search sofa, carpet & dining clean...',
        'Search kitchen chimney deep clean...',
        'Search AC service for guests...',
      ],
      'start_date': '2027-03-08T00:00:00',
      'end_date': '2027-03-12T23:59:59',
      'is_active': true,
    },
    // 11. Christmas
    {
      'id': FestivalThemeIds.christmas,
      'chip_label': 'Christmas',
      'greeting_prefix': 'Merry',
      'festival_title': 'Christmas',
      'tagline': 'Cozy, Clean Holiday Celebrations!',
      'hero_artwork_asset': 'assets/festivals/christmas.jpg',
      'artwork_type': 'tree',
      'effect_type': 'snowfallAndTwinkle',
      'motif_family': 'lights',
      'gradient_colors': ['#0F172A', '#065F46', '#991B1B'],
      'accent_hex': '#B91C1C',
      'glow_hex': '#FDE68A',
      'featured_card_title': 'Holiday\nDeep Clean',
      'featured_card_subtitle': 'Cozy Home Prep',
      'featured_badge': 'XMAS',
      'search_hints': [
        'Search living room & sofa clean...',
        'Search kitchen & oven cleaning...',
        'Search holiday light electrician...',
      ],
      'start_date': '2027-12-18T00:00:00',
      'end_date': '2027-12-25T23:59:59',
      'is_active': true,
    },
    // 12. Happy New Year
    {
      'id': FestivalThemeIds.newYear,
      'chip_label': 'New Year',
      'greeting_prefix': 'Happy',
      'festival_title': 'New Year',
      'tagline': 'Fresh Home, Fresh Start!',
      'artwork_type': 'sparkles',
      'effect_type': 'fireworksAndEmbers',
      'motif_family': 'lights',
      'gradient_colors': ['#0F172A', '#1E3A8A', '#B45309'],
      'accent_hex': '#B45309',
      'glow_hex': '#FDE047',
      'featured_card_title': 'New Year\nRefresh',
      'featured_card_subtitle': 'Full Home Clean',
      'featured_badge': '2027',
      'search_hints': [
        'Search full home refresh cleaning...',
        'Search sofa, kitchen & AC service...',
        'Search doorstep car wash...',
      ],
      'start_date': '2026-12-26T00:00:00',
      'end_date': '2027-01-11T23:59:59',
      'is_active': true,
    },
    // 13. Makar Sankranti
    {
      'id': FestivalThemeIds.makarSankranti,
      'chip_label': 'Makar Sankranti',
      'greeting_prefix': 'Happy',
      'festival_title': 'Makar Sankranti',
      'tagline': 'Fresh Home, Festive Vibes!',
      'hero_artwork_asset': 'assets/festivals/makar_sankranti.jpg',
      'artwork_type': 'kite',
      'effect_type': 'glidingKites',
      'motif_family': 'none',
      'gradient_colors': ['#0C4A6E', '#0284C7', '#0EA5E9'],
      'accent_hex': '#0284C7',
      'glow_hex': '#BAE6FD',
      'featured_card_title': 'Terrace &\nHome Clean',
      'featured_card_subtitle': 'Festive Deals',
      'featured_badge': 'SPECIAL',
      'search_hints': [
        'Search terrace & balcony cleaning...',
        'Search tank & kitchen cleaning...',
        'Search doorstep car wash...',
      ],
      'start_date': '2027-01-12T00:00:00',
      'end_date': '2027-01-17T23:59:59',
      'is_active': true,
    },
    // 14. Raksha Bandhan
    {
      'id': FestivalThemeIds.rakshaBandhan,
      'chip_label': 'Raksha Bandhan',
      'greeting_prefix': 'Happy',
      'festival_title': 'Raksha Bandhan',
      'tagline': 'Welcome Family to a Spotless Home',
      'artwork_type': 'rakhi',
      'effect_type': 'floatingPetalsAndSparkles',
      'motif_family': 'toran',
      'gradient_colors': ['#831843', '#BE185D', '#B45309'],
      'accent_hex': '#BE185D',
      'glow_hex': '#FDE68A',
      'featured_card_title': 'Family\nHome Prep',
      'featured_card_subtitle': 'Quick Clean',
      'featured_badge': 'RAKHI',
      'search_hints': [
        'Search instant home & sofa clean...',
        'Search kitchen & guest washroom...',
        'Search AC check before guests...',
      ],
      'start_date': '2027-08-16T00:00:00',
      'end_date': '2027-08-19T23:59:59',
      'is_active': true,
    },
    // 15. Janmashtami
    {
      'id': FestivalThemeIds.janmashtami,
      'chip_label': 'Janmashtami',
      'greeting_prefix': 'Happy',
      'festival_title': 'Janmashtami',
      'tagline': 'Pure & Joyful Festive Prep',
      'artwork_type': 'janmashtami',
      'effect_type': 'lanternsAndStars',
      'motif_family': 'toran',
      'gradient_colors': ['#172554', '#1E3A8A', '#B45309'],
      'accent_hex': '#1D4ED8',
      'glow_hex': '#FDE047',
      'featured_card_title': 'Festive\nHome Prep',
      'featured_card_subtitle': 'Pooja & Clean',
      'featured_badge': 'FESTIVE',
      'search_hints': [
        'Search pooja room & floor cleaning...',
        'Search kitchen & tank cleaning...',
        'Search lighting electrician...',
      ],
      'start_date': '2027-08-23T00:00:00',
      'end_date': '2027-08-26T23:59:59',
      'is_active': true,
    },
    // 16. Dussehra (Vijayadashami)
    {
      'id': FestivalThemeIds.dussehra,
      'chip_label': 'Dussehra',
      'greeting_prefix': 'Happy',
      'festival_title': 'Dussehra',
      'tagline': 'Victory Over Mess & Dust!',
      'artwork_type': 'dussehra',
      'effect_type': 'fireworksAndEmbers',
      'motif_family': 'toran',
      'gradient_colors': ['#3B0764', '#9A3412', '#D97706'],
      'accent_hex': '#C2410C',
      'glow_hex': '#FDE047',
      'featured_card_title': 'Dust-Free\nHome',
      'featured_card_subtitle': 'Deep Clean',
      'featured_badge': 'FESTIVE',
      'search_hints': [
        'Search deep dust & sofa cleaning...',
        'Search pest control & painting...',
        'Search doorstep car wash...',
      ],
      'start_date': '2027-10-13T00:00:00',
      'end_date': '2027-10-16T23:59:59',
      'is_active': true,
    },
    // 17. Republic Day (26 Jan)
    {
      'id': FestivalThemeIds.republicDay,
      'chip_label': 'Republic Day',
      'greeting_prefix': 'Happy',
      'festival_title': 'Republic Day',
      'tagline': 'Proudly Serving Homes Across India',
      'hero_artwork_asset': 'assets/festivals/republic_day.jpg',
      'artwork_type': 'republic',
      'effect_type': 'tricolourRibbons',
      'motif_family': 'tricolour',
      'gradient_colors': ['#0F172A', '#1E3A8A', '#065F46'],
      'accent_hex': '#1D4ED8',
      'glow_hex': '#FDE68A',
      'featured_card_title': 'Republic\nOffers',
      'featured_card_subtitle': 'Flat 26% Off',
      'featured_badge': '26 JAN',
      'search_hints': [
        'Search home cleaning offers...',
        'Search AC service & repairs...',
        'Search doorstep car wash...',
      ],
      'start_date': '2027-01-24T00:00:00',
      'end_date': '2027-01-27T23:59:59',
      'is_active': true,
    },
    // 18. Independence Day (15 Aug)
    {
      'id': FestivalThemeIds.independenceDay,
      'chip_label': 'Independence Day',
      'greeting_prefix': 'Happy',
      'festival_title': 'Independence Day',
      'tagline': 'Freedom from Everyday Chores!',
      'artwork_type': 'independence',
      'effect_type': 'tricolourRibbons',
      'motif_family': 'tricolour',
      'gradient_colors': ['#7C2D12', '#1E3A8A', '#065F46'],
      'accent_hex': '#047857',
      'glow_hex': '#FDE68A',
      'featured_card_title': 'Freedom\nDeals',
      'featured_card_subtitle': 'Flat 15% Off',
      'featured_badge': '15 AUG',
      'search_hints': [
        'Search home cleaning deals...',
        'Search tank & pest control...',
        'Search car wash & AC care...',
      ],
      'start_date': '2027-08-11T00:00:00',
      'end_date': '2027-08-15T23:59:59',
      'is_active': true,
    },
  ];

  static List<FestivalThemeConfig> parseThemes({
    List<Map<String, dynamic>>? remoteJson,
  }) {
    final source = remoteJson ?? presetsJson;
    return source.map(FestivalThemeConfig.fromJson).toList();
  }

  static FestivalThemeConfig resolve({
    String? overrideThemeId,
    DateTime? now,
    List<Map<String, dynamic>>? remoteJson,
  }) {
    final themes = parseThemes(remoteJson: remoteJson);
    final forcedId = overrideThemeId ?? activeThemeId;

    if (forcedId != null && forcedId.isNotEmpty) {
      for (final theme in themes) {
        if (theme.id == forcedId) return theme;
      }
    }

    final targetDate = now ?? DateTime.now();
    for (final theme in themes) {
      if (theme.id != FestivalThemeIds.defaultTheme &&
          theme.isActiveOn(targetDate)) {
        return theme;
      }
    }

    return themes.firstWhere(
      (t) => t.id == FestivalThemeIds.defaultTheme,
      orElse: () => FestivalThemeConfig(
        id: FestivalThemeIds.defaultTheme,
        greetingPrefix: 'Welcome to',
        festivalTitle: 'Oji One',
        tagline: 'Trusted Experts at Your Doorstep',
        artworkType: 'default',
        effectType: FestivalEffectType.ambientShimmer,
        gradientHexColors: const ['#064E3B', '#0F766E', '#0D9488'],
        accentHex: '#0F766E',
        startDate: DateTime(2020, 1, 1),
        endDate: DateTime(2099, 12, 31),
      ),
    );
  }
}

Color _parseHex(String hex, Color fallback) {
  final cleaned = hex.replaceAll('#', '').trim();
  if (cleaned.length == 6) {
    final value = int.tryParse('FF$cleaned', radix: 16);
    if (value != null) return Color(value);
  } else if (cleaned.length == 8) {
    final value = int.tryParse(cleaned, radix: 16);
    if (value != null) return Color(value);
  }
  return fallback;
}
