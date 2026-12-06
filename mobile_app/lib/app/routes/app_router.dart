import 'package:flutter/material.dart';

import '../../core/localization/l10n_extension.dart';
import 'app_routes.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/email_otp_login_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/phone_login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/chatbot/screens/chatbot_screen.dart';
import '../../features/crop_growth/screens/crop_growth_screen.dart';
import '../../features/crop_recommendation/screens/crop_recommendation_screen.dart';
import '../../features/diagnosis/screens/analytics_screen.dart';
import '../../features/detection/screens/detection_screen.dart';
import '../../features/farms/models/farm_model.dart';
import '../../features/farms/screens/add_edit_farm_screen.dart';
import '../../features/farms/screens/farm_detail_screen.dart';
import '../../features/farms/screens/farm_map_screen.dart';
import '../../features/farms/screens/farms_screen.dart';
import '../../features/history/screens/history_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/irrigation/screens/irrigation_screen.dart';
import '../../features/notifications/models/notification_model.dart';
import '../../features/notifications/screens/notification_detail_screen.dart';
import '../../features/notifications/screens/notifications_screen.dart';
import '../../features/nutrients/screens/nutrient_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/weather/screens/weather_screen.dart';
import '../../features/treatment_cost/screens/treatment_cost_screen.dart';
import '../../features/yield_prediction/screens/yield_prediction_screen.dart';
import '../../features/forum/models/forum_post_model.dart';
import '../../features/forum/screens/create_post_screen.dart';
import '../../features/forum/screens/forum_feed_screen.dart';
import '../../features/forum/screens/post_detail_screen.dart';
import '../../features/qr_code/screens/qr_display_screen.dart';
import '../../features/qr_code/screens/qr_scanner_screen.dart';
import '../../features/admin/screens/admin_dashboard_screen.dart';



class ChatbotRouteArguments {
  const ChatbotRouteArguments({
    required this.disease,
    required this.confidence,
    required this.severity,
  });

  final String disease;
  final double confidence;
  final String severity;
}

/// Central route factory for LeafLens.
class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    if (settings.name?.startsWith('/?code=') ?? false) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const _OAuthCallbackRoutePage(),
      );
    }

    switch (settings.name) {
      case AppRoutes.splash:
        return _fade(const SplashScreen(), settings);
      case AppRoutes.onboarding:
        return _fade(const OnboardingScreen(), settings);
      case AppRoutes.login:
        return _fade(const LoginScreen(), settings);
      case AppRoutes.register:
        return _fade(const RegisterScreen(), settings);
      case AppRoutes.forgotPassword:
        return _fade(const ForgotPasswordScreen(), settings);
      case AppRoutes.phoneLogin:
        return _fade(const PhoneLoginScreen(), settings);
      case AppRoutes.emailOtpLogin:
        return _fade(const EmailOtpLoginScreen(), settings);
      case AppRoutes.home:
        return _fade(const HomeScreen(), settings);
      case AppRoutes.diseaseDetection:
        return _fade(const DetectionScreen(), settings);
      case AppRoutes.diagnosis:
        return _fade(const AnalyticsScreen(), settings);
      case AppRoutes.history:
        return _fade(
          HistoryScreen(initialFarmId: _extractFarmId(settings.arguments)),
          settings,
        );
      case AppRoutes.chatbot:
        if (settings.arguments is! ChatbotRouteArguments) {
          return _errorRoute(settings.name);
        }
        final arguments = settings.arguments as ChatbotRouteArguments;
        return _fade(
          ChatbotScreen(
            disease: arguments.disease,
            confidence: arguments.confidence,
            severity: arguments.severity,
          ),
          settings,
        );
      case AppRoutes.nutrientAdvisory:
        return _fade(const NutrientScreen(), settings);
      case AppRoutes.weather:
        return _fade(const WeatherScreen(), settings);
      case AppRoutes.profile:
        return _fade(const ProfileScreen(), settings);
      case AppRoutes.farms:
        return _slide(const FarmsScreen(), settings);
      case AppRoutes.addFarm:
        return _slide(const AddEditFarmScreen(), settings);
      case AppRoutes.editFarm:
        if (settings.arguments is! FarmModel) {
          return _errorRoute(settings.name);
        }
        final farm = settings.arguments as FarmModel;
        return _slide(AddEditFarmScreen(existingFarm: farm), settings);
      case AppRoutes.farmDetail:
        if (settings.arguments is! FarmModel) {
          return _errorRoute(settings.name);
        }
        final farm = settings.arguments as FarmModel;
        return _slide(FarmDetailScreen(farm: farm), settings);
      case AppRoutes.farmMap:
        return _slide(const FarmMapScreen(), settings);
      case AppRoutes.notifications:
        return _slide(const NotificationsScreen(), settings);
      case AppRoutes.notificationDetail:
        if (settings.arguments is! NotificationModel) {
          return _errorRoute(settings.name);
        }
        final notification = settings.arguments as NotificationModel;
        return _slide(
          NotificationDetailScreen(notification: notification),
          settings,
        );
      case AppRoutes.irrigation:
        return _fade(
          IrrigationScreen(initialFarmId: _extractFarmId(settings.arguments)),
          settings,
        );
      case AppRoutes.cropGrowth:
        return _fade(
          CropGrowthScreen(initialFarmId: _extractFarmId(settings.arguments)),
          settings,
        );
      case AppRoutes.yieldPrediction:
        return _fade(
          YieldPredictionScreen(
            initialFarmId: _extractFarmId(settings.arguments),
          ),
          settings,
        );
      case AppRoutes.cropRecommendation:
        return _fade(const CropRecommendationScreen(), settings);
      case AppRoutes.treatmentCost:
        return _fade(const TreatmentCostScreen(), settings);
      case AppRoutes.forum:
        return _slide(const ForumFeedScreen(), settings);
      case AppRoutes.forumPostDetail:
        if (settings.arguments is! ForumPostModel) {
          return _errorRoute(settings.name);
        }
        final post = settings.arguments as ForumPostModel;
        return _slide(PostDetailScreen(post: post), settings);
      case AppRoutes.forumCreatePost:
        return _slide(const CreatePostScreen(), settings);
      case AppRoutes.forumEditPost:
        if (settings.arguments is! ForumPostModel) {
          return _errorRoute(settings.name);
        }
        final post = settings.arguments as ForumPostModel;
        return _slide(CreatePostScreen(existingPost: post), settings);
      case AppRoutes.qrDisplay:
        if (settings.arguments is! QrDisplayScreenArguments) {
          return _errorRoute(settings.name);
        }
        final args = settings.arguments as QrDisplayScreenArguments;
        return _slide(
          QrDisplayScreen(
            type: args.type,
            targetId: args.targetId,
            initialTitle: args.initialTitle,
            initialSubtitle: args.initialSubtitle,
          ),
          settings,
        );
      case AppRoutes.qrScanner:
        return _slide(const QrScannerScreen(), settings);
      case AppRoutes.adminDashboard:
        return _slide(const AdminDashboardScreen(), settings);


      case AppRoutes.reports:
        return _errorRoute(settings.name);
      default:
        return _errorRoute(settings.name);
    }
  }

  static String? _extractFarmId(Object? arguments) {
    if (arguments is String) return arguments;
    if (arguments is Map) {
      final value = arguments['farmId'] ?? arguments['farm_id'];
      if (value is String) return value;
    }
    return null;
  }

  static PageRoute<T> _fade<T>(Widget page, RouteSettings settings) {
    return PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (_, _, animation) => page,
      transitionsBuilder: (_, animation, _, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 250),
    );
  }

  static PageRoute<T> _slide<T>(Widget page, RouteSettings settings) {
    return PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (_, _, animation) => page,
      transitionsBuilder: (_, animation, _, child) {
        final tween = Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeInOut));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  static Route<dynamic> _errorRoute(String? name) {
    return MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(title: Text(context.l10n.pageNotFound)),
        body: Center(
          child: Text(
            context.l10n.noRouteDefined(name ?? ''),
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }
}

class _OAuthCallbackRoutePage extends StatefulWidget {
  const _OAuthCallbackRoutePage();

  @override
  State<_OAuthCallbackRoutePage> createState() =>
      _OAuthCallbackRoutePageState();
}

class _OAuthCallbackRoutePageState extends State<_OAuthCallbackRoutePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.of(context).maybePop();
      }
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
