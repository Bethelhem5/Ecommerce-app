import 'package:dio/dio.dart';
import 'api_endpoints.dart';

/// Simple API client that can attach an Authorization bearer token.
/// Use `ApiClient.setToken(token)` after login to attach the token to requests.

class ApiClient {
  final Dio dio;
  static String? _token;
  static String? getToken() => _token;
  static void clearToken() {
    _token = null;
  }


  ApiClient({String? baseUrl})
      : dio = Dio(
          BaseOptions(
            baseUrl: baseUrl ?? ApiEndpoints.baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            headers: {'Content-Type': 'application/json'},
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (_token != null && _token!.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $_token';
          }
          print('ApiClient → ${options.method} ${options.uri}');
          return handler.next(options);
        },
        onError: (error, handler) {
          print(
              'ApiClient Error: ${error.requestOptions.method} ${error.requestOptions.uri} -> ${error.response?.statusCode} ${error.message}');
          return handler.next(error);
        },
      ),
    );
  }

  static void setToken(String? token) => _token = token;
}
