import 'package:dio/dio.dart';

import '../model/user_model.dart';

class UserService {
  static final Dio _dio = Dio();
  static const _baseUrl = 'https://reqres.in/api';
  static const _users = 'users';

  // Get List User
  static Future<List<UserModel>> fetchUser() async {
    try {
      final response = await _dio.get(
        '$_baseUrl/$_users',
        queryParameters: {
          'page': '1',
        },
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data['data'];
        List<UserModel> users = List.from(
          data.map((user) => UserModel.fromJson(json: user)),
        );
        return users;
      }
      throw Exception('Gagal memuat daftar user');
    } catch (e) {
      rethrow;
    }
  }

  // Tugas 7.5: Get Detail User (https://reqres.in/api/users/:id)
  static Future<UserModel> fetchUserDetail(int id) async {
    try {
      final response = await _dio.get('$_baseUrl/$_users/$id');
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data['data'];
        return UserModel.fromJson(json: data);
      }
      throw Exception('Gagal memuat detail user');
    } catch (e) {
      rethrow;
    }
  }
}
