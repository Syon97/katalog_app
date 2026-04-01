import 'package:dartz/dartz.dart';
import '../../../../core/utils/failures.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';

/// ─────────────────────────────────────────────
/// GET CATEGORIES — UseCase
/// ─────────────────────────────────────────────

class GetCategories {
  final ProductRepository repository;

  GetCategories(this.repository);

  Future<Either<Failure, List<Category>>> call() async {
    return await repository.getCategories();
  }
}