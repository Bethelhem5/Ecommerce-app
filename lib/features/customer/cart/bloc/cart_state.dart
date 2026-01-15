import '../models/cart.model.dart';

class CartState {
  final List<CartItem> items;
  final double totalAmount;

  const CartState({
    required this.items,
    required this.totalAmount,
  });

  /// Helper for empty cart
  factory CartState.empty() {
    return const CartState(
      items: [],
      totalAmount: 0,
    );
  }
}
