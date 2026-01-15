import '../seller_order_model.dart';

abstract class SellerOrderState {}

class SellerOrderInitial extends SellerOrderState {}

class SellerOrderLoading extends SellerOrderState {}

class SellerOrderLoaded extends SellerOrderState {
  final List<SellerOrder> orders;
  SellerOrderLoaded(this.orders);
}

class SellerOrderError extends SellerOrderState {
  final String message;
  SellerOrderError(this.message);
}
