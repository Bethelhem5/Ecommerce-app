class SellerOrder {
  final int orderId;
  final String status;
  final double totalAmount;
  final String? customerName;

  SellerOrder({
    required this.orderId,
    required this.status,
    required this.totalAmount,
    this.customerName,
  });

  factory SellerOrder.fromJson(Map<String, dynamic> json) {
    return SellerOrder(
      orderId: json['order_id'],
      status: json['status'],
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      customerName: json['User']?['name'],
    );
  }
}
