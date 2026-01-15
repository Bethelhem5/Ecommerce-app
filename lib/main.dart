import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart'; // kIsWeb
import 'package:device_preview/device_preview.dart';

// Core
import 'core/network/api_client.dart';
import 'core/network/api_endpoints.dart';

// Auth
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/data/auth_api.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/ui/login_screen.dart';

// Products
import 'features/customer/products/bloc/product_bloc.dart';
import 'features/customer/products/bloc/product_event.dart';
import 'features/customer/products/data/product_repository.dart';

// Cart
import 'features/customer/cart/bloc/cart_bloc.dart';

// Payment
import 'features/customer/order/payment_handler.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final authRepository = AuthRepository(AuthApi());
  final productRepository = ProductRepository();

  /// ✅ SAFE URL parsing (works on Web & Mobile)
  final Uri uri = Uri.base;
  final String? txRef = kIsWeb ? uri.queryParameters['tx_ref'] : null;

  runApp(
    DevicePreview(
      enabled: true,
      builder: (context) => MultiRepositoryProvider(
        providers: [
          RepositoryProvider<AuthRepository>.value(value: authRepository),
          RepositoryProvider<ProductRepository>.value(value: productRepository),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>(
              create: (context) =>
                  AuthBloc(context.read<AuthRepository>()),
            ),
            BlocProvider<ProductBloc>(
              create: (context) =>
                  ProductBloc(context.read<ProductRepository>())
                    ..add(LoadProducts()),
            ),
            BlocProvider<CartBloc>(
              create: (_) => CartBloc(),
            ),
          ],
          child: MyApp(txRef: txRef),
        ),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  final String? txRef;

  const MyApp({super.key, this.txRef});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      useInheritedMediaQuery: true,
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      title: 'EthioMart',
      theme: ThemeData(
        primaryColor: const Color(0xFF1A1A1A),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.grey,
          foregroundColor: Colors.white,
        ),
      ),

      /// ✅ Automatically handle payment redirect
      home: txRef != null
          ? PaymentResultHandlerScreen(txRef: txRef!)
          : const LoginScreen(),
    );
  }
}
