import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/api_service.dart';
import '../models/crop_recommendation_model.dart';

class CropRecommendationService {
  Future<CropRecommendationModel> fetchRecommendations(String farmId) async {
    final response = await ApiService.getCropRecommendations(farmId);
    if (response.statusCode != 200) {
      throw CropRecommendationServiceException(_message(response));
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const CropRecommendationServiceException(
        'Unexpected crop recommendation response.',
      );
    }
    return CropRecommendationModel.fromJson(decoded);
  }

  static String _message(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic> && decoded['detail'] is String) {
        return decoded['detail'] as String;
      }
    } catch (_) {}
    return 'Unable to load crop recommendations (${response.statusCode}).';
  }
}

class CropRecommendationServiceException implements Exception {
  const CropRecommendationServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
