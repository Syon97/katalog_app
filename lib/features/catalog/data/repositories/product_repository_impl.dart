import 'package:dartz/dartz.dart';
import '../../../../core/utils/failures.dart';
import '../../domain/models/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_datasource.dart';
import '../datasources/product_local_datasource.dart';
import '../dto/product_dto.dart';

/// ─────────────────────────────────────────────
/// PRODUCT REPOSITORY IMPLEMENTATION — WITH CACHE
/// 
/// Cache strategy:
/// 1. Check local cache first
/// 2. If cache hit → return cached data
/// 3. If cache miss → fetch from API
/// 4. Save API response to cache
/// 5. Return data
/// ─────────────────────────────────────────────

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;
  final ProductLocalDataSource localDataSource;

  ProductRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, PaginatedResult<Product>>> getProducts({
    required int page,
    required int pageSize,
    String? category,
    String? sortBy,
  }) async {
    try {
      // 1. Try cache first (only for first page, no sorting)
      if (page == 1 && sortBy == null) {
        final cachedDtos = await localDataSource.getCachedProducts(
          page: page,
          category: category,
        );

        if (cachedDtos != null && cachedDtos.isNotEmpty) {
          print('📦 Cache hit! Returning ${cachedDtos.length} products from cache');
          
          // Return cached data (we don't have pagination metadata in cache, so estimate)
          final products = cachedDtos.map(_mapProductDtoToModel).toList();
          return Right(PaginatedResult<Product>(
            items: products,
            total: cachedDtos.length,
            page: page,
            pageSize: pageSize,
            totalPages: 1,
            hasNext: false,
            hasPrevious: false,
          ));
        }
      }

      // 2. Cache miss or non-cacheable request → fetch from API
      print('🌐 Cache miss, fetching from API...');
      final dto = await remoteDataSource.getProducts(
        page: page,
        pageSize: pageSize,
        category: category,
        sortBy: sortBy,
      );

      // 3. Cache the result (only first page, no sorting)
      if (page == 1 && sortBy == null) {
        await localDataSource.cacheProducts(
          page: page,
          products: dto.items,
          category: category,
        );
        print('💾 Cached ${dto.items.length} products');
      }

      // 4. Convert DTO → Domain Model
      final result = PaginatedResult<Product>(
        items: dto.items.map(_mapProductDtoToModel).toList(),
        total: dto.total,
        page: dto.page,
        pageSize: dto.pageSize,
        totalPages: dto.totalPages,
        hasNext: dto.hasNext,
        hasPrevious: dto.hasPrevious,
      );

      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on TimeoutException catch (e) {
      return Left(TimeoutFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, ProductDetail>> getProductById(int id) async {
    try {
      final dto = await remoteDataSource.getProductById(id);
      final model = _mapProductDetailDtoToModel(dto);
      return Right(model);
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on TimeoutException catch (e) {
      return Left(TimeoutFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, PaginatedResult<Product>>> searchProducts({
    required String query,
    required int page,
    required int pageSize,
  }) async {
    try {
      final dto = await remoteDataSource.searchProducts(
        query: query,
        page: page,
        pageSize: pageSize,
      );

      final result = PaginatedResult<Product>(
        items: dto.items.map(_mapProductDtoToModel).toList(),
        total: dto.total,
        page: dto.page,
        pageSize: dto.pageSize,
        totalPages: dto.totalPages,
        hasNext: dto.hasNext,
        hasPrevious: dto.hasPrevious,
      );

      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on TimeoutException catch (e) {
      return Left(TimeoutFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Category>>> getCategories() async {
    try {
      final dtos = await remoteDataSource.getCategories();
      final categories = dtos.map(_mapCategoryDtoToModel).toList();
      return Right(categories);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on TimeoutException catch (e) {
      return Left(TimeoutFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Unexpected error: $e'));
    }
  }

  // ── Mappers: DTO → Domain Model ───────────────

  Product _mapProductDtoToModel(ProductDto dto) {
    return Product(
      id: dto.id,
      name: dto.name,
      description: dto.description,
      price: dto.price,
      originalPrice: dto.originalPrice,
      discountPercentage: dto.discountPercentage,
      rating: dto.rating,
      stock: dto.stock,
      brand: dto.brand,
      category: dto.category,
      thumbnail: dto.thumbnail,
      images: List.unmodifiable(dto.images),
      tags: List.unmodifiable(dto.tags),
      inStock: dto.inStock,
    );
  }

  ProductDetail _mapProductDetailDtoToModel(ProductDetailDto dto) {
    return ProductDetail(
      id: dto.id,
      name: dto.name,
      description: dto.description,
      price: dto.price,
      originalPrice: dto.originalPrice,
      discountPercentage: dto.discountPercentage,
      rating: dto.rating,
      stock: dto.stock,
      brand: dto.brand,
      category: dto.category,
      thumbnail: dto.thumbnail,
      images: List.unmodifiable(dto.images),
      tags: List.unmodifiable(dto.tags),
      inStock: dto.inStock,
      weight: dto.weight,
      dimensions: dto.dimensions != null
          ? ProductDimensions(
              width: dto.dimensions!['width']?.toDouble() ?? 0.0,
              height: dto.dimensions!['height']?.toDouble() ?? 0.0,
              depth: dto.dimensions!['depth']?.toDouble() ?? 0.0,
            )
          : null,
      warrantyInformation: dto.warrantyInformation,
      shippingInformation: dto.shippingInformation,
      returnPolicy: dto.returnPolicy,
      minimumOrderQuantity: dto.minimumOrderQuantity,
      reviews: dto.reviews.map(_mapReviewDtoToModel).toList(),
    );
  }

  Review _mapReviewDtoToModel(ReviewDto dto) {
    return Review(
      rating: dto.rating,
      comment: dto.comment,
      reviewer: dto.reviewer,
      date: DateTime.tryParse(dto.date) ?? DateTime.now(),
    );
  }

  Category _mapCategoryDtoToModel(CategoryDto dto) {
    return Category(
      slug: dto.slug,
      name: dto.name,
      productCount: dto.productCount,
    );
  }
}