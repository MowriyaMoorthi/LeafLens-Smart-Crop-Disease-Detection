import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/api_service.dart';
import '../models/treatment_cost_model.dart';

class TreatmentCostService {
  Future<TreatmentCostModel> fetchEstimate(
    String farmId, {
    String? diagnosisId,
  }) async {
    final response = await ApiService.getTreatmentCostEstimate(
      farmId,
      diagnosisId: diagnosisId,
    );
    if (response.statusCode != 200) {
      throw TreatmentCostServiceException(_message(response));
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const TreatmentCostServiceException(
        'Unexpected treatment cost response.',
      );
    }
    return TreatmentCostModel.fromJson(decoded);
  }

  static String _message(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic> && decoded['detail'] is String) {
        return decoded['detail'] as String;
      }
    } catch (_) {}
    return 'Unable to estimate treatment cost (${response.statusCode}).';
  }
}

class TreatmentCostServiceException implements Exception {
  const TreatmentCostServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
