import 'dart:typed_data';
import 'network/api_client.dart';
import 'package:dio/dio.dart';

class ApiService {
  static final ApiClient _client = ApiClient();

  /* =========================
     GET LIST
     ========================= */
  static Future<List<dynamic>> getList(String path) async {
    final response = await _client.dio.get('/$path');
    final data = response.data;

    if (data is List) {
      return List<dynamic>.from(data);
    }

    if (data is Map) {
      for (final key in [
        'data',
        'results',
        'items',
        'categories',
        'customers',
        'users',
        'sellers',
        'products'
      ]) {
        if (data[key] is List) {
          return List<dynamic>.from(data[key]);
        }
      }

      final maybeList = data.values.where((v) => v is Map).toList();
      if (maybeList.isNotEmpty) {
        return List<dynamic>.from(maybeList);
      }
    }

    throw FormatException(
        'Unexpected response type for getList: ${data.runtimeType}');
  }

  /* =========================
     GET SINGLE
     ========================= */
  static Future<Map<String, dynamic>> get(String path) async {
    final response = await _client.dio.get('/$path');
    return Map<String, dynamic>.from(response.data as Map);
  }

  /* =========================
     POST JSON
     ========================= */
  static Future<Map<String, dynamic>> post(
      String path, Map<String, dynamic> data) async {
    final response = await _client.dio.post('/$path', data: data);
    return Map<String, dynamic>.from(response.data as Map);
  }

  /* =========================
     POST MULTIPART (MOBILE)
     ========================= */
  static Future<Map<String, dynamic>> postMultipart(
    String path,
    Map<String, dynamic> fields, {
    String? filePath,
    String fileField = 'image',
  }) async {
    final form = FormData();

    fields.forEach((k, v) {
      form.fields.add(MapEntry(k, v?.toString() ?? ''));
    });

    if (filePath != null && filePath.isNotEmpty) {
      form.files.add(
        MapEntry(
          fileField,
          await MultipartFile.fromFile(filePath),
        ),
      );
    }

    final response = await _client.dio.post('/$path', data: form);
    return Map<String, dynamic>.from(response.data as Map);
  }

  /* =========================
     POST MULTIPART (WEB)
     ========================= */
  static Future<Map<String, dynamic>> postMultipartBytes(
    String path,
    Map<String, dynamic> fields, {
    required Uint8List fileBytes,
    required String fileName,
    String fileField = 'image',
  }) async {
    final form = FormData();

    fields.forEach((k, v) {
      form.fields.add(MapEntry(k, v?.toString() ?? ''));
    });

    form.files.add(
      MapEntry(
        fileField,
        MultipartFile.fromBytes(
          fileBytes,
          filename: fileName,
        ),
      ),
    );

    final response = await _client.dio.post('/$path', data: form);
    return Map<String, dynamic>.from(response.data as Map);
  }

  /* =========================
     PUT JSON
     ========================= */
  static Future<Map<String, dynamic>> put(
      String path, Map<String, dynamic> data) async {
    final response = await _client.dio.put('/$path', data: data);
    return Map<String, dynamic>.from(response.data as Map);
  }

  /* =========================
     PUT MULTIPART (MOBILE)
     ========================= */
  static Future<Map<String, dynamic>> putMultipart(
    String path,
    Map<String, dynamic> fields, {
    String? filePath,
    String fileField = 'image',
  }) async {
    final form = FormData();

    fields.forEach((k, v) {
      form.fields.add(MapEntry(k, v?.toString() ?? ''));
    });

    if (filePath != null && filePath.isNotEmpty) {
      form.files.add(
        MapEntry(
          fileField,
          await MultipartFile.fromFile(filePath),
        ),
      );
    }

    final response = await _client.dio.put('/$path', data: form);
    return Map<String, dynamic>.from(response.data as Map);
  }

  /* =========================
     DELETE
     ========================= */
  static Future<void> delete(String path) async {
    await _client.dio.delete('/$path');
  }

/* =========================
   PATCH JSON
   ========================= */
static Future<Map<String, dynamic>> patch(
  String path,
  Map<String, dynamic> data,
) async {
  final response = await _client.dio.patch('/$path', data: data);
  return Map<String, dynamic>.from(response.data as Map);
}
}