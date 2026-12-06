// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/app/routes/app_router.dart';
import 'package:mobile_app/app/routes/app_routes.dart';
import 'package:mobile_app/features/qr_code/models/qr_payload_model.dart';
import 'package:mobile_app/features/qr_code/models/qr_resolve_model.dart';
import 'package:mobile_app/features/qr_code/screens/qr_display_screen.dart';

void main() {
  // ---------------------------------------------------------------------------
  // QrPayloadModel — serialisation round-trip
  // ---------------------------------------------------------------------------
  group('QrPayloadModel', () {
    final sampleJson = {
      'qr_data': 'leaflens://qr?type=farm&id=abc123',
      'type': 'farm',
      'target_id': 'abc123',
      'title': 'North Field',
      'subtitle': 'Tomato • 2.5 ha',
      'metadata': {'crop': 'Tomato'},
    };

    test('fromJson parses all fields correctly', () {
      final model = QrPayloadModel.fromJson(sampleJson);

      expect(model.qrData, 'leaflens://qr?type=farm&id=abc123');
      expect(model.type, 'farm');
      expect(model.targetId, 'abc123');
      expect(model.title, 'North Field');
      expect(model.subtitle, 'Tomato • 2.5 ha');
      expect(model.metadata['crop'], 'Tomato');
    });

    test('toJson round-trips back to original map', () {
      final model = QrPayloadModel.fromJson(sampleJson);
      final json = model.toJson();

      expect(json['qr_data'], sampleJson['qr_data']);
      expect(json['type'], sampleJson['type']);
      expect(json['target_id'], sampleJson['target_id']);
      expect(json['title'], sampleJson['title']);
      expect(json['subtitle'], sampleJson['subtitle']);
      expect((json['metadata'] as Map)['crop'], 'Tomato');
    });

    test('fromJson uses safe defaults for missing fields', () {
      final model = QrPayloadModel.fromJson({});

      expect(model.qrData, '');
      expect(model.type, 'farm');
      expect(model.targetId, '');
      expect(model.title, '');
      expect(model.subtitle, '');
      expect(model.metadata, isEmpty);
    });

    test('fromJson accepts a non-map metadata gracefully', () {
      final model = QrPayloadModel.fromJson({
        ...sampleJson,
        'metadata': 'not-a-map',
      });
      expect(model.metadata, isEmpty);
    });
  });

  // ---------------------------------------------------------------------------
  // QrResolveResult — serialisation round-trip
  // ---------------------------------------------------------------------------
  group('QrResolveResult', () {
    final sampleJson = {
      'is_valid': true,
      'type': 'diagnosis',
      'target_id': 'diag999',
      'title': 'Leaf Curl',
      'subtitle': 'Severe • 94.5%',
      'details': {'severity': 'severe', 'confidence': 94.5},
    };

    test('fromJson parses all fields correctly', () {
      final result = QrResolveResult.fromJson(sampleJson);

      expect(result.isValid, isTrue);
      expect(result.type, 'diagnosis');
      expect(result.targetId, 'diag999');
      expect(result.title, 'Leaf Curl');
      expect(result.subtitle, 'Severe • 94.5%');
      expect(result.details['severity'], 'severe');
    });

    test('toJson round-trips back to original map', () {
      final result = QrResolveResult.fromJson(sampleJson);
      final json = result.toJson();

      expect(json['is_valid'], true);
      expect(json['type'], 'diagnosis');
      expect(json['target_id'], 'diag999');
      expect(json['title'], 'Leaf Curl');
      expect(json['subtitle'], 'Severe • 94.5%');
    });

    test('is_valid defaults to false when absent or wrong type', () {
      final missing = QrResolveResult.fromJson({});
      expect(missing.isValid, isFalse);

      final wrongType = QrResolveResult.fromJson({'is_valid': 'yes'});
      expect(wrongType.isValid, isFalse);
    });

    test('details defaults to empty map for non-map value', () {
      final result = QrResolveResult.fromJson({
        ...sampleJson,
        'details': null,
      });
      expect(result.details, isEmpty);
    });
  });

  // ---------------------------------------------------------------------------
  // AppRouter — QR routes are registered
  // ---------------------------------------------------------------------------
  group('AppRouter QR routes', () {
    test('qrDisplay route is registered and requires QrDisplayScreenArguments',
        () {
      final routeWithArgs = AppRouter.onGenerateRoute(
        RouteSettings(
          name: AppRoutes.qrDisplay,
          arguments: const QrDisplayScreenArguments(
            type: 'farm',
            targetId: 'farm-1',
            initialTitle: 'Test Farm',
          ),
        ),
      );
      expect(routeWithArgs, isA<PageRoute<dynamic>>());
    });

    test('qrDisplay route without arguments falls back gracefully', () {
      final routeNoArgs = AppRouter.onGenerateRoute(
        const RouteSettings(name: AppRoutes.qrDisplay),
      );
      // Router should still return a route (error/fallback screen).
      expect(routeNoArgs, isA<PageRoute<dynamic>>());
    });

    test('qrScanner route is registered', () {
      final route = AppRouter.onGenerateRoute(
        const RouteSettings(name: AppRoutes.qrScanner),
      );
      expect(route, isA<PageRoute<dynamic>>());
    });
  });

  // ---------------------------------------------------------------------------
  // AppRoutes — QR route constants exist
  // ---------------------------------------------------------------------------
  group('AppRoutes QR constants', () {
    test('qrDisplay constant is non-empty and unique', () {
      expect(AppRoutes.qrDisplay, isNotEmpty);
      expect(AppRoutes.qrDisplay, isNot(equals(AppRoutes.qrScanner)));
    });

    test('qrScanner constant is non-empty and unique', () {
      expect(AppRoutes.qrScanner, isNotEmpty);
      expect(AppRoutes.qrScanner, isNot(equals(AppRoutes.home)));
    });
  });
}

