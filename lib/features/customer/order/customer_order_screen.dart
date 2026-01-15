import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_state.dart';
import '../cart/bloc/cart_bloc.dart';
import '../cart/bloc/cart_state.dart';
import '../order/paymemnt_service.dart';
import '../order/address_service.dart';
import '../order/cart_service.dart';

class CustomerOrderScreen extends StatefulWidget {
  const CustomerOrderScreen({Key? key}) : super(key: key);

  @override
  State<CustomerOrderScreen> createState() => _CustomerOrderScreenState();
}

class _CustomerOrderScreenState extends State<CustomerOrderScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _streetController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();

  bool _loading = false;

  @override
  void dispose() {
    _streetController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  double _calculateTotal(CartState cartState) {
    return cartState.items.fold(
      0,
      (sum, item) => sum + (item.quantity * item.product.price),
    );
  }

 Future<void> _proceedToChapa() async {
  final form = _formKey.currentState;
  if (form == null || !form.validate()) return;

  final authState = context.read<AuthBloc>().state;
  if (authState is! AuthAuthenticated) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Please login first')));
    return;
  }

  final cartItems = context.read<CartBloc>().state.items;
  if (cartItems.isEmpty) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Your cart is empty')));
    return;
  }

  setState(() => _loading = true);

  try {
    // 1️⃣ SAVE CART TO BACKEND
    await CartService.syncCart(
      items: cartItems,
      token: authState.token,
    );

    // 2️⃣ CREATE ADDRESS
    final addressId = await AddressService.createAddress(
      street: _streetController.text.trim(),
      city: _cityController.text.trim(),
      country: _countryController.text.trim(),
      token: authState.token,
    );

    // 3️⃣ INITIALIZE PAYMENT
    await PaymentService.initializePayment(
      addressId: addressId,
      method: 'chapa',
      token: authState.token,
    );

  } catch (e) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(e.toString())));
  } finally {
    if (mounted) setState(() => _loading = false);
  }
}

     
   

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shipping Address')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _streetController,
                decoration: const InputDecoration(
                  labelText: 'Street Address',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Street required' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _cityController,
                decoration: const InputDecoration(
                  labelText: 'City',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'City required' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _countryController,
                decoration: const InputDecoration(
                  labelText: 'Country',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Country required' : null,
              ),
              const SizedBox(height: 24),

              BlocBuilder<CartBloc, CartState>(
                builder: (context, cartState) {
                  final total = _calculateTotal(cartState);
                  return Text(
                    'Total: ETB ${total.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _proceedToChapa,
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Pay with Chapa'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
