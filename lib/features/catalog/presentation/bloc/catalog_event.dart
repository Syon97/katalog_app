import 'package:equatable/equatable.dart';

/// ─────────────────────────────────────────────
/// CATALOG EVENTS — WITH SEARCH
/// ─────────────────────────────────────────────

abstract class CatalogEvent extends Equatable {
  const CatalogEvent();

  @override
  List<Object?> get props => [];
}

class LoadProducts extends CatalogEvent {
  final String? category;
  final String? sortBy;

  const LoadProducts({this.category, this.sortBy});

  @override
  List<Object?> get props => [category, sortBy];
}

class LoadMoreProducts extends CatalogEvent {
  const LoadMoreProducts();
}

class RefreshProducts extends CatalogEvent {
  const RefreshProducts();
}

class ChangeCategoryFilter extends CatalogEvent {
  final String? category;

  const ChangeCategoryFilter(this.category);

  @override
  List<Object?> get props => [category];
}

class ChangeSortOrder extends CatalogEvent {
  final String? sortBy;

  const ChangeSortOrder(this.sortBy);

  @override
  List<Object?> get props => [sortBy];
}

/// NEW: Search event
// class SearchProducts extends CatalogEvent {
//   final String query;

//   const SearchProducts(this.query);

//   @override
//   List<Object?> get props => [query];
// }

class SearchProductsEvent extends CatalogEvent {
  final String query;

  const SearchProductsEvent(this.query);

  @override
  List<Object?> get props => [query];
}

/// NEW: Clear search
class ClearSearch extends CatalogEvent {
  const ClearSearch();
}