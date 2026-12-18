import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

import '../models/login_user_model.dart';

/// Hasil pemanggilan endpoint `cek_login.php`.
class LoginResponse {
  const LoginResponse({
    required this.user,
    required this.statusCode,
    required this.rawJson,
  });

  final LoginUserModel? user;
  final int statusCode;
  final String rawJson;

  bool get isSuccess => user != null;
}

/// Service autentikasi yang berkomunikasi dengan REST API PHP (`cek_login.php`).
class AuthService {
  static String get defaultEndpoint {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/cek_login.php';
    }
    return 'http://localhost:8000/cek_login.php';
  }

  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 8),
      headers: {'Accept': 'application/json'},
    ),
  );

  /// Mengirim kredensial `username` dan `password` dengan `POST` `form-data`.
  static Future<LoginResponse> login({
    required String username,
    required String password,
    String? endpointUrl,
  }) async {
    final url = (endpointUrl == null || endpointUrl.trim().isEmpty)
        ? defaultEndpoint
        : endpointUrl.trim();

    try {
      final response = await _dio.post<dynamic>(
        url,
        data: FormData.fromMap({'username': username, 'password': password}),
      );

      final decoded = _decodeBody(response.data);
      final rawJson = const JsonEncoder.withIndent('  ').convert(decoded);
      final resultList = decoded['result'];

      LoginUserModel? user;
      if (resultList is List && resultList.isNotEmpty) {
        final first = resultList.first;
        if (first is Map<String, dynamic>) {
          user = LoginUserModel.fromJson(first);
        } else if (first is Map) {
          user = LoginUserModel.fromJson(Map<String, dynamic>.from(first));
        }
      }

      return LoginResponse(
        user: user,
        statusCode: response.statusCode ?? 200,
        rawJson: rawJson,
      );
    } on DioException catch (e) {
      throw Exception(_mapDioError(e, url));
    } on FormatException {
      throw Exception(
        'Response server bukan JSON yang valid. Pastikan endpoint mengarah ke cek_login.php.',
      );
    }
  }

  static Map<String, dynamic> _decodeBody(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    if (data is String) {
      final trimmed = data.trim();
      if (trimmed.isEmpty) {
        throw const FormatException('Empty response');
      }
      final parsed = jsonDecode(trimmed);
      if (parsed is Map<String, dynamic>) {
        return parsed;
      }
      if (parsed is Map) {
        return Map<String, dynamic>.from(parsed);
      }
    }
    throw const FormatException('Unexpected JSON structure');
  }

  static String _mapDioError(DioException e, String url) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return 'Koneksi ke server melebihi batas waktu ($url).';
      case DioExceptionType.connectionError:
        return 'Tidak dapat terhubung ke $url. Jalankan server PHP lokal: '
            'php -S 0.0.0.0:8000 -t aplikasilogin';
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        return 'Server mengembalikan status HTTP ${code ?? '-'}.';
      case DioExceptionType.cancel:
        return 'Permintaan login dibatalkan.';
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return 'Terjadi kesalahan jaringan: ${e.message ?? 'tidak diketahui'}.';
    }
  }
}
