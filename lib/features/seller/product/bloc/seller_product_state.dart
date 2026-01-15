import 'package:equatable/equatable.dart';
import '../models/seller_product_model.dart';

abstract class SellerProductState extends Equatable {
  @override
  List<Object?> get props => [];
}

class SellerProductInitial extends SellerProductState {}
class SellerProductLoading extends SellerProductState {}

class SellerProductLoaded extends SellerProductState {
  final List<SellerProductModel> products;

  SellerProductLoaded(this.products);

  @override
  List<Object?> get props => [products];
}

class SellerProductError extends SellerProductState {
  final String message;
  SellerProductError(this.message);

  @override
  List<Object?> get props => [message];
}
