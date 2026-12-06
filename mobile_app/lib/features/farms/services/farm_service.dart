import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/network/api_service.dart';
import '../models/farm_model.dart';

class FarmService {
  Future<List<FarmModel>> fetchFarms() async {
    final response = await ApiService.getFarms();
    if (response.statusCode != 200) {
      throw FarmServiceException(_message(response));
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FarmServiceException('Unexpected farm response.');
    }

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(FarmModel.fromJson)
        .toList();
  }

  Future<FarmModel> createFarm(Map<String, dynamic> farm) async {
    final response = await ApiService.createFarm(farm);
    if (response.statusCode != 201) {
      throw FarmServiceException(_message(response));
    }
    return FarmModel.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<FarmModel> updateFarm(String farmId, Map<String, dynamic> farm) async {
    final response = await ApiService.updateFarm(farmId, farm);
    if (response.statusCode != 200) {
      throw FarmServiceException(_message(response));
    }
    return FarmModel.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<FarmModel> fetchFarm(String farmId) async {
    final response = await ApiService.getFarm(farmId);
    if (response.statusCode != 200) {
      throw FarmServiceException(_message(response));
    }
    return FarmModel.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<void> deleteFarm(String farmId) async {
    final response = await ApiService.deleteFarm(farmId);
    if (response.statusCode != 204) {
      throw FarmServiceException(_message(response));
    }
  }

  static String _message(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final detail = decoded['detail'];
        if (detail is String && detail.isNotEmpty) return detail;
      }
    } catch (_) {}
    return 'Unable to complete the farm request (${response.statusCode}).';
  }
}

class FarmServiceException implements Exception {
  const FarmServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
