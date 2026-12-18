/// Model data akun hasil query tabel `tb_login`.
class LoginUserModel {
  const LoginUserModel({
    required this.idLogin,
    required this.email,
    required this.username,
    required this.password,
    required this.role,
  });

  final int idLogin;
  final String email;
  final String username;
  final String password;
  final String role;

  bool get isAdmin => role.toLowerCase() == 'admin';

  factory LoginUserModel.fromJson(Map<String, dynamic> json) {
    return LoginUserModel(
      idLogin: int.tryParse(json['id_login']?.toString() ?? '') ?? 0,
      email: json['email']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      password: json['password']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
    );
  }
}
