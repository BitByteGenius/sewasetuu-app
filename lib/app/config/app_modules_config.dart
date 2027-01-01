/// Centralized feature flag & module switch configuration for the application.
///
/// Use these compile-time flags to control which marketplace verticals are active
/// and whether the multi-category top switcher (`Stays`, `Services`, `Shop`,
/// `Rental`, `Trips`) is rendered on the Home screen.
///
/// **Current Active State:** Services-only mode.
/// - All existing code, screens, routes, controllers, and models for `Stays`,
///   `Shop`, `Rental`, and `Trips` remain completely intact in the repository.
///
/// **To re-enable multi-category tabs in the future:**
/// 1. Flip [enableMultiCategoryTabs] to `true`.
/// 2. Flip the desired vertical flag(s) (`enableStays`, `enableShop`,
///    `enableRental`, `enableTrips`) to `true`.
/// No code rewrites or deletions are required.
abstract final class AppModulesConfig {
  // ---------------------------------------------------------------------------
  // Master Switch
  // ---------------------------------------------------------------------------

  /// Controls whether the top multi-category switcher tabs
  /// (`Stays`, `Services`, `Shop`, `Rental`, `Trips`) are rendered on Home.
  ///
  /// Flip to `true` to re-enable multi-vertical tabs.
  static const bool enableMultiCategoryTabs = false;

  // ---------------------------------------------------------------------------
  // Individual Vertical Toggles
  // ---------------------------------------------------------------------------

  /// Flip to `true` to re-enable the Stays / Accommodation module.
  static const bool enableStays = false;

  /// Active vertical: Home & Instant Services module.
  static const bool enableServices = true;

  /// Flip to `true` to re-enable the Shop / Marketplace module.
  static const bool enableShop = false;

  /// Flip to `true` to re-enable the Vehicle Rental module.
  static const bool enableRental = false;

  /// Flip to `true` to re-enable the Tours & Trips module.
  static const bool enableTrips = false;

  // ---------------------------------------------------------------------------
  // Derived Helpers
  // ---------------------------------------------------------------------------

  /// Total number of currently enabled vertical modules.
  static int get enabledModuleCount =>
      (enableStays ? 1 : 0) +
      (enableServices ? 1 : 0) +
      (enableShop ? 1 : 0) +
      (enableRental ? 1 : 0) +
      (enableTrips ? 1 : 0);

  /// `true` only when the master switch is enabled AND at least two verticals
  /// are active. When `false`, the top switcher bar occupies zero layout space.
  static bool get shouldShowMultiCategoryTabs =>
      enableMultiCategoryTabs && enabledModuleCount > 1;

  /// `true` when Services is the sole active vertical and the app should launch
  /// directly into the dedicated Services Home UI.
  static bool get isServicesOnlyMode =>
      !shouldShowMultiCategoryTabs && enableServices;
}

/// Alias matching common naming conventions (`FeatureFlags.enableServices`, etc.).
typedef FeatureFlags = AppModulesConfig;
