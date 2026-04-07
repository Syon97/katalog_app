import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/constants/app_constants.dart';
import '../dto/product_dto.dart';

/// ─────────────────────────────────────────────
/// PRODUCT LOCAL DATA SOURCE
/// Caches products in Hive (local key-value store)
/// ─────────────────────────────────────────────

abstract class ProductLocalDataSource {
  /// Get cached products for a specific page
  Future<List<ProductDto>?> getCachedProducts({
    required int page,
    String? category,
  });

  /// Cache products for a specific page
  Future<void> cacheProducts({
    required int page,
    required List<ProductDto> products,
    String? category,
  });

  /// Clear all cached products
  Future<void> clearCache();
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  late Box _box;
  bool _isInitialized = false;

  /// Initialize Hive box (call this once at app start)
  Future<void> init() async {
    if (_isInitialized) return;
    
    await Hive.initFlutter();
    _box = await Hive.openBox(AppConstants.productCacheBox);
    _isInitialized = true;
  }

  String _getCacheKey(int page, String? category) {
    return 'products_page${page}_cat${category ?? 'all'}';
  }

  @override
  Future<List<ProductDto>?> getCachedProducts({
    required int page,
    String? category,
  }) async {
    await init();
    
    final key = _getCacheKey(page, category);
    final cached = _box.get(key);
    
    if (cached == null) return null;

    // Check if cache is expired (2 hours)
    final cacheTime = _box.get('${key}_timestamp') as int?;
    if (cacheTime == null) return null;

    final now = DateTime.now().millisecondsSinceEpoch;
    final elapsed = Duration(milliseconds: now - cacheTime);

    if (elapsed > AppConstants.cacheDuration) {
      // Cache expired, remove it
      await _box.delete(key);
      await _box.delete('${key}_timestamp');
      return null;
    }

    // Cache is valid, deserialize
    try {
      final List<dynamic> jsonList = cached as List<dynamic>;
      return jsonList
          .map((json) => ProductDto.fromJson(Map<String, dynamic>.from(json)))
          .toList();
    } catch (e) {
      print('Error deserializing cache: $e');
      return null;
    }
  }

  @override
  Future<void> cacheProducts({
    required int page,
    required List<ProductDto> products,
    String? category,
  }) async {
    await init();
    
    final key = _getCacheKey(page, category);
    final jsonList = products.map((p) => p.toJson()).toList();
    
    await _box.put(key, jsonList);
    await _box.put('${key}_timestamp', DateTime.now().millisecondsSinceEpoch);
  }

  @override
  Future<void> clearCache() async {
    await init();
    await _box.clear();
  }
}