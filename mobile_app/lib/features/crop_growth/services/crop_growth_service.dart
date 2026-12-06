import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/api_service.dart';
import '../models/crop_growth_model.dart';

class CropGrowthService {
  Future<CropGrowthModel> fetchGrowth(String farmId) async {
    final response = await ApiService.getCropGrowth(farmId);
    if (response.statusCode != 200) {
      throw CropGrowthServiceException(_message(response));
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const CropGrowthServiceException(
        'Unexpected crop growth response.',
      );
    }
    return CropGrowthModel.fromJson(decoded);
  }

  static String _message(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final detail = decoded['detail'];
        if (detail is String && detail.isNotEmpty) return detail;
      }
    } catch (_) {}
    return 'Unable to load crop growth information (${response.statusCode}).';
  }
}

class CropGrowthServiceException implements Exception {
  const CropGrowthServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
