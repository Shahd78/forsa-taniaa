import 'package:equatable/equatable.dart';

class ProductDetailsState extends Equatable {
  final bool isFavorite;
  final bool isTogglingFavorite;
  final bool isStartingConversation;

  const ProductDetailsState({
    this.isFavorite = false,
    this.isTogglingFavorite = false,
    this.isStartingConversation = false,
  });

  ProductDetailsState copyWith({
    bool? isFavorite,
    bool? isTogglingFavorite,
    bool? isStartingConversation,
  }) {
    return ProductDetailsState(
      isFavorite: isFavorite ?? this.isFavorite,
      isTogglingFavorite: isTogglingFavorite ?? this.isTogglingFavorite,
      isStartingConversation: isStartingConversation ?? this.isStartingConversation,
    );
  }

  @override
  List<Object?> get props => [isFavorite, isTogglingFavorite, isStartingConversation];
}