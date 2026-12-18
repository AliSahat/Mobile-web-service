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

/// Hasil pemanggilan endpoint `register.php`.
class RegisterResponse {
  const RegisterResponse({
    required this.isSuccess,
    required this.message,
    required this.user,
    required this.statusCode,
    required this.rawJson,
  });

  final bool isSuccess;
  final String message;
  final LoginUserModel? user;
  final int statusCode;
  final String rawJson;
}

/// Service autentikasi yang berkomunikasi dengan REST API PHP.
class AuthService {
  static String get defaultEndpoint {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/cek_login.php';
    }
    return 'http://localhost:8000/cek_login.php';
  }

  static String deriveRegisterEndpoint(String loginEndpoint) {
    final trimmed = loginEndpoint.trim();
    final source = trimmed.isEmpty ? defaultEndpoint : trimmed;
    final uri = Uri.tryParse(source);
    if (uri != null && uri.hasScheme && uri.pathSegments.isNotEmpty) {
      final segments = List<String>.from(uri.pathSegments);
      segments[segments.length - 1] = 'register.php';
      return uri.replace(pathSegments: segments).toString();
    }
    return source.replaceFirst(RegExp(r'cek_login\.php$'), 'register.php');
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
      final user = _parseFirstUser(decoded['result']);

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

  /// Mendaftarkan akun baru ke tabel `tb_login` melalui `register.php`.
  static Future<RegisterResponse> register({
    required String email,
    required String username,
    required String password,
    String role = 'user',
    String? loginEndpointUrl,
  }) async {
    final url = deriveRegisterEndpoint(loginEndpointUrl ?? defaultEndpoint);

    try {
      final response = await _dio.post<dynamic>(
        url,
        data: FormData.fromMap({
          'email': email,
          'username': username,
          'password': password,
          'role': role,
        }),
      );

      final decoded = _decodeBody(response.data);
      final rawJson = const JsonEncoder.withIndent('  ').convert(decoded);
      final status = decoded['status'] == true;
      final message = decoded['message']?.toString() ??
          (status ? 'Registrasi berhasil.' : 'Registrasi gagal.');
      final user = _parseFirstUser(decoded['result']);

      return RegisterResponse(
        isSuccess: status,
        message: message,
        user: user,
        statusCode: response.statusCode ?? 200,
        rawJson: rawJson,
      );
    } on DioException catch (e) {
      throw Exception(_mapDioError(e, url));
    } on FormatException {
      throw Exception(
        'Response server bukan JSON yang valid. Pastikan endpoint mengarah ke register.php.',
      );
    }
  }

  static LoginUserModel? _parseFirstUser(dynamic resultList) {
    if (resultList is List && resultList.isNotEmpty) {
      final first = resultList.first;
      if (first is Map<String, dynamic>) {
        return LoginUserModel.fromJson(first);
      }
      if (first is Map) {
        return LoginUserModel.fromJson(Map<String, dynamic>.from(first));
      }
    }
    return null;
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
