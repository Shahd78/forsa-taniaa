import 'package:equatable/equatable.dart';

enum ProductCreationStatus { idle, uploading, success, error }

class ProductCreationState extends Equatable {
  final ProductCreationStatus status;
  final String? errorMessage;

  const ProductCreationState({
    this.status = ProductCreationStatus.idle,
    this.errorMessage,
  });

  ProductCreationState copyWith({
    ProductCreationStatus? status,
    String? errorMessage,
  }) {
    return ProductCreationState(
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, errorMessage];
}
