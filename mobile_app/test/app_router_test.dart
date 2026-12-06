import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/app/routes/app_router.dart';
import 'package:mobile_app/app/routes/app_routes.dart';
import 'package:mobile_app/features/farms/models/farm_model.dart';
import 'package:mobile_app/features/notifications/models/notification_model.dart';

void main() {
  group('AppRouter', () {
    final requiredRoutes = <String>[
      AppRoutes.splash,
      AppRoutes.onboarding,
      AppRoutes.login,
      AppRoutes.register,
      AppRoutes.forgotPassword,
      AppRoutes.phoneLogin,
      AppRoutes.home,
      AppRoutes.diseaseDetection,
      AppRoutes.diagnosis,
      AppRoutes.history,
      AppRoutes.chatbot,
      AppRoutes.nutrientAdvisory,
      AppRoutes.weather,
      AppRoutes.profile,
      AppRoutes.farms,
      AppRoutes.notifications,
      AppRoutes.reports,
    ];

    test('creates a route for every required screen', () {
      for (final routeName in requiredRoutes) {
        final route = AppRouter.onGenerateRoute(RouteSettings(name: routeName));
        expect(route, isNotNull);
        expect(route, isA<PageRoute<dynamic>>());
      }
    });

    test('creates typed routes with required screen arguments', () {
      final farm = FarmModel(
        id: 'farm-1',
        name: 'North Field',
        location: 'Chennai',
        cropName: 'Tomato',
        cropVariety: 'Hybrid',
        area: 2.5,
        plantingDate: DateTime.utc(2026, 1, 1),
        expectedHarvestDate: DateTime.utc(2026, 4, 1),
        notes: '',
        createdAt: DateTime.utc(2026, 1, 1),
        updatedAt: DateTime.utc(2026, 1, 1),
      );
      final notification = NotificationModel(
        id: 'notification-1',
        title: 'Rain risk',
        message: 'Rain expected',
        notificationType: 'weather',
        isRead: false,
        createdAt: DateTime.utc(2026, 1, 1),
        updatedAt: DateTime.utc(2026, 1, 1),
      );

      expect(
        AppRouter.onGenerateRoute(
          RouteSettings(name: AppRoutes.farmDetail, arguments: farm),
        ),
        isA<PageRoute<dynamic>>(),
      );
      expect(
        AppRouter.onGenerateRoute(
          RouteSettings(
            name: AppRoutes.notificationDetail,
            arguments: notification,
          ),
        ),
        isA<PageRoute<dynamic>>(),
      );
      expect(
        AppRouter.onGenerateRoute(
          RouteSettings(
            name: AppRoutes.chatbot,
            arguments: const ChatbotRouteArguments(
              disease: 'Leaf curl',
              confidence: 90,
              severity: 'Moderate',
            ),
          ),
        ),
        isA<PageRoute<dynamic>>(),
      );
    });

    test('returns a safe fallback for an unknown route', () {
      final route = AppRouter.onGenerateRoute(
        const RouteSettings(name: '/unknown'),
      );
      expect(route, isA<MaterialPageRoute<dynamic>>());
    });
  });
}
