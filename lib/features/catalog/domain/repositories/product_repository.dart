// ignore_for_file: unintended_html_in_doc_comment

import 'package:dartz/dartz.dart';
import '../../../../core/utils/failures.dart';
import '../models/product.dart';

/// ─────────────────────────────────────────────
/// PRODUCT REPOSITORY — Abstract Interface
///
/// This is a CONTRACT, not an implementation.
/// The domain layer defines WHAT it needs.
/// The data layer implements HOW to get it.
///
/// Uses Either<Failure, Success> for error handling:
///   - Left(Failure)  = something went wrong
///   - Right(Success) = operation succeeded
///
/// Why Either? Because exceptions break the control flow.
/// With Either, errors are just another return value.
/// ─────────────────────────────────────────────

abstract class ProductRepository {
  /// Get paginated list of products
  Future<Either<Failure, PaginatedResult<Product>>> getProducts({
    required int page,
    required int pageSize,
    String? category,
    String? sortBy,
  });

  /// Get single product with full details
  Future<Either<Failure, ProductDetail>> getProductById(int id);

  /// Search products by query
  Future<Either<Failure, PaginatedResult<Product>>> searchProducts({
    required String query,
    required int page,
    required int pageSize,
  });

  /// Get all categories
  Future<Either<Failure, List<Category>>> getCategories();
}

/// ─────────────────────────────────────────────
/// Why Either<Failure, Success>?
/// ─────────────────────────────────────────────
///
/// Traditional approach (exceptions):
/// ```dart
/// try {
///   final products = await repo.getProducts();
///   // use products
/// } catch (e) {
///   // handle error
/// }
/// ```
///
/// Either approach (functional):
/// ```dart
/// final result = await repo.getProducts();
/// result.fold(
///   (failure) => print('Error: $failure'),
///   (products) => print('Success: $products'),
/// );
/// ```
///
/// Benefits:
/// 1. Errors are explicit in the type signature
/// 2. Compiler forces you to handle both cases
/// 3. No hidden control flow (exceptions can jump anywhere)
/// 4. Easier to test (just check Left vs Right)
/// ─────────────────────────────────────────────