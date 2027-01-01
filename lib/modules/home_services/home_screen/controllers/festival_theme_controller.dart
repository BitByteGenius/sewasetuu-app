import 'package:get/get.dart';
import '../models/festival_theme_config.dart';

/// Single API integration hook for fetching the live active festival theme.
///
/// To connect a REST API, CMS JSON, or Firebase Remote Config later, replace
/// the body of [fetchActiveTheme] with a single network call.
abstract final class FestivalThemeService {
  static Future<FestivalThemeConfig> fetchActiveTheme({
    String? overrideThemeId,
    List<Map<String, dynamic>>? remoteThemesJson,
  }) async {
    // TODO: Replace local preset fetch with live API/Remote Config response
    return SeasonalThemeProvider.resolve(
      overrideThemeId: overrideThemeId,
      remoteJson: remoteThemesJson,
    );
  }
}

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

  /// All 18 available festival & brand themes loaded from the JSON schema.
  final RxList<FestivalThemeConfig> allThemes = <FestivalThemeConfig>[].obs;

  /// Currently active theme powering hero gradient, greeting, ambient effect,
  /// artwork, and accent bars.
  final Rx<FestivalThemeConfig> activeTheme =
      SeasonalThemeProvider.resolve().obs;

  @override
  void onInit() {
    super.onInit();
    loadThemes();
  }

  /// Loads festival theme presets and resolves the active theme for today.
  Future<void> loadThemes({
    String? overrideThemeId,
    List<Map<String, dynamic>>? remoteThemesJson,
  }) async {
    final sourceJson = remoteThemesJson ?? SeasonalThemeProvider.presetsJson;
    final parsed = SeasonalThemeProvider.parseThemes(remoteJson: sourceJson);
    allThemes.assignAll(parsed);
    activeTheme.value = await FestivalThemeService.fetchActiveTheme(
      overrideThemeId: overrideThemeId,
      remoteThemesJson: sourceJson,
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

    final updated = base.copyWith(
      festivalTitle: (title != null && title.trim().isNotEmpty)
          ? title.trim()
          : base.festivalTitle,
      tagline: (tagline != null && tagline.trim().isNotEmpty)
          ? tagline.trim()
          : base.tagline,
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
