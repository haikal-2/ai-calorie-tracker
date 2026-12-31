import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:ai_calorie_tracker/core/app_config.dart';
import 'package:ai_calorie_tracker/services/auth_service.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final bool isNetworkError;
  final bool isTimeout;
  final bool isUnauthorized;

  const ApiException(
    this.message, {
    this.statusCode,
    this.isNetworkError = false,
    this.isTimeout = false,
    this.isUnauthorized = false,
  });

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({
    http.Client? httpClient,
    this.baseUrlOverride,
    Future<String?> Function({bool forceRefresh})? tokenProvider,
  }) : _http = httpClient ?? http.Client(),
       _tokenProvider = tokenProvider ?? AuthService.instance.getIdToken;

  static final ApiClient instance = ApiClient();

  final http.Client _http;
  final String? baseUrlOverride;
  final Future<String?> Function({bool forceRefresh}) _tokenProvider;

  static const Duration defaultTimeout = Duration(seconds: 20);
  static const Duration uploadTimeout = Duration(seconds: 45);

  String get _resolvedBaseUrl {
    final url = (baseUrlOverride ?? AppConfig.normalizedBaseUrl).trim();
    if (url.isEmpty) {
      throw const ApiException(
        'Server API belum dikonfigurasi (API_BASE_URL kosong).',
      );
    }
    if (!url.startsWith('https://')) {
      throw const ApiException(
        'URL API wajib menggunakan HTTPS demi keamanan data.',
      );
    }
    return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    final uri = Uri.parse('$_resolvedBaseUrl$path');
    return query == null ? uri : uri.replace(queryParameters: query);
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
    Duration timeout = defaultTimeout,
    bool retryOn401 = true,
  }) async {
    Future<http.Response> send({required bool forceRefresh}) async {
      final token = await _tokenProvider(forceRefresh: forceRefresh);
      if (token == null || token.isEmpty) {
        throw const ApiException(
          'Sesi login tidak ditemukan. Silakan masuk kembali.',
          statusCode: 401,
          isUnauthorized: true,
        );
      }

      final headers = <String, String>{
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        if (body != null) 'Content-Type': 'application/json',
      };

      final uri = _uri(path, query);
      final encoded = body != null ? jsonEncode(body) : null;

      switch (method) {
        case 'GET':
          return _http.get(uri, headers: headers).timeout(timeout);
        case 'POST':
          return _http
              .post(uri, headers: headers, body: encoded)
              .timeout(timeout);
        case 'PATCH':
          return _http
              .patch(uri, headers: headers, body: encoded)
              .timeout(timeout);
        case 'DELETE':
          return _http
              .delete(uri, headers: headers, body: encoded)
              .timeout(timeout);
        default:
          throw ApiException('Metode HTTP tidak didukung: $method');
      }
    }

    try {
      var response = await send(forceRefresh: false);

      if (response.statusCode == 401 && retryOn401) {
        response = await send(forceRefresh: true);
      }

      return _parseResponse(response);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'Koneksi ke server terlalu lambat. Periksa internet Anda dan coba lagi.',
        isTimeout: true,
      );
    } on SocketException {
      throw const ApiException(
        'Tidak ada koneksi internet. Periksa jaringan Anda.',
        isNetworkError: true,
      );
    } on http.ClientException {
      throw const ApiException(
        'Gagal terhubung ke server. Periksa koneksi internet Anda.',
        isNetworkError: true,
      );
    }
  }

  Map<String, dynamic> _parseResponse(http.Response response) {
    Map<String, dynamic> parsed = {};
    if (response.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          parsed = decoded;
        }
      } catch (_) {
        parsed = {};
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return parsed;
    }

    final message =
        (parsed['message'] as String?) ??
        (response.statusCode == 401
            ? 'Sesi Anda telah berakhir. Silakan masuk kembali.'
            : response.statusCode == 429
            ? 'Terlalu banyak permintaan. Coba lagi beberapa menit lagi.'
            : response.statusCode >= 500
            ? 'Server sedang mengalami gangguan. Coba beberapa saat lagi.'
            : 'Permintaan gagal (${response.statusCode}).');

    throw ApiException(
      message,
      statusCode: response.statusCode,
      isUnauthorized: response.statusCode == 401,
    );
  }

  Future<Map<String, dynamic>> uploadImage({
    required Uint8List bytes,
    required String filename,
    required String mimeType,
    required bool isProfile,
  }) async {
    Future<http.Response> send({required bool forceRefresh}) async {
      final token = await _tokenProvider(forceRefresh: forceRefresh);
      if (token == null || token.isEmpty) {
        throw const ApiException(
          'Sesi login tidak ditemukan. Silakan masuk kembali.',
          statusCode: 401,
          isUnauthorized: true,
        );
      }

      final path = isProfile
          ? '/api/uploads/profile-image'
          : '/api/uploads/food-image';
      final request = http.MultipartRequest('POST', _uri(path));
      request.headers['Authorization'] = 'Bearer $token';

      final parts = mimeType.split('/');
      final mediaType = parts.length == 2
          ? MediaType(parts[0], parts[1])
          : MediaType('image', 'jpeg');

      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          bytes,
          filename: filename,
          contentType: mediaType,
        ),
      );

      final streamed = await _http.send(request).timeout(uploadTimeout);
      return http.Response.fromStream(streamed);
    }

    try {
      var response = await send(forceRefresh: false);
      if (response.statusCode == 401) {
        response = await send(forceRefresh: true);
      }
      return _parseResponse(response);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'Unggah foto melebihi batas waktu. Coba lagi saat koneksi stabil.',
        isTimeout: true,
      );
    } on SocketException {
      throw const ApiException(
        'Tidak ada koneksi internet untuk mengunggah foto.',
        isNetworkError: true,
      );
    } on http.ClientException {
      throw const ApiException(
        'Gagal terhubung ke server saat mengunggah foto.',
        isNetworkError: true,
      );
    }
  }

  // PROFILE & ACCOUNT
  Future<Map<String, dynamic>?> getProfile() async {
    try {
      final res = await _request('GET', '/api/users/profile');
      return res['data'] as Map<String, dynamic>?;
    } on ApiException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createProfile(Map<String, dynamic> payload) async {
    final res = await _request('POST', '/api/users/profile', body: payload);
    return (res['data'] as Map<String, dynamic>?) ?? {};
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> payload) async {
    final res = await _request('PATCH', '/api/users/profile', body: payload);
    return (res['data'] as Map<String, dynamic>?) ?? {};
  }

  Future<void> deleteAccount() async {
    await _request('DELETE', '/api/users/account');
  }

  // FOOD LOGS
  Future<List<Map<String, dynamic>>> getFoodLogs() async {
    final res = await _request('GET', '/api/food-logs');
    final list = (res['data'] as List?) ?? [];
    return list.whereType<Map<String, dynamic>>().toList();
  }

  Future<Map<String, dynamic>> createFoodLog(Map<String, dynamic> payload) async {
    final res = await _request('POST', '/api/food-logs', body: payload);
    return (res['data'] as Map<String, dynamic>?) ?? {};
  }

  Future<Map<String, dynamic>> updateFoodLog(
    String logId,
    Map<String, dynamic> payload,
  ) async {
    final res = await _request('PATCH', '/api/food-logs/$logId', body: payload);
    return (res['data'] as Map<String, dynamic>?) ?? {};
  }

  Future<void> deleteFoodLog(String logId) async {
    await _request('DELETE', '/api/food-logs/$logId');
  }

  // DAILY SUMMARY & TARGET
  Future<List<Map<String, dynamic>>> getDailySummaryHistory({
    int days = 7,
  }) async {
    final res = await _request(
      'GET',
      '/api/daily-summary/history',
      query: {'days': days.toString()},
    );
    final list = (res['data'] as List?) ?? [];
    return list.whereType<Map<String, dynamic>>().toList();
  }

  Future<Map<String, dynamic>> syncDailyTarget(String date) async {
    final res = await _request(
      'POST',
      '/api/daily-target/sync',
      body: {'date': date},
    );
    return (res['data'] as Map<String, dynamic>?) ?? {};
  }

  // WATER LOGS
  Future<List<Map<String, dynamic>>> getWaterLogs() async {
    final res = await _request('GET', '/api/water-logs');
    final list = (res['data'] as List?) ?? [];
    return list.whereType<Map<String, dynamic>>().toList();
  }

  Future<Map<String, dynamic>> createWaterLog(
    Map<String, dynamic> payload,
  ) async {
    final res = await _request('POST', '/api/water-logs', body: payload);
    return (res['data'] as Map<String, dynamic>?) ?? {};
  }

  Future<void> deleteWaterLog(String waterLogId) async {
    await _request('DELETE', '/api/water-logs/$waterLogId');
  }

  // WEIGHT HISTORY
  Future<List<Map<String, dynamic>>> getWeightHistory() async {
    final res = await _request('GET', '/api/weight-history');
    final list = (res['data'] as List?) ?? [];
    return list.whereType<Map<String, dynamic>>().toList();
  }

  Future<Map<String, dynamic>> createWeightHistory(
    Map<String, dynamic> payload,
  ) async {
    final res = await _request('POST', '/api/weight-history', body: payload);
    return (res['data'] as Map<String, dynamic>?) ?? {};
  }

  Future<void> deleteWeightHistory(String weightId) async {
    await _request('DELETE', '/api/weight-history/$weightId');
  }

  // MEAL PLANS
  Future<List<Map<String, dynamic>>> getMealPlans() async {
    final res = await _request('GET', '/api/meal-plans');
    final list = (res['data'] as List?) ?? [];
    return list.whereType<Map<String, dynamic>>().toList();
  }

  Future<Map<String, dynamic>> generateMealPlan(String date) async {
    final res = await _request(
      'POST',
      '/api/meal-plans/generate',
      body: {'date': date},
      timeout: uploadTimeout,
    );
    return (res['data'] as Map<String, dynamic>?) ?? {};
  }

  // RECOMMENDATIONS
  Future<List<Map<String, dynamic>>> getRecommendations() async {
    final res = await _request('GET', '/api/recommendations');
    final list = (res['data'] as List?) ?? [];
    return list.whereType<Map<String, dynamic>>().toList();
  }

  Future<List<Map<String, dynamic>>> generateRecommendations({
    int? remainingCalories,
  }) async {
    final res = await _request(
      'POST',
      '/api/recommendations/generate',
      body: {
        'remainingCalories': ?remainingCalories,
      },
      timeout: uploadTimeout,
    );
    final list = (res['data'] as List?) ?? [];
    return list.whereType<Map<String, dynamic>>().toList();
  }

  // AI VISION ANALYSIS, CORRECTION & REPORT
  Future<Map<String, dynamic>> analyzeFoodImage(String imageUrl) async {
    final res = await _request(
      'POST',
      '/api/ai-results/analyze',
      body: {'imageUrl': imageUrl},
      timeout: uploadTimeout,
    );
    return (res['data'] as Map<String, dynamic>?) ?? {};
  }

  Future<Map<String, dynamic>> updateAiResult(
    String resultId,
    Map<String, dynamic> payload,
  ) async {
    final res = await _request(
      'PATCH',
      '/api/ai-results/$resultId',
      body: payload,
    );
    return (res['data'] as Map<String, dynamic>?) ?? {};
  }

  Future<void> reportAiResult(String resultId, String reason) async {
    await _request(
      'POST',
      '/api/ai-results/$resultId/report',
      body: {'reason': reason},
    );
  }
}
