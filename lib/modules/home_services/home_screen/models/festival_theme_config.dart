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

/// Data-driven configuration for the Pan-India Festival Theme Engine.
///
/// Designed for zero-code updates via REST API, CMS JSON, or Firebase Remote
/// Config. Switching the active theme updates hero gradient, greeting text,
/// tagline, ambient particle effect, right-side artwork, and section accent
/// bars simultaneously.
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
  final List<String> gradientHexColors;
  final String accentHex;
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
    required this.gradientHexColors,
    required this.accentHex,
    required this.startDate,
    required this.endDate,
    this.isActive = true,
    this.deepLinkRoute,
  }) : chipLabel = chipLabel ?? festivalTitle;

  factory FestivalThemeConfig.fromJson(Map<String, dynamic> json) {
    final rawColors = json['gradient_colors'] as List<dynamic>?;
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
      gradientHexColors: rawColors != null && rawColors.isNotEmpty
          ? rawColors.map((e) => e.toString()).toList()
          : const ['#0B4F4A', '#0F766E'],
      accentHex: json['accent_hex'] as String? ?? '#0F766E',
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
        'gradient_colors': gradientHexColors,
        'accent_hex': accentHex,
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
      gradientHexColors: gradientHexColors ?? this.gradientHexColors,
      accentHex: accentHex ?? this.accentHex,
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

  Color get primaryGradientColor => _parseHex(
        gradientHexColors.isNotEmpty ? gradientHexColors.first : '#0B4F4A',
        const Color(0xFF0B4F4A),
      );

  Color get secondaryGradientColor => _parseHex(
        gradientHexColors.length > 1 ? gradientHexColors[1] : '#0F766E',
        const Color(0xFF0F766E),
      );

  List<Color> resolvedGradient({required bool isDark}) {
    if (!isDark) {
      return gradientHexColors
          .map((hex) => _parseHex(hex, const Color(0xFF0F766E)))
          .toList();
    }
    return [
      Color.lerp(const Color(0xFF0B1418), primaryGradientColor, 0.50)!,
      Color.lerp(const Color(0xFF0F172A), secondaryGradientColor, 0.44)!,
    ];
  }

  /// Ensures crisp white text on deep/rich gradients; only switches to dark
  /// slate text if a remote API ever supplies an unusually bright surface.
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
  /// Force any preset ID for local preview, or leave `null` for date-auto mode.
  static const String? activeThemeId = null;

  /// Complete API-ready JSON payload covering 17 Pan-India/regional festivals
  /// plus the customizable everyday `Default` brand theme.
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
      'gradient_colors': ['#0B4F4A', '#0F766E'],
      'accent_hex': '#0F766E',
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
      'gradient_colors': ['#9A3412', '#EA580C'],
      'accent_hex': '#C2410C',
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
      'gradient_colors': ['#1E1B4B', '#312E81', '#B45309'],
      'accent_hex': '#D97706',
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
      'gradient_colors': ['#7C2D12', '#C2410C'],
      'accent_hex': '#B45309',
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
      'gradient_colors': ['#92400E', '#B45309'],
      'accent_hex': '#B45309',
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
      'gradient_colors': ['#7F1D1D', '#991B1B'],
      'accent_hex': '#B91C1C',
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
      'gradient_colors': ['#881337', '#B91C1C'],
      'accent_hex': '#B91C1C',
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
      'gradient_colors': ['#064E3B', '#047857'],
      'accent_hex': '#047857',
      'start_date': '2027-07-18T00:00:00',
      'end_date': '2027-08-10T23:59:59',
      'is_active': true,
    },
    // 9. Holi (asset pending CDN / quota reset)
    {
      'id': FestivalThemeIds.holi,
      'chip_label': 'Holi',
      'greeting_prefix': 'Happy',
      'festival_title': 'Holi',
      'tagline': 'Pre & Post-Holi Deep Cleaning Ready!',
      'artwork_type': 'holi',
      'effect_type': 'gulalColorPuffs',
      'gradient_colors': ['#9D174D', '#6D28D9', '#0F766E'],
      'accent_hex': '#BE185D',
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
      'gradient_colors': ['#022C22', '#064E3B'],
      'accent_hex': '#0F766E',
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
      'gradient_colors': ['#0F172A', '#065F46'],
      'accent_hex': '#B91C1C',
      'start_date': '2027-12-18T00:00:00',
      'end_date': '2027-12-25T23:59:59',
      'is_active': true,
    },
    // 12. Happy New Year (asset pending CDN / quota reset)
    {
      'id': FestivalThemeIds.newYear,
      'chip_label': 'New Year',
      'greeting_prefix': 'Happy',
      'festival_title': 'New Year',
      'tagline': 'Fresh Home, Fresh Start!',
      'artwork_type': 'sparkles',
      'effect_type': 'fireworksAndEmbers',
      'gradient_colors': ['#0F172A', '#1E3A5F', '#B45309'],
      'accent_hex': '#B45309',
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
      'gradient_colors': ['#0369A1', '#0284C7'],
      'accent_hex': '#0284C7',
      'start_date': '2027-01-12T00:00:00',
      'end_date': '2027-01-17T23:59:59',
      'is_active': true,
    },
    // 14. Raksha Bandhan (asset pending CDN / quota reset)
    {
      'id': FestivalThemeIds.rakshaBandhan,
      'chip_label': 'Raksha Bandhan',
      'greeting_prefix': 'Happy',
      'festival_title': 'Raksha Bandhan',
      'tagline': 'Welcome Family to a Spotless Home',
      'artwork_type': 'rakhi',
      'effect_type': 'floatingPetalsAndSparkles',
      'gradient_colors': ['#9D174D', '#BE185D', '#B45309'],
      'accent_hex': '#BE185D',
      'start_date': '2027-08-16T00:00:00',
      'end_date': '2027-08-19T23:59:59',
      'is_active': true,
    },
    // 15. Janmashtami (asset pending CDN / quota reset)
    {
      'id': FestivalThemeIds.janmashtami,
      'chip_label': 'Janmashtami',
      'greeting_prefix': 'Happy',
      'festival_title': 'Janmashtami',
      'tagline': 'Pure & Joyful Festive Prep',
      'artwork_type': 'janmashtami',
      'effect_type': 'lanternsAndStars',
      'gradient_colors': ['#1E3A8A', '#0369A1', '#B45309'],
      'accent_hex': '#1D4ED8',
      'start_date': '2027-08-23T00:00:00',
      'end_date': '2027-08-26T23:59:59',
      'is_active': true,
    },
    // 16. Dussehra (asset pending CDN / quota reset)
    {
      'id': FestivalThemeIds.dussehra,
      'chip_label': 'Dussehra',
      'greeting_prefix': 'Happy',
      'festival_title': 'Dussehra',
      'tagline': 'Victory Over Mess & Dust!',
      'artwork_type': 'dussehra',
      'effect_type': 'fireworksAndEmbers',
      'gradient_colors': ['#581C87', '#9A3412', '#B45309'],
      'accent_hex': '#C2410C',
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
      'gradient_colors': ['#0F172A', '#1E3A8A'],
      'accent_hex': '#1D4ED8',
      'start_date': '2027-01-24T00:00:00',
      'end_date': '2027-01-27T23:59:59',
      'is_active': true,
    },
    // 18. Independence Day (15 Aug, asset pending CDN / quota reset)
    {
      'id': FestivalThemeIds.independenceDay,
      'chip_label': 'Independence Day',
      'greeting_prefix': 'Happy',
      'festival_title': 'Independence Day',
      'tagline': 'Freedom from Everyday Chores!',
      'artwork_type': 'independence',
      'effect_type': 'tricolourRibbons',
      'gradient_colors': ['#9A3412', '#1E3A8A', '#065F46'],
      'accent_hex': '#047857',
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

  /// Resolves the active [FestivalThemeConfig] from override ID, date window,
  /// or clean fallback to `default`.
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
        gradientHexColors: const ['#0B4F4A', '#0F766E'],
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
