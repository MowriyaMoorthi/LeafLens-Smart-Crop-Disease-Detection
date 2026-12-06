/// Named route string constants for LeafLens.
///
/// Used by [AppRouter.onGenerateRoute] as the single source of truth for
/// all named route paths. Existing screens that navigate via
/// [Navigator.push] + [MaterialPageRoute] are NOT changed — named routes
/// are additive only.
class AppRoutes {
  AppRoutes._();

  // ----------------------------------------------------------
  // Auth / Onboarding
  // ----------------------------------------------------------

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String phoneLogin = '/phone-login';
  static const String emailOtpLogin = '/email-otp-login';

  // ----------------------------------------------------------
  // Main app
  // ----------------------------------------------------------

  static const String home = '/home';
  static const String diseaseDetection = '/disease-detection';
  static const String diagnosis = '/diagnosis';
  static const String history = '/history';
  static const String chatbot = '/chatbot';
  static const String nutrientAdvisory = '/nutrient-advisory';
  static const String weather = '/weather';
  static const String profile = '/profile';

  // ----------------------------------------------------------
  // Farm Management
  // ----------------------------------------------------------

  static const String farms = '/farms';
  static const String farmDetail = '/farms/detail';
  static const String farmMap = '/farms/map';
  static const String addFarm = '/farms/add';
  static const String editFarm = '/farms/edit';

  // ----------------------------------------------------------
  // Notifications & Alerts
  // ----------------------------------------------------------

  static const String notifications = '/notifications';
  static const String notificationDetail = '/notifications/detail';

  // ----------------------------------------------------------
  // Irrigation
  // ----------------------------------------------------------

  static const String irrigation = '/irrigation';
  static const String cropGrowth = '/crop-growth';
  static const String yieldPrediction = '/yield-prediction';
  static const String cropRecommendation = '/crop-recommendation';
  static const String treatmentCost = '/treatment-cost';

  // ----------------------------------------------------------
  // Reports & PDF
  // ----------------------------------------------------------

  static const String reports = '/reports';

  // ----------------------------------------------------------
  // Community Forum
  // ----------------------------------------------------------

  static const String forum = '/forum';
  static const String forumPostDetail = '/forum/post-detail';
  static const String forumCreatePost = '/forum/create-post';
  static const String forumEditPost = '/forum/edit-post';

  // ----------------------------------------------------------
  // QR Code Integration
  // ----------------------------------------------------------

  static const String qrDisplay = '/qr/display';
  static const String qrScanner = '/qr/scanner';

  // ----------------------------------------------------------
  // Admin Dashboard
  // ----------------------------------------------------------

  static const String adminDashboard = '/admin/dashboard';
}
