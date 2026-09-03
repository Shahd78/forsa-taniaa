import 'package:equatable/equatable.dart';
import '../models/product_model.dart';

enum HomeStatus { loading, loaded, empty, error }

class HomeState extends Equatable {
  final HomeStatus status;
  final List<ProductModel> products;
  final String? errorMessage;

  const HomeState({
    this.status = HomeStatus.loading,
    this.products = const [],
    this.errorMessage,
  });

  HomeState copyWith({
    HomeStatus? status,
    List<ProductModel>? products,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      products: products ?? this.products,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, products, errorMessage];
}
