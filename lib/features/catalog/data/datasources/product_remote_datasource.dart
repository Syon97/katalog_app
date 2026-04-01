import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/api_service.dart';
import '../dto/product_dto.dart';

/// ─────────────────────────────────────────────
/// PRODUCT REMOTE DATA SOURCE
///
/// Responsible for making HTTP requests to our FastAPI backend.
/// Returns DTOs (not domain models — that mapping happens in the repo).
/// ─────────────────────────────────────────────

abstract class ProductRemoteDataSource {
  /// GET /api/v1/products
  Future<PaginatedResponseDto<ProductDto>> getProducts({
    required int page,
    required int pageSize,
    String? category,
    String? sortBy,
  });

  /// GET /api/v1/products/{id}
  Future<ProductDetailDto> getProductById(int id);

  /// GET /api/v1/products/search
  Future<PaginatedResponseDto<ProductDto>> searchProducts({
    required String query,
    required int page,
    required int pageSize,
  });

  /// GET /api/v1/categories
  Future<List<CategoryDto>> getCategories();
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final ApiService apiService;

  ProductRemoteDataSourceImpl(this.apiService);

  @override
  Future<PaginatedResponseDto<ProductDto>> getProducts({
    required int page,
    required int pageSize,
    String? category,
    String? sortBy,
  }) async {
    try {
      final queryParams = {
        'page': page,
        'page_size': pageSize,
        if (category != null) 'category': category,
        if (sortBy != null) 'sort_by': sortBy,
      };

      final response = await apiService.get(
        ApiEndpoints.products,
        queryParameters: queryParams,
      );

      return PaginatedResponseDto.fromJson(
        response.data as Map<String, dynamic>,
        (json) => ProductDto.fromJson(json),
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<ProductDetailDto> getProductById(int id) async {
    try {
      final response = await apiService.get('${ApiEndpoints.productDetail}/$id');
      return ProductDetailDto.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<PaginatedResponseDto<ProductDto>> searchProducts({
    required String query,
    required int page,
    required int pageSize,
  }) async {
    try {
      final response = await apiService.get(
        ApiEndpoints.search,
        queryParameters: {
          'q': query,
          'page': page,
          'page_size': pageSize,
        },
      );

      return PaginatedResponseDto.fromJson(
        response.data as Map<String, dynamic>,
        (json) => ProductDto.fromJson(json),
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  @override
  Future<List<CategoryDto>> getCategories() async {
    try {
      final response = await apiService.get(ApiEndpoints.categories);
      final List<dynamic> data = response.data as List<dynamic>;
      return data.map((json) => CategoryDto.fromJson(json as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Helper: Convert DioException → our custom exceptions
  Exception _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return TimeoutException('Request timed out. Please try again.');

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 404) {
          return NotFoundException('Resource not found');
        } else if (statusCode == 500) {
          return ServerException('Server error occurred');
        }
        return ServerException('Server error: $statusCode');

      case DioExceptionType.connectionError:
        return NetworkException('No internet connection');

      case DioExceptionType.cancel:
        return NetworkException('Request cancelled');

      default:
        return NetworkException('Network error: ${error.message}');
    }
  }
}

/// Custom exceptions for the data layer
class ServerException implements Exception {
  final String message;
  ServerException(this.message);
  @override
  String toString() => message;
}

class NetworkException implements Exception {
  final String message;
  NetworkException(this.message);
  @override
  String toString() => message;
}

class TimeoutException implements Exception {
  final String message;
  TimeoutException(this.message);
  @override
  String toString() => message;
}

class NotFoundException implements Exception {
  final String message;
  NotFoundException(this.message);
  @override
  String toString() => message;
}