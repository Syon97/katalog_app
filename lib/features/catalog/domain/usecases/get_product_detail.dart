import 'package:dartz/dartz.dart';
import '../../../../core/utils/failures.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';

/// ─────────────────────────────────────────────
/// GET PRODUCT DETAIL — UseCase
/// ─────────────────────────────────────────────

class GetProductDetail {
  final ProductRepository repository;

  GetProductDetail(this.repository);

  Future<Either<Failure, ProductDetail>> call(int productId) async {
    // Validation
    if (productId < 1) {
      return Left(ValidationFailure('Product ID must be >= 1'));
    }

    return await repository.getProductById(productId);
  }
}