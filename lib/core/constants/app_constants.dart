/// ─────────────────────────────────────────────
/// KATALOG APP — Constants
/// ─────────────────────────────────────────────

// ignore_for_file: dangling_library_doc_comments

abstract class AppConstants {
  // ── API ───────────────────────────────────────
  /// FastAPI backend (Phase 3+)
  /// Make sure your FastAPI server is running on port 8000
  static const String baseUrl = 'http://localhost:8000';
  
  /// For mobile/physical device testing, replace with your computer's IP:
  /// static const String baseUrl = 'http://192.168.x.x:8000';

  static const int connectTimeout = 15000;   // ms
  static const int receiveTimeout = 15000;   // ms

  // ── Pagination ────────────────────────────────
  static const int pageSize = 20;
  static const int initialPage = 1;          // API uses 1-based pagination

  // ── Cache ─────────────────────────────────────
  static const String productCacheBox = 'products_cache';
  static const String categoryCacheBox = 'categories_cache';
  static const Duration cacheDuration = Duration(hours: 2);

  // ── UI ────────────────────────────────────────
  static const double cardBorderRadius = 16.0;
  static const double pagePadding = 16.0;
  static const double gridSpacing = 12.0;
  static const double gridAspectRatio = 0.72; // product card width/height ratio

  // ── Animation Durations ───────────────────────
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animNormal = Duration(milliseconds: 350);
  static const Duration animSlow = Duration(milliseconds: 500);
  static const Duration animSplash = Duration(milliseconds: 1800);

  // ── Hive Box Keys ─────────────────────────────
  static const int productAdapterTypeId = 0;
}

abstract class ApiEndpoints {
  // FastAPI endpoints
  static const String products = '/api/v1/products';
  static const String productDetail = '/api/v1/products';  // + /{id}
  static const String categories = '/api/v1/categories';
  static const String search = '/api/v1/products/search';
}