import 'package:equatable/equatable.dart';

abstract class SellerProductEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadSellerProducts extends SellerProductEvent {}
