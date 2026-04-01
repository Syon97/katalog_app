/// ─────────────────────────────────────────────
/// PRODUCT DTO (Data Transfer Object)
///
/// This matches the exact JSON structure from our FastAPI backend.
/// It's the BRIDGE between the API world and our app's domain world.
///
/// Key concept: DTO ≠ Domain Model
/// - DTO: mirrors API response exactly, has fromJson/toJson
/// - Domain Model: app's internal representation, business logic
/// ─────────────────────────────────────────────

// ignore_for_file: dangling_library_doc_comments

class ProductDto {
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

  ProductDto({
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

  /// Deserialize JSON → ProductDto
  factory ProductDto.fromJson(Map<String, dynamic> json) {
    return ProductDto(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      originalPrice: (json['original_price'] as num?)?.toDouble() ?? 0.0,
      discountPercentage: (json['discount_percentage'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      stock: json['stock'] as int? ?? 0,
      brand: json['brand'] as String? ?? '',
      category: json['category'] as String? ?? '',
      thumbnail: json['thumbnail'] as String? ?? '',
      images: (json['images'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      inStock: json['in_stock'] as bool? ?? false,
    );
  }

  /// Serialize ProductDto → JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'original_price': originalPrice,
      'discount_percentage': discountPercentage,
      'rating': rating,
      'stock': stock,
      'brand': brand,
      'category': category,
      'thumbnail': thumbnail,
      'images': images,
      'tags': tags,
      'in_stock': inStock,
    };
  }
}

/// ─────────────────────────────────────────────
/// PRODUCT DETAIL DTO
/// Extends ProductDto with additional fields
/// ─────────────────────────────────────────────

class ProductDetailDto extends ProductDto {
  final double? weight;
  final Map<String, dynamic>? dimensions;
  final String? warrantyInformation;
  final String? shippingInformation;
  final String? returnPolicy;
  final int? minimumOrderQuantity;
  final List<ReviewDto> reviews;

  ProductDetailDto({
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

  factory ProductDetailDto.fromJson(Map<String, dynamic> json) {
    return ProductDetailDto(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      originalPrice: (json['original_price'] as num?)?.toDouble() ?? 0.0,
      discountPercentage: (json['discount_percentage'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      stock: json['stock'] as int? ?? 0,
      brand: json['brand'] as String? ?? '',
      category: json['category'] as String? ?? '',
      thumbnail: json['thumbnail'] as String? ?? '',
      images: (json['images'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      inStock: json['in_stock'] as bool? ?? false,
      weight: (json['weight'] as num?)?.toDouble(),
      dimensions: json['dimensions'] as Map<String, dynamic>?,
      warrantyInformation: json['warranty_information'] as String?,
      shippingInformation: json['shipping_information'] as String?,
      returnPolicy: json['return_policy'] as String?,
      minimumOrderQuantity: json['minimum_order_quantity'] as int?,
      reviews: (json['reviews'] as List<dynamic>?)
              ?.map((e) => ReviewDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  @override
  Map<String, dynamic> toJson() {
    final base = super.toJson();
    return {
      ...base,
      'weight': weight,
      'dimensions': dimensions,
      'warranty_information': warrantyInformation,
      'shipping_information': shippingInformation,
      'return_policy': returnPolicy,
      'minimum_order_quantity': minimumOrderQuantity,
      'reviews': reviews.map((r) => r.toJson()).toList(),
    };
  }
}

/// ─────────────────────────────────────────────
/// REVIEW DTO
/// ─────────────────────────────────────────────

class ReviewDto {
  final int rating;
  final String comment;
  final String reviewer;
  final String date;

  ReviewDto({
    required this.rating,
    required this.comment,
    required this.reviewer,
    required this.date,
  });

  factory ReviewDto.fromJson(Map<String, dynamic> json) {
    return ReviewDto(
      rating: json['rating'] as int? ?? 0,
      comment: json['comment'] as String? ?? '',
      reviewer: json['reviewer'] as String? ?? '',
      date: json['date'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rating': rating,
      'comment': comment,
      'reviewer': reviewer,
      'date': date,
    };
  }
}

/// ─────────────────────────────────────────────
/// PAGINATED RESPONSE DTO
/// Generic wrapper for paginated lists
/// ─────────────────────────────────────────────

class PaginatedResponseDto<T> {
  final List<T> items;
  final int total;
  final int page;
  final int pageSize;
  final int totalPages;
  final bool hasNext;
  final bool hasPrevious;

  PaginatedResponseDto({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.totalPages,
    required this.hasNext,
    required this.hasPrevious,
  });

  factory PaginatedResponseDto.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    return PaginatedResponseDto(
      items: (json['items'] as List<dynamic>)
          .map((e) => fromJsonT(e as Map<String, dynamic>))
          .toList(),
      total: json['total'] as int,
      page: json['page'] as int,
      pageSize: json['page_size'] as int,
      totalPages: json['total_pages'] as int,
      hasNext: json['has_next'] as bool,
      hasPrevious: json['has_previous'] as bool,
    );
  }

  Map<String, dynamic> toJson(Map<String, dynamic> Function(T) toJsonT) {
    return {
      'items': items.map((e) => toJsonT(e)).toList(),
      'total': total,
      'page': page,
      'page_size': pageSize,
      'total_pages': totalPages,
      'has_next': hasNext,
      'has_previous': hasPrevious,
    };
  }
}

/// ─────────────────────────────────────────────
/// CATEGORY DTO
/// ─────────────────────────────────────────────

class CategoryDto {
  final String slug;
  final String name;
  final int productCount;

  CategoryDto({
    required this.slug,
    required this.name,
    required this.productCount,
  });

  factory CategoryDto.fromJson(Map<String, dynamic> json) {
    return CategoryDto(
      slug: json['slug'] as String,
      name: json['name'] as String,
      productCount: json['product_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'slug': slug,
      'name': name,
      'product_count': productCount,
    };
  }
}