import 'package:flutter_bloc/flutter_bloc.dart';

import 'seller_order_event.dart';
import 'seller_order_state.dart';
import '../seller_order_model.dart';
import '../../../../core/api_service.dart';
import 'package:flutter/foundation.dart';


class SellerOrderBloc extends Bloc<SellerOrderEvent, SellerOrderState> {
  SellerOrderBloc() : super(SellerOrderInitial()) {
    on<LoadSellerOrders>(_loadOrders);
    on<UpdateSellerOrderStatus>(_updateStatus);
  }

  Future<void> _loadOrders(
  LoadSellerOrders event,
  Emitter<SellerOrderState> emit,
) async {
  emit(SellerOrderLoading());
  try {
    final res = await ApiService.get('api/orders/seller');
    debugPrint('SELLER ORDER RESPONSE => $res');
    if (res['orders'] == null) {
      emit( SellerOrderLoaded([]));
      return;
    }
    final orders = (res['orders'] as List)
        .map((e) => SellerOrder.fromJson(e))
        .toList();
    emit(SellerOrderLoaded(orders));
  } catch (e, s) {
    debugPrint('SELLER ORDER ERROR => $e');
    debugPrintStack(stackTrace: s);
    emit(SellerOrderError('Failed to load orders'));
  }
}

  Future<void> _updateStatus(
    UpdateSellerOrderStatus event,
    Emitter<SellerOrderState> emit,
  ) async {
    try {
      // 👇 PATCH FIX
      await ApiService.post(
        'api/orders/seller/${event.orderId}/status',
        {'status': event.status},
      );

      add(LoadSellerOrders());
    } catch (e) {
      emit(SellerOrderError('Failed to update status'));
    }
  }
}
