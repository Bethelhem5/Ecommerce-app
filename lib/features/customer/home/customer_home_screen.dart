import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../products/ui/product_list.dart';
import '../cart/ui/cart_screen.dart';
import '../order/customer_order_screen.dart';
import '../profile/customer_profile_screen.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../../auth/bloc/auth_state.dart';
import '../../auth/ui/login_screen.dart';
import '../order/vieworder.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  int _index = 0;

  void _logout(BuildContext context) {
  context.read<AuthBloc>().add(LogoutRequested());

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => const LoginScreen()),
    (route) => false,
  );
}

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;

    // 🔐 Get JWT token safely
    String token = '';
    if (authState is AuthAuthenticated) {
      token = authState.user.token;
    }

    // 🌐 Backend base URL
    const String baseUrl = 'http://10.172.37.58:7777';

    // 💰 TODO: replace with CartBloc total
    final double amount = 1500;

    final screens = [
      const ProductListScreen(),
      const CartScreen(),
       CustomerOrderScreen(
        
       ),
           
  
      const CustomerProfileScreen(),
    ];

    return Scaffold(
     appBar: AppBar(
  automaticallyImplyLeading: false,

  title: const Text(
    'EthioMart',
    style: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.bold,
    ),
  ),

  actions: [
    // 📦 Orders icon
   /* IconButton(
      icon: const Icon(Icons.receipt_long),
      tooltip: 'My Orders',
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ViewOrdersScreen( token: token , orderId: '',),
          ),
        );
      },
    ),*/

    // 🚪 Logout icon
    IconButton(
      icon: const Icon(Icons.logout),
      onPressed: () => _logout(context),
    ),
  ],
),


      body: screens[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.store), label: 'Shop'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Cart'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
