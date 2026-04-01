import 'package:dartz/dartz.dart';
import '../../../../core/utils/failures.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';

/// ─────────────────────────────────────────────
/// SEARCH PRODUCTS — UseCase
/// ─────────────────────────────────────────────

class SearchProducts {
  final ProductRepository repository;

  SearchProducts(this.repository);

  Future<Either<Failure, PaginatedResult<Product>>> call({
    required String query,
    required int page,
    required int pageSize,
  }) async {
    // Validation
    if (query.trim().isEmpty) {
      return Left(ValidationFailure('Search query cannot be empty'));
    }
    if (page < 1) {
      return Left(ValidationFailure('Page must be >= 1'));
    }
    if (pageSize < 1 || pageSize > 50) {
      return Left(ValidationFailure('Page size must be between 1 and 50'));
    }

    return await repository.searchProducts(
      query: query.trim(),
      page: page,
      pageSize: pageSize,
    );
  }
}