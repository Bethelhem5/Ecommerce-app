import 'user_role.dart';

class UserModel {
  final int id;
  final String email;
  final UserRole role;
  final String token;
  final String name;

  UserModel({
    required this.id,
    required this.email,
    required this.role,
    required this.token,
    required this.name,
  });

  /// ONLY for LOGIN response
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['user_id'] ?? json['id'],
      email: json['email'],
      name: json['name'] ?? '',
      role: roleFromString(json['role']),
      token: json['token'], // token MUST exist here
    );
  }
}
