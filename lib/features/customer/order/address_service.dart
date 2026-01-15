import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/network/api_endpoints.dart';

class AddressService {
  static Future<int> createAddress({
    required String street,
    required String city,
    required String country,
    required String token,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiEndpoints.baseUrl}${ApiEndpoints.addresses}'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'street': street,
        'city': city,
        'country': country,
      }),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Failed to create address');
    }

    return jsonDecode(response.body)['address']['address_id'];
  }
}
