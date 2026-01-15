import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/network/api_endpoints.dart';
import '../../customer/cart/models/cart.model.dart';

class CartService {
  static Future<void> syncCart({
    required List<CartItem> items,
    required String token,
  }) async {
    for (final item in items) {
      final res = await http.post(
        Uri.parse(
          '${ApiEndpoints.baseUrl}${ApiEndpoints.cart}/add',
        ),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'productId': item.product.id,
          'quantity': item.quantity,
        }),
      );

      if (res.statusCode != 200 && res.statusCode != 201) {
        throw Exception(
          'Failed to sync cart: ${res.body}',
        );
      }
    }
  }
}
