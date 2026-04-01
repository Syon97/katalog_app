import 'package:equatable/equatable.dart';

/// ─────────────────────────────────────────────
/// PRODUCT DETAIL EVENTS
/// ─────────────────────────────────────────────

abstract class ProductDetailEvent extends Equatable {
  const ProductDetailEvent();

  @override
  List<Object?> get props => [];
}

/// Load product detail by ID
class LoadProductDetail extends ProductDetailEvent {
  final int productId;

  const LoadProductDetail(this.productId);

  @override
  List<Object?> get props => [productId];
}

/// Change selected image in gallery
class ChangeSelectedImage extends ProductDetailEvent {
  final int imageIndex;

  const ChangeSelectedImage(this.imageIndex);

  @override
  List<Object?> get props => [imageIndex];
}

/// Toggle favorite
class ToggleFavorite extends ProductDetailEvent {
  const ToggleFavorite();
}