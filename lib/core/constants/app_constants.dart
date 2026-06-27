/// App-wide constants and configuration values.
///
/// Keeping these centralized makes it trivial to tweak limits, keys, and
/// product identifiers in one place as the app grows.
class AppConstants {
  AppConstants._();

  /// Human readable app name shown in UI.
  static const String appName = 'GhostCam';

  /// Maximum number of projects a non-pro (free) user may create.
  /// Attempting to exceed this triggers the paywall.
  static const int freeProjectLimit = 2;

  /// Default opacity for the ghost overlay in the camera view.
  /// Implemented as an adjustable slider in the camera phase.
  static const double defaultGhostOpacity = 0.4;

  /// Mock price label shown on the paywall (real price comes from
  /// RevenueCat offerings in a later phase).
  static const String proPriceLabel = '\$1.99';

  /// Persisted flag key for the (mock) pro entitlement.
  static const String prefKeyIsPro = 'is_pro';

  // --- Local database ---
  static const String dbFileName = 'ghostcam.db';
  static const int dbVersion = 1;

  static const String tableProjects = 'projects';
  static const String tablePhotos = 'photos';
}
