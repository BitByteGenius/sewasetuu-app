import '../models/seasonal_campaign_model.dart';

/// Local JSON-compatible seasonal campaign catalog and date resolver.
///
/// To power the hero dynamically from a backend API, CMS, or Firebase Remote
/// Config, simply fetch the JSON list and pass it to
/// [SeasonalCampaignsConfig.resolveActiveCampaign] (`remoteJson: payload`).
/// No app update is required to swap New Year, Holi, Diwali, or custom deals.
abstract final class SeasonalCampaignsConfig {
  /// Sample CMS / Remote Config JSON payload covering major seasonal windows.
  static const List<Map<String, dynamic>> localCampaignsJson = [
    {
      'id': 'camp_new_year_2027',
      'occasion_tag': 'New Year 2027',
      'title': 'Fresh home,\nfresh start.',
      'subtitle': 'Flat ₹200 off deep cleaning & tank care',
      'badge_text': 'NEW YEAR SPECIAL',
      'cta_label': 'Book',
      'hero_background_image_url':
          'https://images.unsplash.com/photo-1581578731548-c64695cc6952?auto=format&fit=crop&w=900&q=80',
      'lottie_url': null,
      'gradient_colors': ['#0B3B3A', '#0F766E'],
      'deep_link_route': '/services/home-cleaning',
      'start_date': '2026-12-26T00:00:00',
      'end_date': '2027-01-15T23:59:59',
      'is_active': true,
      'featured_services': [
        {
          'id': 'ny_cleaning',
          'title': 'Deep Cleaning',
          'subtitle': 'From ₹499 • Flat ₹200 off',
          'badge_text': 'POPULAR',
          'icon_key': 'cleaning',
          'accent_hex': '#0F766E',
          'category_key': 'Home Cleaning',
        },
        {
          'id': 'ny_instant',
          'title': 'Instant Help',
          'subtitle': 'Pro arrives in 15 mins',
          'badge_text': 'EXPRESS',
          'icon_key': 'bolt',
          'accent_hex': '#6D28D9',
          'category_key': 'Instant Services',
        },
        {
          'id': 'ny_tank',
          'title': 'Water Tank Care',
          'subtitle': 'Sanitized & spotless',
          'badge_text': 'NEW YEAR',
          'icon_key': 'tank',
          'accent_hex': '#0284C7',
          'category_key': 'Home Cleaning',
        },
        {
          'id': 'ny_repairs',
          'title': 'Home Repairs',
          'subtitle': '30-day service warranty',
          'badge_text': 'TRUSTED',
          'icon_key': 'repair',
          'accent_hex': '#D97706',
          'category_key': 'Home Repair',
        },
      ],
    },
    {
      'id': 'camp_holi_2027',
      'occasion_tag': 'Holi Care',
      'title': 'Post-Holi shine,\nzero stress.',
      'subtitle': 'Stain removal, sofa & bathroom deep clean',
      'badge_text': 'FESTIVE OFFER',
      'cta_label': 'Book',
      'hero_background_image_url':
          'https://images.unsplash.com/photo-1527515637462-cff94eecc1ac?auto=format&fit=crop&w=900&q=80',
      'lottie_url': null,
      'gradient_colors': ['#5B21B6', '#BE185D'],
      'deep_link_route': '/services/home-cleaning',
      'start_date': '2027-03-10T00:00:00',
      'end_date': '2027-03-28T23:59:59',
      'is_active': true,
      'featured_services': [
        {
          'id': 'holi_clean',
          'title': 'Stain Deep Clean',
          'subtitle': 'Safe eco solutions',
          'badge_text': 'UPTO 25% OFF',
          'icon_key': 'cleaning',
          'accent_hex': '#BE185D',
          'category_key': 'Home Cleaning',
        },
        {
          'id': 'holi_paint',
          'title': 'Wall Touch-Up',
          'subtitle': 'Quick festive refresh',
          'badge_text': 'HOLI DEAL',
          'icon_key': 'painting',
          'accent_hex': '#7C3AED',
          'category_key': 'Home Painting',
        },
        {
          'id': 'holi_instant',
          'title': 'Instant Help',
          'subtitle': 'Pro arrives in 15 mins',
          'badge_text': 'EXPRESS',
          'icon_key': 'bolt',
          'accent_hex': '#0F766E',
          'category_key': 'Instant Services',
        },
      ],
    },
    {
      'id': 'camp_summer_2027',
      'occasion_tag': 'Summer Care',
      'title': 'Stay cool\nall season.',
      'subtitle': 'AC servicing, foam jet clean & gas refill',
      'badge_text': 'SUMMER SALE',
      'cta_label': 'Book',
      'hero_background_image_url':
          'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?auto=format&fit=crop&w=900&q=80',
      'lottie_url': null,
      'gradient_colors': ['#0C4A6E', '#0284C7'],
      'deep_link_route': '/services',
      'start_date': '2027-04-01T00:00:00',
      'end_date': '2027-06-15T23:59:59',
      'is_active': true,
      'featured_services': [
        {
          'id': 'sum_ac',
          'title': 'AC Foam Jet',
          'subtitle': 'Starts at ₹499',
          'badge_text': 'BESTSELLER',
          'icon_key': 'ac',
          'accent_hex': '#0284C7',
          'category_key': 'AC Service & Appliances',
        },
        {
          'id': 'sum_tank',
          'title': 'Tank Cleaning',
          'subtitle': 'Hygienic water supply',
          'badge_text': 'POPULAR',
          'icon_key': 'tank',
          'accent_hex': '#0F766E',
          'category_key': 'Home Cleaning',
        },
        {
          'id': 'sum_repair',
          'title': 'Fan & Cooling',
          'subtitle': 'Verified electricians',
          'badge_text': 'EXPRESS',
          'icon_key': 'repair',
          'accent_hex': '#D97706',
          'category_key': 'Home Repair',
        },
      ],
    },
    {
      'id': 'camp_diwali_2027',
      'occasion_tag': 'Diwali Ready',
      'title': 'Light up a\nspotless home.',
      'subtitle': 'Painting, deep cleaning & electrical checks',
      'badge_text': 'DIWALI SPECIAL',
      'cta_label': 'Book',
      'hero_background_image_url':
          'https://images.unsplash.com/photo-1618221195710-dd6b41faaea6?auto=format&fit=crop&w=900&q=80',
      'lottie_url': null,
      'gradient_colors': ['#78350F', '#B45309'],
      'deep_link_route': '/services/home-cleaning',
      'start_date': '2027-10-15T00:00:00',
      'end_date': '2027-11-10T23:59:59',
      'is_active': true,
      'featured_services': [
        {
          'id': 'diwali_clean',
          'title': 'Full Home Clean',
          'subtitle': 'Sparkling festive finish',
          'badge_text': 'FLAT ₹300 OFF',
          'icon_key': 'festive',
          'accent_hex': '#B45309',
          'category_key': 'Home Cleaning',
        },
        {
          'id': 'diwali_paint',
          'title': 'Home Painting',
          'subtitle': 'Free color consultation',
          'badge_text': '25% OFF',
          'icon_key': 'painting',
          'accent_hex': '#BE185D',
          'category_key': 'Home Painting',
        },
        {
          'id': 'diwali_electric',
          'title': 'Lighting Setup',
          'subtitle': 'Safe wiring & fixtures',
          'badge_text': 'EXPRESS',
          'icon_key': 'bolt',
          'accent_hex': '#0F766E',
          'category_key': 'Home Repair',
        },
      ],
    },
  ];

  /// Evergreen local fallback campaign used when no seasonal window matches.
  static final SeasonalCampaignModel fallbackCampaign = SeasonalCampaignModel(
    id: 'camp_evergreen',
    occasionTag: 'Verified Pros',
    title: 'Trusted home experts,\nat your doorstep',
    subtitle: 'Transparent pricing with 30-day warranty',
    badgeText: 'ALWAYS ON',
    ctaLabel: 'Book',
    gradientColors: const ['#0B4F4A', '#0F766E'],
    startDate: DateTime(2020, 1, 1),
    endDate: DateTime(2099, 12, 31),
    isActive: true,
    featuredServices: const [
      CampaignQuickService(
        id: 'fb_instant',
        title: 'Instant Help',
        subtitle: 'Pro arrives in 15 mins',
        badgeText: 'EXPRESS',
        iconKey: 'bolt',
        accentHex: '#0F766E',
        categoryKey: 'Instant Services',
      ),
      CampaignQuickService(
        id: 'fb_cleaning',
        title: 'Home Cleaning',
        subtitle: 'Deep clean from ₹499',
        badgeText: 'POPULAR',
        iconKey: 'cleaning',
        accentHex: '#0284C7',
        categoryKey: 'Home Cleaning',
      ),
      CampaignQuickService(
        id: 'fb_repairs',
        title: 'Home Repairs',
        subtitle: 'Plumbing & electrical',
        badgeText: 'WARRANTY',
        iconKey: 'repair',
        accentHex: '#D97706',
        categoryKey: 'Home Repair',
      ),
      CampaignQuickService(
        id: 'fb_appliances',
        title: 'Appliance Care',
        subtitle: 'Service & diagnostics',
        badgeText: 'TOP RATED',
        iconKey: 'ac',
        accentHex: '#4F46E5',
        categoryKey: 'AC Service & Appliances',
      ),
    ],
  );

  /// Parses [remoteJson] (or [localCampaignsJson] when omitted) into models.
  static List<SeasonalCampaignModel> parseCampaigns({
    List<Map<String, dynamic>>? remoteJson,
  }) {
    final source = remoteJson ?? localCampaignsJson;
    return source.map(SeasonalCampaignModel.fromJson).toList();
  }

  /// Resolves the active seasonal campaign for [now] (defaults to device clock).
  /// Returns [fallbackCampaign] when no active date window matches.
  static SeasonalCampaignModel resolveActiveCampaign({
    DateTime? now,
    List<Map<String, dynamic>>? remoteJson,
  }) {
    final targetDate = now ?? DateTime.now();
    final campaigns = parseCampaigns(remoteJson: remoteJson);

    for (final campaign in campaigns) {
      if (campaign.isActiveOn(targetDate)) {
        return campaign;
      }
    }
    return fallbackCampaign;
  }
}
