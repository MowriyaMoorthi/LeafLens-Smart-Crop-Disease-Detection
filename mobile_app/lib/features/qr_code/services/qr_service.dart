import 'dart:convert';

import '../../../core/network/api_service.dart';
import '../models/qr_payload_model.dart';
import '../models/qr_resolve_model.dart';

class QrServiceException implements Exception {
  final String message;
  final int statusCode;

  const QrServiceException(this.message, {this.statusCode = 400});

  @override
  String toString() => message;
}

class QrService {
  const QrService();

  Future<QrPayloadModel> generateQr({
    required String type,
    required String targetId,
  }) async {
    final response = await ApiService.generateQrCode(
      type: type,
      targetId: targetId,
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return QrPayloadModel.fromJson(decoded);
      }
    }

    String errorMsg = 'Failed to generate QR code.';
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map && decoded['detail'] != null) {
        errorMsg = decoded['detail'].toString();
      }
    } catch (_) {}

    throw QrServiceException(errorMsg, statusCode: response.statusCode);
  }

  Future<QrResolveResult> resolveQr(String qrContent) async {
    final response = await ApiService.resolveQrCode(qrContent);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return QrResolveResult.fromJson(decoded);
      }
    }

    String errorMsg = 'Unable to resolve QR code.';
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map && decoded['detail'] != null) {
        errorMsg = decoded['detail'].toString();
      }
    } catch (_) {}

    throw QrServiceException(errorMsg, statusCode: response.statusCode);
  }
}

