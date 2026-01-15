import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/network/api_endpoints.dart';
import 'package:url_launcher/url_launcher.dart';

class PaymentService {
  static  Future<void> initializePayment({
  required int addressId,
  required String method,
  required String token,
}) async {
  final res = await http.post(
    Uri.parse('${ApiEndpoints.baseUrl}${ApiEndpoints.payments}/initialize'),
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
    body: jsonEncode({
      'addressId': addressId,
      'method': method,
    }),
  );

  if (res.statusCode != 200) {
    throw Exception(jsonDecode(res.body)['message']);
  }

  final data = jsonDecode(res.body);
  final checkoutUrl = data['checkout_url'];

  // redirect to chapa
  await launchUrl(Uri.parse(checkoutUrl));
}
static Future<bool> checkPaymentStatus({
    required String txRef,
    required String token,
  }) async {
    final res = await http.get(
      Uri.parse(
        'http://localhost:7777/api/payments/check-status?tx_ref=$txRef',
      ),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (res.statusCode != 200) {
      throw Exception('Failed to check payment');
    }

    final data = jsonDecode(res.body);

    return data['success'] == true;
  }
}

