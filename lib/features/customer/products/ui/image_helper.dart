import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../../core/network/api_endpoints.dart';

class ImageHelper {
  static String resolve(String? raw) {
    if (raw == null || raw.isEmpty) {
      return 'https://via.placeholder.com/150';
    }

    if (raw.startsWith('http')) return raw;

    String base = ApiEndpoints.baseUrl;

    if (base.contains('localhost') && !kIsWeb) {
      base = base.replaceFirst('localhost', '10.0.2.2');
    }

    return '$base/uploads/$raw';
  }
}
