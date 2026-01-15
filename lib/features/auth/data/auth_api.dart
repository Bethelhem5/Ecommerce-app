import 'dart:convert';
import'package:http/http.dart' as http;

class AuthApi {
  static const String baseUrl = "http://localhost:7777/api/auth";

  AuthApi(); // Constructor takes no arguments

  /// Login API
  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/login');

    try {
      print('AuthApi: POST $url payload: {email: $email, password: ***}');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      print(
          'AuthApi: response code=${response.statusCode} body=${response.body}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        return (body is Map) ? Map<String, dynamic>.from(body) : {'data': body};
      } else {
        throw Exception(
            'Login failed: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      print('AuthApi: login error: $e');
      rethrow;
    }
  }

  /// Register API
  Future<Map<String, dynamic>> register(
      String name, String email, String password) async {
    final url = Uri.parse('$baseUrl/register');

    try {
      print(
          'AuthApi: POST $url payload: {name: $name, email: $email, password: ***}');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      );

      print(
          'AuthApi: response code=${response.statusCode} body=${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final body = jsonDecode(response.body);
        return (body is Map) ? Map<String, dynamic>.from(body) : {'data': body};
      } else {
        throw Exception(
            'Register failed: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      print('AuthApi: register error: $e');
      rethrow;
    }
  }
}
