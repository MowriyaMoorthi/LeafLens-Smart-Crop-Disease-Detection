/// App-wide constants for LeafLens.
///
/// Use these instead of hard-coding values throughout the codebase.
class AppConstants {
  AppConstants._();

  // ----------------------------------------------------------
  // App identity
  // ----------------------------------------------------------

  static const String appName = 'LeafLens';
  static const String appTagline = 'AI-Powered Smart Crop Disease Detection';
  static const String appVersion = '1.0.0';

  // ----------------------------------------------------------
  // API configuration
  // ----------------------------------------------------------

  /// Default backend URL (Android emulator loopback → host machine).
  static const String defaultApiBaseUrl = 'http://10.0.2.2:8000';

  /// API v1 path prefix.
  static const String apiV1Prefix = '/api/v1';

  // ----------------------------------------------------------
  // HTTP timeouts
  // ----------------------------------------------------------

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration uploadTimeout = Duration(seconds: 60);

  // ----------------------------------------------------------
  // Pagination
  // ----------------------------------------------------------

  static const int defaultPageSize = 20;

  // ----------------------------------------------------------
  // Storage keys (SharedPreferences)
  // ----------------------------------------------------------

  static const String tokenKey = 'auth_token';
  static const String userIdKey = 'user_id';
  static const String onboardingKey = 'onboarding_complete';

  // ----------------------------------------------------------
  // Farm limits
  // ----------------------------------------------------------

  static const int maxFarmsPerUser = 50;
  static const int farmNameMaxLength = 100;
  static const int farmDescMaxLength = 500;
  static const double minFarmAreaHectares = 0.01;
  static const double maxFarmAreaHectares = 100000;

  // ----------------------------------------------------------
  // Notification
  // ----------------------------------------------------------

  static const int maxNotificationsDisplayed = 100;
}
