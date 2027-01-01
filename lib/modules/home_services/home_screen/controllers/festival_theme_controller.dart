import 'package:get/get.dart';
import '../models/festival_theme_config.dart';

/// Global reactive controller managing the active [FestivalThemeConfig].
///
/// Single source of truth shared between the `Home` hero banner and the live
/// preview switcher on the `Account` page.
class FestivalThemeController extends GetxController {
  /// Returns the registered singleton, registering it permanently if missing.
  static FestivalThemeController get instance {
    if (Get.isRegistered<FestivalThemeController>()) {
      return Get.find<FestivalThemeController>();
    }
    return Get.put(FestivalThemeController(), permanent: true);
  }

  /// All available festival themes loaded from the JSON schema.
  final RxList<FestivalThemeConfig> allThemes = <FestivalThemeConfig>[].obs;

  /// Currently active theme powering hero gradient, greeting, artwork & accents.
  final Rx<FestivalThemeConfig> activeTheme =
      SeasonalThemeProvider.resolve().obs;

  @override
  void onInit() {
    super.onInit();
    loadThemes();
  }

  /// Loads festival theme presets and resolves the active theme for today.
  void loadThemes({
    String? overrideThemeId,
    List<Map<String, dynamic>>? remoteThemesJson,
  }) {
    // TODO: Replace local preset fetch with live API/Remote Config response
    final sourceJson = remoteThemesJson ?? SeasonalThemeProvider.presetsJson;
    final parsed = SeasonalThemeProvider.parseThemes(remoteJson: sourceJson);
    allThemes.assignAll(parsed);
    activeTheme.value = SeasonalThemeProvider.resolve(
      overrideThemeId: overrideThemeId,
      remoteJson: sourceJson,
    );
  }

  /// Immediately switches the active theme across the entire app using the
  /// exact same [FestivalThemeConfig] pipeline used by remote payloads.
  void selectThemeById(String themeId) {
    final match = allThemes.firstWhereOrNull((theme) => theme.id == themeId);
    if (match != null) {
      activeTheme.value = match;
      return;
    }
    activeTheme.value = SeasonalThemeProvider.resolve(overrideThemeId: themeId);
  }

  /// Updates the custom Default theme's title and tagline live so it can be
  /// previewed end-to-end before connecting a REST API or Remote Config.
  void updateCustomDefaultTheme({
    String? title,
    String? tagline,
  }) {
    final idx = allThemes.indexWhere(
      (theme) => theme.id == FestivalThemeIds.defaultTheme,
    );
    final base = idx >= 0
        ? allThemes[idx]
        : SeasonalThemeProvider.resolve(
            overrideThemeId: FestivalThemeIds.defaultTheme,
          );

    final updated = FestivalThemeConfig(
      id: base.id,
      greetingPrefix: base.greetingPrefix,
      festivalTitle: (title != null && title.trim().isNotEmpty)
          ? title.trim()
          : base.festivalTitle,
      tagline: (tagline != null && tagline.trim().isNotEmpty)
          ? tagline.trim()
          : base.tagline,
      heroArtworkAsset: base.heroArtworkAsset,
      artworkUrl: base.artworkUrl,
      artworkType: base.artworkType,
      gradientHexColors: base.gradientHexColors,
      accentHex: base.accentHex,
      startDate: base.startDate,
      endDate: base.endDate,
      isActive: base.isActive,
      deepLinkRoute: base.deepLinkRoute,
    );

    if (idx >= 0) {
      allThemes[idx] = updated;
    } else {
      allThemes.add(updated);
    }

    if (activeTheme.value.id == FestivalThemeIds.defaultTheme) {
      activeTheme.value = updated;
    }
  }
}

/// Alias matching alternate naming conventions.
typedef ThemeConfigProvider = FestivalThemeController;
