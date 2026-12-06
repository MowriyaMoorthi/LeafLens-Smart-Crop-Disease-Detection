import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../localization/locale_controller.dart';
import '../storage/token_storage.dart';

class ApiService {
  static String _serverUrl = const String.fromEnvironment(
    'API_SERVER_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  static String get serverUrl => _serverUrl;
  static String get baseUrl => '$_serverUrl/api/v1';

  static Map<String, String> get _baseHeaders => {
        'Content-Type': 'application/json',
        'Accept-Language': LocaleController.instance.languageCode,
      };

  static Map<String, String> _authHeaders(String? token) => {
        ..._baseHeaders,
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  static void setServerUrl(String url) {
    String trimmed = url.trim();
    if (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    _serverUrl = trimmed;
  }

  // ---------------------------------------------------------
  // Register
  // ---------------------------------------------------------

  static Future<http.Response> register({
    required String name,
    required String email,
    required String password,
  }) {
    return http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
  }

  // ---------------------------------------------------------
  // Login
  // ---------------------------------------------------------

  static Future<http.Response> login({
    required String email,
    required String password,
  }) {
    return http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
  }
  // ---------------------------------------------------------
  // Phone OTP login (without Firebase)
  // ---------------------------------------------------------

  static Future<http.Response> requestOtp({required String phone}) {
    return http.post(
      Uri.parse('$baseUrl/auth/request-otp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'phone': phone}),
    );
  }

  static Future<http.Response> verifyOtp({
    required String phone,
    required String otp,
  }) {
    return http.post(
      Uri.parse('$baseUrl/auth/verify-otp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'phone': phone, 'otp': otp}),
    );
  }

  // Firebase Phone Login (legacy support)
  static Future<http.Response> phoneLogin({required String idToken}) {
    return http.post(
      Uri.parse('$baseUrl/auth/phone-login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'id_token': idToken}),
    );
  }

  static Future<http.Response> googleLogin({required String idToken}) {
    return http.post(
      Uri.parse('$baseUrl/auth/google-login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'id_token': idToken}),
    );
  }

  static Future<http.Response> supabaseGoogleLogin({
    required String accessToken,
    required String email,
  }) {
    return supabaseLogin(accessToken: accessToken, email: email);
  }

  static Future<http.Response> supabaseLogin({
    required String accessToken,
    required String email,
  }) {
    return http.post(
      Uri.parse('$baseUrl/auth/supabase-login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'access_token': accessToken, 'email': email}),
    );
  }

  // ---------------------------------------------------------
  // Get current user profile
  // ---------------------------------------------------------

  static Future<http.Response> getProfile() async {
    final token = await TokenStorage.getToken();

    return http.get(
      Uri.parse('$baseUrl/auth/me'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
  }

  // ---------------------------------------------------------
  // Upload leaf image
  // ---------------------------------------------------------

  static Future<http.StreamedResponse> uploadLeafImage(File imageFile) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/detection/upload'),
    );

    request.files.add(
      await http.MultipartFile.fromPath('file', imageFile.path),
    );

    return request.send();
  }

  // ---------------------------------------------------------
  // AI disease prediction
  // ---------------------------------------------------------

  static Future<http.StreamedResponse> predictDisease(File imageFile) async {
    final lang = LocaleController.instance.languageCode;
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/detection/predict?lang=$lang'),
    );

    request.headers['Accept-Language'] = lang;
    request.fields['lang'] = lang;

    request.files.add(
      await http.MultipartFile.fromPath('file', imageFile.path),
    );

    return request.send();
  }

  // ---------------------------------------------------------
  // Grad-CAM image URL
  // ---------------------------------------------------------

  static String getGradcamUrl(String filename) {
    return '$serverUrl/uploads/gradcam/$filename';
  }

  // ---------------------------------------------------------
  // Save AI diagnosis to history
  // ---------------------------------------------------------

  static Future<http.Response> saveDiagnosisHistory({
    required String filename,
    required String disease,
    required double confidence,
    required String severity,
    required int healthScore,
  }) async {
    final token = await TokenStorage.getToken();

    return http.post(
      Uri.parse('$baseUrl/history/'),
      headers: _authHeaders(token),
      body: jsonEncode({
        'filename': filename,
        'disease': disease,
        'confidence': confidence,
        'severity': severity,
        'health_score': healthScore,
      }),
    );
  }

  // ---------------------------------------------------------
  // Get diagnosis history
  // ---------------------------------------------------------

  static Future<http.Response> getDiagnosisHistory() async {
    final token = await TokenStorage.getToken();

    return http.get(
      Uri.parse('$baseUrl/history/'),
      headers: _authHeaders(token),
    );
  }

  // ---------------------------------------------------------
  // Weather and disease risk
  // ---------------------------------------------------------

  static Future<http.Response> getWeather({
    required double latitude,
    required double longitude,
  }) {
    final lang = LocaleController.instance.languageCode;
    return http.get(
      Uri.parse(
        '$baseUrl/weather/current'
        '?latitude=$latitude'
        '&longitude=$longitude'
        '&lang=$lang',
      ),
      headers: _baseHeaders,
    );
  }

  static Future<http.Response> getIrrigationRecommendation(
    String farmId,
  ) async {
    final token = await TokenStorage.getToken();
    final lang = LocaleController.instance.languageCode;

    return http.get(
      Uri.parse('$baseUrl/irrigation/recommendation?farm_id=$farmId&lang=$lang'),
      headers: _authHeaders(token),
    );
  }

  static Future<http.Response> getCropGrowth(String farmId) async {
    final token = await TokenStorage.getToken();

    return http.get(
      Uri.parse('$baseUrl/crop-growth/${Uri.encodeComponent(farmId)}'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
  }

  // ---------------------------------------------------------
  // Yield prediction baseline
  // ---------------------------------------------------------

  static Future<http.Response> getYieldPrediction(String farmId) async {
    final token = await TokenStorage.getToken();

    return http.get(
      Uri.parse('$baseUrl/yield-prediction/${Uri.encodeComponent(farmId)}'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
  }

  // ---------------------------------------------------------
  // Location-based crop recommendations
  // ---------------------------------------------------------

  static Future<http.Response> getCropRecommendations(String farmId) async {
    final token = await TokenStorage.getToken();

    return http.get(
      Uri.parse('$baseUrl/crop-recommendations/${Uri.encodeComponent(farmId)}'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
  }

  // ---------------------------------------------------------
  // Treatment cost estimation
  // ---------------------------------------------------------

  static Future<http.Response> getTreatmentCostEstimate(
    String farmId, {
    String? diagnosisId,
  }) async {
    final token = await TokenStorage.getToken();
    final query = diagnosisId == null
        ? ''
        : '?diagnosis_id=${Uri.encodeQueryComponent(diagnosisId)}';
    return http.get(
      Uri.parse('$baseUrl/treatment-cost/${Uri.encodeComponent(farmId)}$query'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
  }

  // ---------------------------------------------------------
  // Nutrient deficiency advisory
  // ---------------------------------------------------------

  static Future<http.Response> analyzeNutrients({
    required List<String> symptoms,
  }) {
    return http.post(
      Uri.parse('$baseUrl/nutrient/analyze'),
      headers: _baseHeaders,
      body: jsonEncode({
        'symptoms': symptoms,
        'lang': LocaleController.instance.languageCode,
      }),
    );
  }

  // ---------------------------------------------------------
  // Chatbot Assistant
  // ---------------------------------------------------------

  static Future<http.Response> sendChatbotMessage({
    required String message,
    List<Map<String, dynamic>> history = const [],
  }) {
    return http.post(
      Uri.parse('$baseUrl/chatbot/message'),
      headers: _baseHeaders,
      body: jsonEncode({
        'message': message,
        'history': history,
        'language': LocaleController.instance.languageCode,
      }),
    );
  }

  // ---------------------------------------------------------
  // Crop health analytics
  // ---------------------------------------------------------

  static Future<http.Response> getCropHealthAnalytics() async {
    final token = await TokenStorage.getToken();

    return http.get(
      Uri.parse('$baseUrl/analytics/summary'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
  }

  // ---------------------------------------------------------
  // Farm Management
  // ---------------------------------------------------------

  static Future<http.Response> getFarms() async {
    final token = await TokenStorage.getToken();

    return http.get(
      Uri.parse('$baseUrl/farms/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
  }

  static Future<http.Response> createFarm(Map<String, dynamic> farm) async {
    final token = await TokenStorage.getToken();

    return http.post(
      Uri.parse('$baseUrl/farms/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(farm),
    );
  }

  static Future<http.Response> updateFarm(
    String farmId,
    Map<String, dynamic> farm,
  ) async {
    final token = await TokenStorage.getToken();

    return http.put(
      Uri.parse('$baseUrl/farms/$farmId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(farm),
    );
  }

  static Future<http.Response> getFarm(String farmId) async {
    final token = await TokenStorage.getToken();

    return http.get(
      Uri.parse('$baseUrl/farms/$farmId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
  }

  static Future<http.Response> deleteFarm(String farmId) async {
    final token = await TokenStorage.getToken();

    return http.delete(
      Uri.parse('$baseUrl/farms/$farmId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
  }

  // ---------------------------------------------------------
  // Notifications & Alerts
  // ---------------------------------------------------------

  static Future<http.Response> getNotifications() async {
    final token = await TokenStorage.getToken();

    return http.get(
      Uri.parse('$baseUrl/notifications/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
  }

  static Future<http.Response> getNotification(String notificationId) async {
    final token = await TokenStorage.getToken();

    return http.get(
      Uri.parse('$baseUrl/notifications/$notificationId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
  }

  static Future<http.Response> markNotificationAsRead(
    String notificationId,
  ) async {
    final token = await TokenStorage.getToken();

    return http.patch(
      Uri.parse('$baseUrl/notifications/$notificationId/read'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
  }

  static Future<http.Response> markAllNotificationsAsRead() async {
    final token = await TokenStorage.getToken();

    return http.patch(
      Uri.parse('$baseUrl/notifications/read-all'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
  }

  static Future<http.Response> deleteNotification(String notificationId) async {
    final token = await TokenStorage.getToken();

    return http.delete(
      Uri.parse('$baseUrl/notifications/$notificationId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
  }

  static Future<http.Response> clearAllNotifications() async {
    final token = await TokenStorage.getToken();

    return http.delete(
      Uri.parse('$baseUrl/notifications/'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
  }

  // ---------------------------------------------------------
  // Community Forum
  // ---------------------------------------------------------

  static Future<http.Response> getForumPosts({
    String? cropCategory,
    String? search,
    bool onlyMine = false,
    int skip = 0,
    int limit = 20,
  }) async {
    final token = await TokenStorage.getToken();
    final queryParams = <String, String>{
      'skip': skip.toString(),
      'limit': limit.toString(),
    };
    if (onlyMine) {
      queryParams['only_mine'] = 'true';
    }
    if (cropCategory != null && cropCategory.isNotEmpty) {
      queryParams['crop_category'] = cropCategory;
    }
    if (search != null && search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }

    final uri = Uri.parse('$baseUrl/forum/posts').replace(queryParameters: queryParams);
    return http.get(uri, headers: _authHeaders(token));
  }

  static Future<http.Response> getForumPost(String postId) async {
    final token = await TokenStorage.getToken();
    return http.get(
      Uri.parse('$baseUrl/forum/posts/$postId'),
      headers: _authHeaders(token),
    );
  }

  static Future<http.Response> createForumPost({
    required String title,
    required String description,
    required String cropCategory,
  }) async {
    final token = await TokenStorage.getToken();
    return http.post(
      Uri.parse('$baseUrl/forum/posts'),
      headers: _authHeaders(token),
      body: jsonEncode({
        'title': title,
        'description': description,
        'crop_category': cropCategory,
      }),
    );
  }

  static Future<http.Response> updateForumPost(
    String postId, {
    String? title,
    String? description,
    String? cropCategory,
  }) async {
    final token = await TokenStorage.getToken();
    final body = <String, dynamic>{};
    if (title != null) body['title'] = title;
    if (description != null) body['description'] = description;
    if (cropCategory != null) body['crop_category'] = cropCategory;

    return http.put(
      Uri.parse('$baseUrl/forum/posts/$postId'),
      headers: _authHeaders(token),
      body: jsonEncode(body),
    );
  }

  static Future<http.Response> deleteForumPost(String postId) async {
    final token = await TokenStorage.getToken();
    return http.delete(
      Uri.parse('$baseUrl/forum/posts/$postId'),
      headers: _authHeaders(token),
    );
  }

  static Future<http.Response> toggleForumPostLike(String postId) async {
    final token = await TokenStorage.getToken();
    return http.post(
      Uri.parse('$baseUrl/forum/posts/$postId/like'),
      headers: _authHeaders(token),
    );
  }

  static Future<http.Response> getForumComments(
    String postId, {
    int skip = 0,
    int limit = 100,
  }) async {
    final token = await TokenStorage.getToken();
    final uri = Uri.parse('$baseUrl/forum/posts/$postId/comments').replace(
      queryParameters: {
        'skip': skip.toString(),
        'limit': limit.toString(),
      },
    );
    return http.get(uri, headers: _authHeaders(token));
  }

  static Future<http.Response> createForumComment(
    String postId, {
    required String content,
  }) async {
    final token = await TokenStorage.getToken();
    return http.post(
      Uri.parse('$baseUrl/forum/posts/$postId/comments'),
      headers: _authHeaders(token),
      body: jsonEncode({'content': content}),
    );
  }

  static Future<http.Response> deleteForumComment(String commentId) async {
    final token = await TokenStorage.getToken();
    return http.delete(
      Uri.parse('$baseUrl/forum/comments/$commentId'),
      headers: _authHeaders(token),
    );
  }

  // ---------------------------------------------------------
  // QR Code Integration
  // ---------------------------------------------------------

  static Future<http.Response> generateQrCode({
    required String type,
    required String targetId,
  }) async {
    final token = await TokenStorage.getToken();
    final uri = Uri.parse('$baseUrl/qr/generate').replace(
      queryParameters: {
        'type': type,
        'target_id': targetId,
      },
    );
    return http.get(uri, headers: _authHeaders(token));
  }

  static Future<http.Response> resolveQrCode(String qrContent) async {
    final token = await TokenStorage.getToken();
    return http.post(
      Uri.parse('$baseUrl/qr/resolve'),
      headers: _authHeaders(token),
      body: jsonEncode({'qr_content': qrContent}),
    );
  }

  // ---------------------------------------------------------
  // Admin Dashboard & Moderation
  // ---------------------------------------------------------

  static Future<http.Response> getAdminStats() async {
    final token = await TokenStorage.getToken();
    return http.get(
      Uri.parse('$baseUrl/admin/stats'),
      headers: _authHeaders(token),
    );
  }

  static Future<http.Response> getAdminUsers({
    int skip = 0,
    int limit = 50,
    String? search,
  }) async {
    final token = await TokenStorage.getToken();
    final query = <String, String>{
      'skip': skip.toString(),
      'limit': limit.toString(),
      if (search != null && search.isNotEmpty) 'search': search,
    };
    final uri = Uri.parse('$baseUrl/admin/users').replace(queryParameters: query);
    return http.get(uri, headers: _authHeaders(token));
  }

  static Future<http.Response> updateUserStatus(String userId, bool isActive) async {
    final token = await TokenStorage.getToken();
    return http.patch(
      Uri.parse('$baseUrl/admin/users/$userId/status'),
      headers: _authHeaders(token),
      body: jsonEncode({'is_active': isActive}),
    );
  }

  static Future<http.Response> getAdminDiagnoses({
    int skip = 0,
    int limit = 50,
    String? disease,
  }) async {
    final token = await TokenStorage.getToken();
    final query = <String, String>{
      'skip': skip.toString(),
      'limit': limit.toString(),
      if (disease != null && disease.isNotEmpty) 'disease': disease,
    };
    final uri = Uri.parse('$baseUrl/admin/diagnoses').replace(queryParameters: query);
    return http.get(uri, headers: _authHeaders(token));
  }

  static Future<http.Response> getAdminModerationPosts({
    int skip = 0,
    int limit = 50,
  }) async {
    final token = await TokenStorage.getToken();
    final uri = Uri.parse('$baseUrl/admin/moderation/posts').replace(
      queryParameters: {
        'skip': skip.toString(),
        'limit': limit.toString(),
      },
    );
    return http.get(uri, headers: _authHeaders(token));
  }

  static Future<http.Response> deleteAdminModerationPost(String postId) async {
    final token = await TokenStorage.getToken();
    return http.delete(
      Uri.parse('$baseUrl/admin/moderation/posts/$postId'),
      headers: _authHeaders(token),
    );
  }
}
