import 'package:flutter/material.dart';
import '../order/seller_order_model.dart';
import '../order/bloc/seller_order_bloc.dart';
import '../order/bloc/seller_order_event.dart';
import '../order/bloc/seller_order_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


class OrderCard extends StatelessWidget {
  final SellerOrder order;
  const OrderCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order #${order.orderId}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('Customer: ${order.customerName ?? "N/A"}'),
            Text('Total: ${order.totalAmount}'),

            DropdownButton<String>(
              value: order.status,
              items: const [
                DropdownMenuItem(value: 'pending', child: Text('Pending')),
                DropdownMenuItem(value: 'confirmed', child: Text('Confirmed')),
                DropdownMenuItem(value: 'shipped', child: Text('Shipped')),
                DropdownMenuItem(value: 'delivered', child: Text('Delivered')),
              ],
              onChanged: (val) {
                if (val == null) return;
                context.read<SellerOrderBloc>().add(
                      UpdateSellerOrderStatus(order.orderId, val),
                    );
              },
            ),
          ],
        ),
      ),
    );
  }
}
