import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class ChapaPaymentWebPage extends StatefulWidget {
  const ChapaPaymentWebPage({super.key});

  @override
  State<ChapaPaymentWebPage> createState() => _ChapaPaymentWebPageState();
}

class _ChapaPaymentWebPageState extends State<ChapaPaymentWebPage> {
  bool loading = false;
  String status = 'idle'; // idle | waiting | success | failed
  String? txRef;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chapa Payment'),
        leading: BackButton(onPressed: () => Navigator.pop(context)),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _buildContent(),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (status == 'success') {
      return _result(
        Icons.check_circle,
        Colors.green,
        'Payment Successful',
      );
    }

    if (status == 'failed') {
      return _result(
        Icons.cancel,
        Colors.red,
        'Payment Failed',
      );
    }

    if (status == 'waiting') {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text(
            'Waiting for payment confirmation...\n'
            'Please complete payment in the opened tab.',
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    // idle
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: loading ? null : _startPayment,
        child: loading
            ? const CircularProgressIndicator()
            : const Text('Pay with Chapa'),
      ),
    );
  }

  Widget _result(IconData icon, Color color, String text) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 80, color: color),
        const SizedBox(height: 16),
        Text(text, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Back'),
        ),
      ],
    );
  }

  Future<void> _startPayment() async {
    setState(() {
      loading = true;
      status = 'idle';
    });

    // 1️⃣ Initialize payment
    final res = await http.post(
      Uri.parse('https://YOUR_API_URL/payment/initialize'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer YOUR_TOKEN',
      },
      body: jsonEncode({
        'amount': 100,
        'currency': 'ETB',
      }),
    );

    loading = false;

    if (res.statusCode != 200) {
      setState(() => status = 'failed');
      return;
    }

    final data = jsonDecode(res.body);
    txRef = data['tx_ref'];

    // 2️⃣ Open Chapa in new tab
    await launchUrl(
      Uri.parse(data['checkout_url']),
      mode: LaunchMode.externalApplication,
    );

    // 3️⃣ Start polling backend
    setState(() => status = 'waiting');
    _pollPaymentStatus();
  }

  Future<void> _pollPaymentStatus() async {
    const interval = Duration(seconds: 4);
    const maxAttempts = 20;
    int attempts = 0;

    Timer.periodic(interval, (timer) async {
      attempts++;

      final res = await http.get(
        Uri.parse(
          'https://YOUR_API_URL/payment/check-status?tx_ref=$txRef',
        ),
        headers: {
          'Authorization': 'Bearer YOUR_TOKEN',
        },
      );

      if (res.statusCode == 200) {
        final result = jsonDecode(res.body);

        if (result['status'] == 'success') {
          timer.cancel();
          setState(() => status = 'success');
        } else if (result['status'] == 'failed') {
          timer.cancel();
          setState(() => status = 'failed');
        }
      }

      if (attempts >= maxAttempts) {
        timer.cancel();
        setState(() => status = 'failed');
      }
    });
  }
}
