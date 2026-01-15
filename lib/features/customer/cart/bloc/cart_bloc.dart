import 'package:flutter_bloc/flutter_bloc.dart';
import 'cart_event.dart';
import 'cart_state.dart';
import '../models/cart.model.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(CartState.empty()) {

    // Add to Cart
    on<AddToCart>((event, emit) {
      final items = List<CartItem>.from(state.items);

      final index =
          items.indexWhere((i) => i.product.id == event.item.product.id);

      if (index >= 0) {
        items[index] = CartItem(
          product: items[index].product,
          quantity: items[index].quantity + event.item.quantity,
        );
      } else {
        items.add(event.item);
      }

      emit(_buildState(items));
    });

    // Remove from Cart
    on<RemoveFromCart>((event, emit) {
      final items = List<CartItem>.from(state.items)
        ..removeWhere(
            (i) => i.product.id == event.item.product.id);

      emit(_buildState(items));
    });

    // Update Quantity
    on<UpdateCartItemQuantity>((event, emit) {
      final items = List<CartItem>.from(state.items);

      final index =
          items.indexWhere((i) => i.product.id == event.item.product.id);

      if (index >= 0) {
        if (event.quantity <= 0) {
          items.removeAt(index);
        } else {
          items[index] = CartItem(
            product: items[index].product,
            quantity: event.quantity,
          );
        }
      }

      emit(_buildState(items));
    });

    // Clear Cart
    on<ClearCart>((event, emit) {
      emit(CartState.empty());
    });
  }

  /// 🔥 Centralized total calculation
  CartState _buildState(List<CartItem> items) {
    final total = items.fold<double>(
      0,
      (sum, item) => sum + (item.product.price * item.quantity),
    );

    return CartState(
      items: items,
      totalAmount: total,
    );
  }
}
