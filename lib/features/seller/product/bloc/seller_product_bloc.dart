import 'package:flutter_bloc/flutter_bloc.dart';
import 'seller_product_event.dart';
import 'seller_product_state.dart';
import '../models/seller_product_model.dart';
import '../../../../core/api_service.dart';

class SellerProductBloc
    extends Bloc<SellerProductEvent, SellerProductState> {
  SellerProductBloc() : super(SellerProductInitial()) {
    on<LoadSellerProducts>((event, emit) async {
      emit(SellerProductLoading());
      try {
        final data = await ApiService.getList('api/products');
        final products = data.map((e) {
          try {
            return SellerProductModel.fromJson(Map<String, dynamic>.from(e as Map));
          } catch (ex) {
            // skip malformed item
            print('SellerProductBloc: failed parse item: $ex');
            return null;
          }
        }).whereType<SellerProductModel>().toList();

        emit(SellerProductLoaded(products));
      } catch (e) {
        print('SellerProductBloc: load error: $e');
        emit(SellerProductError(e.toString()));
      }
    });
  }
}
