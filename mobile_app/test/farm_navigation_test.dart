import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/app/routes/app_router.dart';
import 'package:mobile_app/app/routes/app_routes.dart';
import 'package:mobile_app/features/crop_growth/screens/crop_growth_screen.dart';
import 'package:mobile_app/features/farms/models/farm_model.dart';
import 'package:mobile_app/features/farms/screens/farm_detail_screen.dart';
import 'package:mobile_app/features/history/screens/history_screen.dart';
import 'package:mobile_app/features/irrigation/screens/irrigation_screen.dart';
import 'package:mobile_app/features/yield_prediction/screens/yield_prediction_screen.dart';
import 'package:mobile_app/l10n/generated/app_localizations.dart';

void main() {
  group('Multiple Farms Navigation Integration', () {
    final sampleFarm = FarmModel(
      id: 'farm-test-123',
      name: 'Sunset Orchards',
      location: 'Nashik, Maharashtra',
      cropName: 'Grapes',
      cropVariety: 'Thomson Seedless',
      area: 5.0,
      plantingDate: DateTime.utc(2025, 6, 1),
      expectedHarvestDate: DateTime.utc(2026, 3, 1),
      notes: 'Drip irrigated grape vineyard',
      createdAt: DateTime.utc(2025, 6, 1),
      updatedAt: DateTime.utc(2025, 6, 1),
    );

    test('AppRouter passes initialFarmId when passed as String argument', () {
      final irrigationRoute = AppRouter.onGenerateRoute(
        const RouteSettings(
          name: AppRoutes.irrigation,
          arguments: 'farm-test-123',
        ),
      ) as PageRouteBuilder;

      final irrigationWidget = irrigationRoute.pageBuilder(
        MockBuildContext(),
        const AlwaysStoppedAnimation(1.0),
        const AlwaysStoppedAnimation(1.0),
      ) as IrrigationScreen;
      expect(irrigationWidget.initialFarmId, 'farm-test-123');

      final cropGrowthRoute = AppRouter.onGenerateRoute(
        const RouteSettings(
          name: AppRoutes.cropGrowth,
          arguments: 'farm-test-123',
        ),
      ) as PageRouteBuilder;

      final cropGrowthWidget = cropGrowthRoute.pageBuilder(
        MockBuildContext(),
        const AlwaysStoppedAnimation(1.0),
        const AlwaysStoppedAnimation(1.0),
      ) as CropGrowthScreen;
      expect(cropGrowthWidget.initialFarmId, 'farm-test-123');

      final yieldRoute = AppRouter.onGenerateRoute(
        const RouteSettings(
          name: AppRoutes.yieldPrediction,
          arguments: 'farm-test-123',
        ),
      ) as PageRouteBuilder;

      final yieldWidget = yieldRoute.pageBuilder(
        MockBuildContext(),
        const AlwaysStoppedAnimation(1.0),
        const AlwaysStoppedAnimation(1.0),
      ) as YieldPredictionScreen;
      expect(yieldWidget.initialFarmId, 'farm-test-123');

      final historyRoute = AppRouter.onGenerateRoute(
        const RouteSettings(
          name: AppRoutes.history,
          arguments: 'farm-test-123',
        ),
      ) as PageRouteBuilder;

      final historyWidget = historyRoute.pageBuilder(
        MockBuildContext(),
        const AlwaysStoppedAnimation(1.0),
        const AlwaysStoppedAnimation(1.0),
      ) as HistoryScreen;
      expect(historyWidget.initialFarmId, 'farm-test-123');
    });

    test('AppRouter passes initialFarmId when passed as Map argument', () {
      final mapArgs = {'farmId': 'farm-test-123'};

      final irrigationRoute = AppRouter.onGenerateRoute(
        RouteSettings(name: AppRoutes.irrigation, arguments: mapArgs),
      ) as PageRouteBuilder;

      final irrigationWidget = irrigationRoute.pageBuilder(
        MockBuildContext(),
        const AlwaysStoppedAnimation(1.0),
        const AlwaysStoppedAnimation(1.0),
      ) as IrrigationScreen;
      expect(irrigationWidget.initialFarmId, 'farm-test-123');

      final cropGrowthRoute = AppRouter.onGenerateRoute(
        RouteSettings(name: AppRoutes.cropGrowth, arguments: mapArgs),
      ) as PageRouteBuilder;

      final cropGrowthWidget = cropGrowthRoute.pageBuilder(
        MockBuildContext(),
        const AlwaysStoppedAnimation(1.0),
        const AlwaysStoppedAnimation(1.0),
      ) as CropGrowthScreen;
      expect(cropGrowthWidget.initialFarmId, 'farm-test-123');

      final yieldRoute = AppRouter.onGenerateRoute(
        RouteSettings(name: AppRoutes.yieldPrediction, arguments: mapArgs),
      ) as PageRouteBuilder;

      final yieldWidget = yieldRoute.pageBuilder(
        MockBuildContext(),
        const AlwaysStoppedAnimation(1.0),
        const AlwaysStoppedAnimation(1.0),
      ) as YieldPredictionScreen;
      expect(yieldWidget.initialFarmId, 'farm-test-123');
    });

    testWidgets('FarmDetailScreen renders actions for the 4 features', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: FarmDetailScreen(farm: sampleFarm),
        ),
      );

      await tester.pump();

      // Find quick actions section and 4 destination items
      expect(find.text('Quick Actions'), findsOneWidget);
      expect(find.text('Disease History'), findsOneWidget);
      expect(find.text('Smart Irrigation'), findsOneWidget);
      expect(find.text('Crop Growth Monitoring'), findsOneWidget);
      expect(find.text('AI Yield Prediction'), findsOneWidget);
    });

    Future<void> testActionTap(
      WidgetTester tester, {
      required String label,
      required String expectedRoute,
    }) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      String? navigatedRoute;
      Object? navigatedArguments;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          onGenerateRoute: (settings) {
            if (settings.name == AppRoutes.farmDetail) {
              return MaterialPageRoute(
                builder: (_) => FarmDetailScreen(farm: sampleFarm),
                settings: settings,
              );
            }
            navigatedRoute = settings.name;
            navigatedArguments = settings.arguments;
            return MaterialPageRoute(
              builder: (_) => const SizedBox.shrink(),
              settings: settings,
            );
          },
          initialRoute: AppRoutes.farmDetail,
        ),
      );

      await tester.pump();

      await tester.tap(find.text(label));
      await tester.pump();

      expect(navigatedRoute, expectedRoute);
      expect(navigatedArguments, sampleFarm.id);
    }

    testWidgets(
      'Tapping Disease History navigates with farmId',
      (tester) => testActionTap(
        tester,
        label: 'Disease History',
        expectedRoute: AppRoutes.history,
      ),
    );

    testWidgets(
      'Tapping Smart Irrigation navigates with farmId',
      (tester) => testActionTap(
        tester,
        label: 'Smart Irrigation',
        expectedRoute: AppRoutes.irrigation,
      ),
    );

    testWidgets(
      'Tapping Crop Growth Monitoring navigates with farmId',
      (tester) => testActionTap(
        tester,
        label: 'Crop Growth Monitoring',
        expectedRoute: AppRoutes.cropGrowth,
      ),
    );

    testWidgets(
      'Tapping AI Yield Prediction navigates with farmId',
      (tester) => testActionTap(
        tester,
        label: 'AI Yield Prediction',
        expectedRoute: AppRoutes.yieldPrediction,
      ),
    );
  });
}

class MockBuildContext extends BuildContext {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
