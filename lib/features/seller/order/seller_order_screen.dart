import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/seller_order_bloc.dart';
import 'bloc/seller_order_event.dart';
import 'bloc/seller_order_state.dart';
import '../order/seller_order_model.dart';
import '../order/order_card.dart';

class SellerOrdersScreen extends StatelessWidget {
  const SellerOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SellerOrderBloc()..add(LoadSellerOrders()),
      child: Scaffold(
        appBar: AppBar(title: const Text('Seller Orders')),
        body: BlocBuilder<SellerOrderBloc, SellerOrderState>(
          builder: (context, state) {
            if (state is SellerOrderLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is SellerOrderError) {
              return Center(child: Text(state.message));
            }

            if (state is SellerOrderLoaded) {
              return ListView.builder(
                itemCount: state.orders.length,
                itemBuilder: (_, i) {
                  return OrderCard(order: state.orders[i]);
                },
              );
            }
if (state is SellerOrderLoaded) {
  if (state.orders.isEmpty) {
    return const Center(child: Text('No orders found'));
  }

  return ListView.builder(
    itemCount: state.orders.length,
    itemBuilder: (_, i) {
      return OrderCard(order: state.orders[i]);
    },
  );
}

            return const SizedBox();
          },
        ),
      ),
    );
  }
}
