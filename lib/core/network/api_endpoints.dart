import 'package:flutter/foundation.dart';

class ApiEndpoints {
  // Base (use getter to handle Android emulator localhost mapping)
  static const String _base = 'http://localhost:7777';

  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return _base.replaceFirst('localhost', '10.0.2.2');
    }
    return _base;
  }

  // Admin
  static const String admin = '/api/admin';

  // Auth
  static const String auth = '/api/auth';
  static const String login = '/api/auth/login';
  static const String register = '/api/auth/register';

  // Products & categories
  static const String products = '/api/products';
  static const String productDetails = '/api/products/';
  static const String categories = '/api/categories';

  // Cart
  static const String cart = '/api/cart';

  // Reviews
  static const String reviews = '/api/reviews';

  // Orders
  static const String orders = '/api/orders';

  // Payments
  static const String payments = '/api/payments';

  // Addresses
  static const String addresses = '/api/addresses';

  // Product sizes
  static const String productSizes = '/api/product-sizes';

  // Seller-specific
  static const String sellerProducts = '/api/seller/products';
  static const String sellerOrders = '/api/seller/orders';

  // Admin-specific
  static const String users = '/api/admin/users';
  static const String adminOrders = '/api/admin/orders';

}
