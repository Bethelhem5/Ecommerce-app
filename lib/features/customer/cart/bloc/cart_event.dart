import '../models/cart.model.dart';

abstract class CartEvent {}

class AddToCart extends CartEvent {
  final CartItem item;
  AddToCart({required this.item});
}

class RemoveFromCart extends CartEvent {
  final CartItem item;
  RemoveFromCart({required this.item});
}

class UpdateCartItemQuantity extends CartEvent {
  final CartItem item;
  final int quantity;
  UpdateCartItemQuantity({required this.item, required this.quantity});
}

class ClearCart extends CartEvent {}
