import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_state.dart';
import '../order/paymemnt_service.dart';
import '../order/payment_result.dart';

class PaymentResultHandlerScreen extends StatefulWidget {
  final String txRef;

  const PaymentResultHandlerScreen({
    super.key,
    required this.txRef,
  });

  @override
  State<PaymentResultHandlerScreen> createState() =>
      _PaymentResultHandlerScreenState();
}

class _PaymentResultHandlerScreenState
    extends State<PaymentResultHandlerScreen> {
  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    final authState = context.read<AuthBloc>().state;

    if (authState is! AuthAuthenticated) return;

    try {
      final success = await PaymentService.checkPaymentStatus(
        txRef: widget.txRef,
        token: authState.token,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentResultScreen(success: success),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const PaymentResultScreen(success: false),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
