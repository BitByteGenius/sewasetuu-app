import 'package:flutter/material.dart';

/// Preset identifiers for the dynamic custom festival theme engine.
///
/// Can be set directly via `activeThemeId` (API / Firebase Remote Config / CMS)
/// or resolved automatically from the current date window.
abstract final class FestivalThemeIds {
  static const String makarSankranti = 'makar_sankranti';
  static const String newYear = 'new_year';
  static const String christmas = 'christmas';
  static const String holi = 'holi';
  static const String diwali = 'diwali';
  static const String defaultTheme = 'default';
}

/// Data-driven configuration for a dynamic seasonal / festival theme.
///
/// Switching the active theme automatically updates:
/// - Hero background gradient
/// - Greeting prefix (`"Happy"` / `"Merry"`), festival title, and tagline
/// - Right-side festive illustration (remote artwork URL or built-in vector art)
/// - Section header vertical accent bars across the Services Home screen
@immutable
class FestivalThemeConfig {
  final String id;
  final String greetingPrefix;
  final String festivalTitle;
  final String tagline;
  final String? heroArtworkAsset;
  final String? artworkUrl;
  final String artworkType;
  final List<String> gradientHexColors;
  final String accentHex;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final String? deepLinkRoute;

  const FestivalThemeConfig({
    required this.id,
    required this.greetingPrefix,
    required this.festivalTitle,
    required this.tagline,
    this.heroArtworkAsset,
    this.artworkUrl,
    required this.artworkType,
    required this.gradientHexColors,
    required this.accentHex,
    required this.startDate,
    required this.endDate,
    this.isActive = true,
    this.deepLinkRoute,
  });

  factory FestivalThemeConfig.fromJson(Map<String, dynamic> json) {
    final rawColors = json['gradient_colors'] as List<dynamic>?;
    return FestivalThemeConfig(
      id: json['id'] as String? ?? FestivalThemeIds.defaultTheme,
      greetingPrefix: json['greeting_prefix'] as String? ?? 'Welcome to',
      festivalTitle: json['festival_title'] as String? ?? 'Oji One',
      tagline:
          json['tagline'] as String? ?? 'Fresh Home, Trusted Experts!',
      heroArtworkAsset: json['hero_artwork_asset'] as String?,
      artworkUrl: json['artwork_url'] as String?,
      artworkType: json['artwork_type'] as String? ?? 'default',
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
        'greeting_prefix': greetingPrefix,
        'festival_title': festivalTitle,
        'tagline': tagline,
        'hero_artwork_asset': heroArtworkAsset,
        'artwork_url': artworkUrl,
        'artwork_type': artworkType,
        'gradient_colors': gradientHexColors,
        'accent_hex': accentHex,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'is_active': isActive,
        'deep_link_route': deepLinkRoute,
      };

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
      Color.lerp(const Color(0xFF0B1418), primaryGradientColor, 0.48)!,
      Color.lerp(const Color(0xFF0F172A), secondaryGradientColor, 0.44)!,
    ];
  }

  /// Light mode uses crisp white text over rich/deep festival gradients;
  /// very bright sky gradients use deep slate for strong WCAG contrast.
  bool get usesDarkTextOnLight {
    final luminance = primaryGradientColor.computeLuminance();
    return luminance > 0.52;
  }
}

/// Centralized provider & preset catalog for [FestivalThemeConfig].
///
/// **Single-Key Override:**
/// Set [activeThemeId] (e.g., `'makar_sankranti'`, `'christmas'`, `'new_year'`,
/// `'holi'`, `'diwali'`, `'default'`) from Firebase Remote Config or API to
/// switch the entire Home theme instantly without editing UI code.
/// Leave `null` to auto-resolve based on the current date window.
abstract final class SeasonalThemeProvider {
  /// Flip/set this single key to force a festival theme immediately
  /// (e.g., `FestivalThemeIds.makarSankranti`), or keep `null` for date-auto mode.
  static const String? activeThemeId = null;

  /// Preset JSON-compatible themes ready for Remote Config / CMS sync.
  static const List<Map<String, dynamic>> presetsJson = [
    {
      'id': FestivalThemeIds.makarSankranti,
      'greeting_prefix': 'Happy',
      'festival_title': 'Makar Sankranti',
      'tagline': 'Fresh Home, Festive Vibes!',
      'artwork_type': 'kite',
      'gradient_colors': ['#0284C7', '#38BDF8'],
      'accent_hex': '#0284C7',
      'start_date': '2027-01-12T00:00:00',
      'end_date': '2027-01-17T23:59:59',
      'is_active': true,
    },
    {
      'id': FestivalThemeIds.newYear,
      'greeting_prefix': 'Happy',
      'festival_title': 'New Year',
      'tagline': 'Fresh Home, Fresh Start!',
      'artwork_type': 'sparkles',
      'gradient_colors': ['#0F172A', '#1E3A5F', '#B45309'],
      'accent_hex': '#B45309',
      'start_date': '2026-12-26T00:00:00',
      'end_date': '2027-01-11T23:59:59',
      'is_active': true,
    },
    {
      'id': FestivalThemeIds.christmas,
      'greeting_prefix': 'Merry',
      'festival_title': 'Christmas',
      'tagline': 'Warm Wishes, Spotless Home!',
      'artwork_type': 'tree',
      'gradient_colors': ['#0F172A', '#065F46', '#991B1B'],
      'accent_hex': '#B91C1C',
      'start_date': '2027-12-18T00:00:00',
      'end_date': '2027-12-25T23:59:59',
      'is_active': true,
    },
    {
      'id': FestivalThemeIds.holi,
      'greeting_prefix': 'Happy',
      'festival_title': 'Holi',
      'tagline': 'Bright Colors, Zero Stress!',
      'artwork_type': 'holi',
      'gradient_colors': ['#BE185D', '#7C3AED', '#0D9488'],
      'accent_hex': '#BE185D',
      'start_date': '2027-03-10T00:00:00',
      'end_date': '2027-03-28T23:59:59',
      'is_active': true,
    },
    {
      'id': FestivalThemeIds.diwali,
      'greeting_prefix': 'Happy',
      'festival_title': 'Diwali',
      'tagline': 'Light Up a Spotless Home!',
      'artwork_type': 'diya',
      'gradient_colors': ['#1E1B4B', '#92400E', '#D97706'],
      'accent_hex': '#D97706',
      'start_date': '2027-10-15T00:00:00',
      'end_date': '2027-11-10T23:59:59',
      'is_active': true,
    },
    {
      'id': FestivalThemeIds.defaultTheme,
      'greeting_prefix': 'Welcome to',
      'festival_title': 'Oji One',
      'tagline': 'Trusted Experts at Your Doorstep',
      'artwork_type': 'default',
      'gradient_colors': ['#0B4F4A', '#0F766E'],
      'accent_hex': '#0F766E',
      'start_date': '2020-01-01T00:00:00',
      'end_date': '2099-12-31T23:59:59',
      'is_active': true,
    },
  ];

  static List<FestivalThemeConfig> parseThemes({
    List<Map<String, dynamic>>? remoteJson,
  }) {
    final source = remoteJson ?? presetsJson;
    return source.map(FestivalThemeConfig.fromJson).toList();
  }

  /// Resolves the active [FestivalThemeConfig]:
  /// 1. Explicit [overrideThemeId] or [activeThemeId] if provided.
  /// 2. Matching date window for [now] (excluding `default`).
  /// 3. Falls back cleanly to the `default` theme.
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
        gradientHexColors: const ['#0F766E', '#0284C7'],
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
