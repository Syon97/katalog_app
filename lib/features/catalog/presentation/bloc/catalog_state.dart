import 'package:equatable/equatable.dart';
import '../../domain/models/product.dart';

/// ─────────────────────────────────────────────
/// CATALOG STATES
/// All possible UI states for the catalog screen
/// ─────────────────────────────────────────────

abstract class CatalogState extends Equatable {
  const CatalogState();

  @override
  List<Object?> get props => [];
}

/// Initial state - nothing loaded yet
class CatalogInitial extends CatalogState {
  const CatalogInitial();
}

/// Loading first page
class CatalogLoading extends CatalogState {
  const CatalogLoading();
}

/// Products loaded successfully
class CatalogLoaded extends CatalogState {
  final List<Product> products;
  final int currentPage;
  final int totalPages;
  final bool hasMore;
  final String? activeCategory;
  final String? activeSortBy;
  final bool isLoadingMore;  // true when loading next page

  const CatalogLoaded({
    required this.products,
    required this.currentPage,
    required this.totalPages,
    required this.hasMore,
    this.activeCategory,
    this.activeSortBy,
    this.isLoadingMore = false,
  });

  @override
  List<Object?> get props => [
        products,
        currentPage,
        totalPages,
        hasMore,
        activeCategory,
        activeSortBy,
        isLoadingMore,
      ];

  /// CopyWith for immutable updates
  CatalogLoaded copyWith({
    List<Product>? products,
    int? currentPage,
    int? totalPages,
    bool? hasMore,
    String? activeCategory,
    String? activeSortBy,
    bool? isLoadingMore,
  }) {
    return CatalogLoaded(
      products: products ?? this.products,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      hasMore: hasMore ?? this.hasMore,
      activeCategory: activeCategory ?? this.activeCategory,
      activeSortBy: activeSortBy ?? this.activeSortBy,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

/// Error state
class CatalogError extends CatalogState {
  final String message;

  const CatalogError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Empty state - no products found
class CatalogEmpty extends CatalogState {
  final String message;

  const CatalogEmpty([this.message = 'No products found']);

  @override
  List<Object?> get props => [message];
}