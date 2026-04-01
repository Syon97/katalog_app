import 'package:dartz/dartz.dart';
import '../../../../core/utils/failures.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';

/// ─────────────────────────────────────────────
/// GET PRODUCTS — UseCase
///
/// UseCases encapsulate business logic.
/// Each UseCase does ONE thing and does it well.
///
/// Why UseCases?
/// - Single Responsibility Principle
/// - Easy to test (mock the repository)
/// - Business logic stays out of the UI
/// - Reusable across multiple UI screens
/// ─────────────────────────────────────────────

class GetProducts {
  final ProductRepository repository;

  GetProducts(this.repository);

  /// Execute the use case
  Future<Either<Failure, PaginatedResult<Product>>> call({
    required int page,
    required int pageSize,
    String? category,
    String? sortBy,
  }) async {
    // Validation (business logic)
    if (page < 1) {
      return Left(ValidationFailure('Page must be >= 1'));
    }
    if (pageSize < 1 || pageSize > 50) {
      return Left(ValidationFailure('Page size must be between 1 and 50'));
    }

    // Delegate to repository
    return await repository.getProducts(
      page: page,
      pageSize: pageSize,
      category: category,
      sortBy: sortBy,
    );
  }
}

/// ─────────────────────────────────────────────
/// UseCase Pattern Explained
/// ─────────────────────────────────────────────
///
/// Instead of calling the repository directly:
/// ```dart
/// final result = await repository.getProducts(...);
/// ```
///
/// We wrap it in a UseCase:
/// ```dart
/// final getProducts = GetProducts(repository);
/// final result = await getProducts(page: 1, pageSize: 20);
/// ```
///
/// Benefits:
/// 1. Validation lives in ONE place
/// 2. Business rules are explicit
/// 3. Easy to add caching, logging, analytics
/// 4. UI doesn't need to know about repositories
/// ─────────────────────────────────────────────