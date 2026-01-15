import 'package:jwt_decoder/jwt_decoder.dart';
import '../models/user_model.dart';
import '../models/user_role.dart';
import 'auth_api.dart';

class AuthRepository {
  final AuthApi api;

  AuthRepository(this.api);

  /// ✅ LOGIN → returns UserModel
  Future<UserModel> login(String email, String password) async {
    final data = await api.login(email, password);

    final String token = data['token']; // MUST exist

    final decodedToken = JwtDecoder.decode(token);

    return UserModel(
      id: decodedToken['user_id'],
      email: email,
      name: decodedToken['name'] ?? '',
      role: roleFromString(decodedToken['role']),
      token: token,
    );
  }

  /// ✅ REGISTER → NO UserModel, NO token
  Future<void> register(
    String name,
    String email,
    String password,
  ) async {
    await api.register(name, email, password);
  }
}
