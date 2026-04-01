import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_product_detail.dart';
import 'product_detail_event.dart';
import 'product_detail_state.dart';

/// ─────────────────────────────────────────────
/// PRODUCT DETAIL BLOC
/// ─────────────────────────────────────────────

class ProductDetailBloc extends Bloc<ProductDetailEvent, ProductDetailState> {
  final GetProductDetail getProductDetail;

  ProductDetailBloc({required this.getProductDetail}) : super(const ProductDetailInitial()) {
    on<LoadProductDetail>(_onLoadProductDetail);
    on<ChangeSelectedImage>(_onChangeSelectedImage);
    on<ToggleFavorite>(_onToggleFavorite);
  }

  Future<void> _onLoadProductDetail(
    LoadProductDetail event,
    Emitter<ProductDetailState> emit,
  ) async {
    emit(const ProductDetailLoading());

    final result = await getProductDetail(event.productId);

    result.fold(
      (failure) => emit(ProductDetailError(failure.message)),
      (product) => emit(ProductDetailLoaded(product: product)),
    );
  }

  void _onChangeSelectedImage(
    ChangeSelectedImage event,
    Emitter<ProductDetailState> emit,
  ) {
    final currentState = state;
    if (currentState is ProductDetailLoaded) {
      emit(currentState.copyWith(selectedImageIndex: event.imageIndex));
    }
  }

  void _onToggleFavorite(
    ToggleFavorite event,
    Emitter<ProductDetailState> emit,
  ) {
    final currentState = state;
    if (currentState is ProductDetailLoaded) {
      emit(currentState.copyWith(isFavorite: !currentState.isFavorite));
    }
  }
}