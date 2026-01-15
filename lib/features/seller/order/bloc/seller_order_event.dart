abstract class SellerOrderEvent {}

class LoadSellerOrders extends SellerOrderEvent {}

class UpdateSellerOrderStatus extends SellerOrderEvent {
  final int orderId;
  final String status;

  UpdateSellerOrderStatus(this.orderId, this.status);
}
