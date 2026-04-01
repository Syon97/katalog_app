import 'package:equatable/equatable.dart';

/// ─────────────────────────────────────────────
/// PRODUCT — Domain Model
///
/// This is the app's internal representation of a product.
/// It's completely independent of the API structure.
///
/// Key differences from ProductDto:
/// - Uses Equatable for value equality (great for BLoC)
/// - Computed properties (discountAmount, isOnSale)
/// - Cleaner field names optimized for UI
/// - No JSON serialization (domain is pure Dart)
/// ─────────────────────────────────────────────

class Product extends Equatable {
  final int id;
  final String name;
  final String description;
  final double price;
  final double originalPrice;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String brand;
  final String category;
  final String thumbnail;
  final List<String> images;
  final List<String> tags;
  final bool inStock;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.originalPrice,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.brand,
    required this.category,
    required this.thumbnail,
    required this.images,
    required this.tags,
    required this.inStock,
  });

  // ── Computed Properties ───────────────────────

  /// How much you save in dollars
  double get discountAmount => originalPrice - price;

  /// Is this product on sale?
  bool get isOnSale => discountPercentage > 0;

  /// Stock status as enum
  StockStatus get stockStatus {
    if (stock == 0) return StockStatus.outOfStock;
    if (stock < 10) return StockStatus.lowStock;
    return StockStatus.inStock;
  }

  /// Rating as stars (for UI display)
  int get fullStars => rating.floor();
  bool get hasHalfStar => (rating - fullStars) >= 0.5;

  /// Primary image (first in array, or thumbnail as fallback)
  String get primaryImage => images.isNotEmpty ? images.first : thumbnail;

  // ── Equatable (for BLoC state comparison) ─────

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        price,
        originalPrice,
        discountPercentage,
        rating,
        stock,
        brand,
        category,
        thumbnail,
        images,
        tags,
        inStock,
      ];

  // ── CopyWith (immutable updates) ──────────────

  Product copyWith({
    int? id,
    String? name,
    String? description,
    double? price,
    double? originalPrice,
    double? discountPercentage,
    double? rating,
    int? stock,
    String? brand,
    String? category,
    String? thumbnail,
    List<String>? images,
    List<String>? tags,
    bool? inStock,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      rating: rating ?? this.rating,
      stock: stock ?? this.stock,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      thumbnail: thumbnail ?? this.thumbnail,
      images: images ?? this.images,
      tags: tags ?? this.tags,
      inStock: inStock ?? this.inStock,
    );
  }
}

/// ─────────────────────────────────────────────
/// PRODUCT DETAIL — Extended Domain Model
/// ─────────────────────────────────────────────

class ProductDetail extends Product {
  final double? weight;
  final ProductDimensions? dimensions;
  final String? warrantyInformation;
  final String? shippingInformation;
  final String? returnPolicy;
  final int? minimumOrderQuantity;
  final List<Review> reviews;

  const ProductDetail({
    required super.id,
    required super.name,
    required super.description,
    required super.price,
    required super.originalPrice,
    required super.discountPercentage,
    required super.rating,
    required super.stock,
    required super.brand,
    required super.category,
    required super.thumbnail,
    required super.images,
    required super.tags,
    required super.inStock,
    this.weight,
    this.dimensions,
    this.warrantyInformation,
    this.shippingInformation,
    this.returnPolicy,
    this.minimumOrderQuantity,
    this.reviews = const [],
  });

  // ── Computed Properties ───────────────────────

  /// Average rating from reviews (may differ from product.rating)
  double get averageReviewRating {
    if (reviews.isEmpty) return rating;
    final sum = reviews.fold(0, (acc, r) => acc + r.rating);
    return sum / reviews.length;
  }

  /// Review count by star rating
  Map<int, int> get reviewsByRating {
    final map = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    for (var review in reviews) {
      map[review.rating] = (map[review.rating] ?? 0) + 1;
    }
    return map;
  }

  @override
  List<Object?> get props => [
        ...super.props,
        weight,
        dimensions,
        warrantyInformation,
        shippingInformation,
        returnPolicy,
        minimumOrderQuantity,
        reviews,
      ];
}

/// ─────────────────────────────────────────────
/// REVIEW — Domain Model
/// ─────────────────────────────────────────────

class Review extends Equatable {
  final int rating;
  final String comment;
  final String reviewer;
  final DateTime date;

  const Review({
    required this.rating,
    required this.comment,
    required this.reviewer,
    required this.date,
  });

  @override
  List<Object?> get props => [rating, comment, reviewer, date];
}

/// ─────────────────────────────────────────────
/// PRODUCT DIMENSIONS — Value Object
/// ─────────────────────────────────────────────

class ProductDimensions extends Equatable {
  final double width;
  final double height;
  final double depth;

  const ProductDimensions({
    required this.width,
    required this.height,
    required this.depth,
  });

  /// Total volume in cubic cm
  double get volume => width * height * depth;

  @override
  List<Object?> get props => [width, height, depth];
}

/// ─────────────────────────────────────────────
/// STOCK STATUS — Enum
/// ─────────────────────────────────────────────

enum StockStatus {
  inStock,
  lowStock,
  outOfStock;

  String get displayText {
    switch (this) {
      case StockStatus.inStock:
        return 'In Stock';
      case StockStatus.lowStock:
        return 'Low Stock';
      case StockStatus.outOfStock:
        return 'Out of Stock';
    }
  }
}

/// ─────────────────────────────────────────────
/// CATEGORY — Domain Model
/// ─────────────────────────────────────────────

class Category extends Equatable {
  final String slug;
  final String name;
  final int productCount;

  const Category({
    required this.slug,
    required this.name,
    required this.productCount,
  });

  @override
  List<Object?> get props => [slug, name, productCount];
}

/// ─────────────────────────────────────────────
/// PAGINATED RESULT — Domain Model
/// ─────────────────────────────────────────────

class PaginatedResult<T> extends Equatable {
  final List<T> items;
  final int total;
  final int page;
  final int pageSize;
  final int totalPages;
  final bool hasNext;
  final bool hasPrevious;

  const PaginatedResult({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.totalPages,
    required this.hasNext,
    required this.hasPrevious,
  });

  /// Is this the first page?
  bool get isFirstPage => page == 1;

  /// Is this the last page?
  bool get isLastPage => !hasNext;

  /// Range display (e.g., "1-20 of 194")
  String get rangeDisplay {
    final start = ((page - 1) * pageSize) + 1;
    final end = (start + items.length - 1).clamp(start, total);
    return '$start-$end of $total';
  }

  @override
  List<Object?> get props => [items, total, page, pageSize, totalPages, hasNext, hasPrevious];
}