import 'package:equatable/equatable.dart';
import '../../domain/models/product.dart';

/// ─────────────────────────────────────────────
/// PRODUCT DETAIL STATES
/// ─────────────────────────────────────────────

abstract class ProductDetailState extends Equatable {
  const ProductDetailState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class ProductDetailInitial extends ProductDetailState {
  const ProductDetailInitial();
}

/// Loading product detail
class ProductDetailLoading extends ProductDetailState {
  const ProductDetailLoading();
}

/// Product detail loaded
class ProductDetailLoaded extends ProductDetailState {
  final ProductDetail product;
  final int selectedImageIndex;
  final bool isFavorite;

  const ProductDetailLoaded({
    required this.product,
    this.selectedImageIndex = 0,
    this.isFavorite = false,
  });

  @override
  List<Object?> get props => [product, selectedImageIndex, isFavorite];

  ProductDetailLoaded copyWith({
    ProductDetail? product,
    int? selectedImageIndex,
    bool? isFavorite,
  }) {
    return ProductDetailLoaded(
      product: product ?? this.product,
      selectedImageIndex: selectedImageIndex ?? this.selectedImageIndex,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  /// Get currently selected image URL
  String get selectedImage {
    if (product.images.isEmpty) return product.thumbnail;
    return product.images[selectedImageIndex.clamp(0, product.images.length - 1)];
  }
}

/// Error loading product
class ProductDetailError extends ProductDetailState {
  final String message;

  const ProductDetailError(this.message);

  @override
  List<Object?> get props => [message];
}