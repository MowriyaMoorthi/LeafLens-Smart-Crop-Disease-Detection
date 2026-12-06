import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mobile_app/features/farms/models/farm_model.dart';
import 'package:mobile_app/features/farms/screens/farm_location_picker_screen.dart';
import 'package:mobile_app/l10n/generated/app_localizations.dart';

void main() {
  Widget createTestWidget(Widget child) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: child,
    );
  }

  testWidgets('FarmModel serialization handles latitude and longitude', (tester) async {
    final now = DateTime.now();
    final farm = FarmModel(
      id: 'f123',
      name: 'Green Field',
      location: 'Punjab, India',
      cropName: 'Wheat',
      cropVariety: 'Sharbati',
      area: 5.5,
      plantingDate: now,
      expectedHarvestDate: now,
      notes: 'Test farm notes',
      createdAt: now,
      updatedAt: now,
      latitude: 30.900965,
      longitude: 75.857276,
    );

    final json = farm.toJson();
    expect(json['latitude'], 30.900965);
    expect(json['longitude'], 75.857276);

    final fromJson = FarmModel.fromJson({
      'id': 'f123',
      'name': 'Green Field',
      'location': 'Punjab, India',
      'crop_name': 'Wheat',
      'crop_variety': 'Sharbati',
      'area': 5.5,
      'planting_date': now.toIso8601String(),
      'expected_harvest_date': now.toIso8601String(),
      'notes': 'Test farm notes',
      'created_at': now.toIso8601String(),
      'updated_at': now.toIso8601String(),
      'latitude': 30.900965,
      'longitude': 75.857276,
    });

    expect(fromJson.latitude, 30.900965);
    expect(fromJson.longitude, 75.857276);
  });

  testWidgets('FarmLocationPickerScreen renders title, GPS button, and confirm button', (tester) async {
    await tester.pumpWidget(
      createTestWidget(
        const FarmLocationPickerScreen(
          farmName: 'Sunrise Field',
          initialLocation: LatLng(13.0827, 80.2707),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Pick Farm Location'), findsOneWidget);
    expect(find.byIcon(Icons.my_location_rounded), findsOneWidget);
    expect(find.text('Confirm Location'), findsOneWidget);
  });
}

