import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/api_service.dart';
import '../models/yield_prediction_model.dart';

class YieldPredictionService {
  Future<YieldPredictionModel> fetchPrediction(String farmId) async {
    final response = await ApiService.getYieldPrediction(farmId);
    if (response.statusCode != 200) {
      throw YieldPredictionServiceException(_message(response));
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const YieldPredictionServiceException(
        'Unexpected yield prediction response.',
      );
    }
    return YieldPredictionModel.fromJson(decoded);
  }

  static String _message(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic> && decoded['detail'] is String) {
        return decoded['detail'] as String;
      }
    } catch (_) {}
    return 'Unable to estimate yield (${response.statusCode}).';
  }
}

class YieldPredictionServiceException implements Exception {
  const YieldPredictionServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
