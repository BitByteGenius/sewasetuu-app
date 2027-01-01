import 'package:flutter/material.dart';

/// Quick-book service card featured along the lower edge of the seasonal hero.
@immutable
class CampaignQuickService {
  final String id;
  final String title;
  final String subtitle;
  final String badgeText;
  final String iconKey;
  final String accentHex;
  final String categoryKey;
  final String? deepLinkRoute;

  const CampaignQuickService({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.iconKey,
    required this.accentHex,
    required this.categoryKey,
    this.deepLinkRoute,
  });

  factory CampaignQuickService.fromJson(Map<String, dynamic> json) {
    return CampaignQuickService(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      badgeText: json['badge_text'] as String? ?? '',
      iconKey: json['icon_key'] as String? ?? 'service',
      accentHex: json['accent_hex'] as String? ?? '#0F766E',
      categoryKey: json['category_key'] as String? ?? '',
      deepLinkRoute: json['deep_link_route'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'badge_text': badgeText,
        'icon_key': iconKey,
        'accent_hex': accentHex,
        'category_key': categoryKey,
        'deep_link_route': deepLinkRoute,
      };

  Color get accentColor => _parseHexColor(accentHex, const Color(0xFF0F766E));

  IconData get iconData {
    switch (iconKey.toLowerCase()) {
      case 'bolt':
      case 'instant':
        return Icons.bolt_rounded;
      case 'cleaning':
      case 'sparkle':
        return Icons.cleaning_services_rounded;
      case 'ac':
      case 'appliance':
        return Icons.ac_unit_rounded;
      case 'repair':
      case 'handyman':
        return Icons.handyman_rounded;
      case 'painting':
      case 'paint':
        return Icons.format_paint_rounded;
      case 'movers':
      case 'truck':
        return Icons.local_shipping_rounded;
      case 'water':
      case 'tank':
        return Icons.water_drop_rounded;
      case 'festive':
      case 'celebration':
        return Icons.auto_awesome_rounded;
      default:
        return Icons.home_repair_service_rounded;
    }
  }
}

/// Dynamic, backend/config-driven seasonal campaign model powering the
/// Services Home hero banner and promotional campaigns without app releases.
///
/// Ready to be deserialized directly from a REST API, Firebase Remote Config,
/// or CMS JSON payload with safe local fallback defaults.
@immutable
class SeasonalCampaignModel {
  final String id;
  final String occasionTag;
  final String title;
  final String subtitle;
  final String badgeText;
  final String ctaLabel;
  final String? heroBackgroundImageUrl;
  final String? lottieUrl;
  final List<String> gradientColors;
  final String? deepLinkRoute;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final List<CampaignQuickService> featuredServices;

  const SeasonalCampaignModel({
    required this.id,
    required this.occasionTag,
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.ctaLabel,
    this.heroBackgroundImageUrl,
    this.lottieUrl,
    required this.gradientColors,
    this.deepLinkRoute,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    this.featuredServices = const [],
  });

  factory SeasonalCampaignModel.fromJson(Map<String, dynamic> json) {
    final rawColors = json['gradient_colors'] as List<dynamic>?;
    final rawServices = json['featured_services'] as List<dynamic>?;

    return SeasonalCampaignModel(
      id: json['id'] as String? ?? 'default_campaign',
      occasionTag: json['occasion_tag'] as String? ?? 'Home Care',
      title: json['title'] as String? ?? 'Trusted home experts,\nat your doorstep',
      subtitle: json['subtitle'] as String? ??
          'Verified professionals with upfront pricing',
      badgeText: json['badge_text'] as String? ?? 'VERIFIED PROS',
      ctaLabel: json['cta_label'] as String? ?? 'Book',
      heroBackgroundImageUrl: json['hero_background_image_url'] as String?,
      lottieUrl: json['lottie_url'] as String?,
      gradientColors: rawColors != null && rawColors.isNotEmpty
          ? rawColors.map((e) => e.toString()).toList()
          : const ['#0B4F4A', '#0F766E'],
      deepLinkRoute: json['deep_link_route'] as String?,
      startDate: DateTime.tryParse(json['start_date'] as String? ?? '') ??
          DateTime(2020, 1, 1),
      endDate: DateTime.tryParse(json['end_date'] as String? ?? '') ??
          DateTime(2099, 12, 31),
      isActive: json['is_active'] as bool? ?? true,
      featuredServices: rawServices != null
          ? rawServices
              .whereType<Map<String, dynamic>>()
              .map(CampaignQuickService.fromJson)
              .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'occasion_tag': occasionTag,
        'title': title,
        'subtitle': subtitle,
        'badge_text': badgeText,
        'cta_label': ctaLabel,
        'hero_background_image_url': heroBackgroundImageUrl,
        'lottie_url': lottieUrl,
        'gradient_colors': gradientColors,
        'deep_link_route': deepLinkRoute,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'is_active': isActive,
        'featured_services': featuredServices.map((e) => e.toJson()).toList(),
      };

  /// Returns `true` if this campaign is enabled and [date] falls inclusively
  /// within `[startDate, endDate]`.
  bool isActiveOn(DateTime date) {
    if (!isActive) return false;
    final day = DateTime(date.year, date.month, date.day);
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    return !day.isBefore(start) && !day.isAfter(end);
  }

  /// Primary hero gradient start color (safely parsed from hex).
  Color get primaryColor => _parseHexColor(
        gradientColors.isNotEmpty ? gradientColors.first : '#0B4F4A',
        const Color(0xFF0B4F4A),
      );

  /// Secondary hero gradient end color (safely parsed from hex).
  Color get secondaryColor => _parseHexColor(
        gradientColors.length > 1 ? gradientColors[1] : '#0F766E',
        const Color(0xFF0F766E),
      );

  /// Returns a dark-mode-safe pair of gradient colors tinted by the campaign.
  List<Color> resolvedGradient({required bool isDark}) {
    if (!isDark) {
      return [primaryColor, secondaryColor];
    }
    return [
      Color.lerp(const Color(0xFF0B1418), primaryColor, 0.42)!,
      Color.lerp(const Color(0xFF0F172A), secondaryColor, 0.50)!,
    ];
  }
}

/// Alias matching common CMS / banner naming conventions.
typedef HomeBannerConfig = SeasonalCampaignModel;

Color _parseHexColor(String hex, Color fallback) {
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
