import 'package:equatable/equatable.dart';
import '../../domain/models/product.dart';

/// ─────────────────────────────────────────────
/// CATALOG STATES — WITH SEARCH
/// ─────────────────────────────────────────────

abstract class CatalogState extends Equatable {
  const CatalogState();

  @override
  List<Object?> get props => [];
}

class CatalogInitial extends CatalogState {
  const CatalogInitial();
}

class CatalogLoading extends CatalogState {
  const CatalogLoading();
}

class CatalogLoaded extends CatalogState {
  final List<Product> products;
  final int currentPage;
  final int totalPages;
  final bool hasMore;
  final String? activeCategory;
  final String? activeSortBy;
  final String? searchQuery;  // NEW: track search query
  final bool isLoadingMore;

  const CatalogLoaded({
    required this.products,
    required this.currentPage,
    required this.totalPages,
    required this.hasMore,
    this.activeCategory,
    this.activeSortBy,
    this.searchQuery,  // NEW
    this.isLoadingMore = false,
  });

  /// Is this a search result?
  bool get isSearchMode => searchQuery != null && searchQuery!.isNotEmpty;

  @override
  List<Object?> get props => [
        products,
        currentPage,
        totalPages,
        hasMore,
        activeCategory,
        activeSortBy,
        searchQuery,
        isLoadingMore,
      ];

  CatalogLoaded copyWith({
    List<Product>? products,
    int? currentPage,
    int? totalPages,
    bool? hasMore,
    String? activeCategory,
    String? activeSortBy,
    String? searchQuery,
    bool? isLoadingMore,
    bool clearSearch = false,  // Flag to clear search
  }) {
    return CatalogLoaded(
      products: products ?? this.products,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      hasMore: hasMore ?? this.hasMore,
      activeCategory: activeCategory ?? this.activeCategory,
      activeSortBy: activeSortBy ?? this.activeSortBy,
      searchQuery: clearSearch ? null : (searchQuery ?? this.searchQuery),
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class CatalogError extends CatalogState {
  final String message;

  const CatalogError(this.message);

  @override
  List<Object?> get props => [message];
}

class CatalogEmpty extends CatalogState {
  final String message;
  final String? searchQuery;  // NEW: track what was searched

  const CatalogEmpty([this.message = 'No products found', this.searchQuery]);

  @override
  List<Object?> get props => [message, searchQuery];
}