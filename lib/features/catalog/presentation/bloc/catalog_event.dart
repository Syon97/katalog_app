import 'package:equatable/equatable.dart';

/// ─────────────────────────────────────────────
/// CATALOG EVENTS
/// User actions that trigger state changes
/// ─────────────────────────────────────────────

abstract class CatalogEvent extends Equatable {
  const CatalogEvent();

  @override
  List<Object?> get props => [];
}

/// Load initial products (first page)
class LoadProducts extends CatalogEvent {
  final String? category;
  final String? sortBy;

  const LoadProducts({this.category, this.sortBy});

  @override
  List<Object?> get props => [category, sortBy];
}

/// Load next page (infinite scroll)
class LoadMoreProducts extends CatalogEvent {
  const LoadMoreProducts();
}

/// Refresh products (pull-to-refresh)
class RefreshProducts extends CatalogEvent {
  const RefreshProducts();
}

/// Change category filter
class ChangeCategoryFilter extends CatalogEvent {
  final String? category;  // null = "All"

  const ChangeCategoryFilter(this.category);

  @override
  List<Object?> get props => [category];
}

/// Change sort order
class ChangeSortOrder extends CatalogEvent {
  final String? sortBy;  // "price_asc" | "price_desc" | "rating" | null

  const ChangeSortOrder(this.sortBy);

  @override
  List<Object?> get props => [sortBy];
}