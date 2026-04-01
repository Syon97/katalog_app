import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/usecases/get_products.dart';
import 'catalog_event.dart';
import 'catalog_state.dart';

/// ─────────────────────────────────────────────
/// CATALOG BLOC
/// Manages the state of the product catalog
/// ─────────────────────────────────────────────

class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  final GetProducts getProducts;

  CatalogBloc({required this.getProducts}) : super(const CatalogInitial()) {
    on<LoadProducts>(_onLoadProducts);
    on<LoadMoreProducts>(_onLoadMoreProducts);
    on<RefreshProducts>(_onRefreshProducts);
    on<ChangeCategoryFilter>(_onChangeCategoryFilter);
    on<ChangeSortOrder>(_onChangeSortOrder);
  }

  /// Load initial products (first page)
  Future<void> _onLoadProducts(
    LoadProducts event,
    Emitter<CatalogState> emit,
  ) async {
    emit(const CatalogLoading());

    final result = await getProducts(
      page: AppConstants.initialPage,
      pageSize: AppConstants.pageSize,
      category: event.category,
      sortBy: event.sortBy,
    );

    result.fold(
      (failure) => emit(CatalogError(failure.message)),
      (paginatedResult) {
        if (paginatedResult.items.isEmpty) {
          emit(const CatalogEmpty('No products found'));
        } else {
          emit(CatalogLoaded(
            products: paginatedResult.items,
            currentPage: paginatedResult.page,
            totalPages: paginatedResult.totalPages,
            hasMore: paginatedResult.hasNext,
            activeCategory: event.category,
            activeSortBy: event.sortBy,
          ));
        }
      },
    );
  }

  /// Load next page (infinite scroll)
  Future<void> _onLoadMoreProducts(
    LoadMoreProducts event,
    Emitter<CatalogState> emit,
  ) async {
    final currentState = state;
    if (currentState is! CatalogLoaded) return;
    if (!currentState.hasMore) return;
    if (currentState.isLoadingMore) return;  // Prevent double-loading

    // Show loading indicator at bottom
    emit(currentState.copyWith(isLoadingMore: true));

    final result = await getProducts(
      page: currentState.currentPage + 1,
      pageSize: AppConstants.pageSize,
      category: currentState.activeCategory,
      sortBy: currentState.activeSortBy,
    );

    result.fold(
      (failure) {
        // Keep current products, just hide loading indicator
        emit(currentState.copyWith(isLoadingMore: false));
        // Optionally show a snackbar error here
      },
      (paginatedResult) {
        emit(CatalogLoaded(
          products: [...currentState.products, ...paginatedResult.items],
          currentPage: paginatedResult.page,
          totalPages: paginatedResult.totalPages,
          hasMore: paginatedResult.hasNext,
          activeCategory: currentState.activeCategory,
          activeSortBy: currentState.activeSortBy,
          isLoadingMore: false,
        ));
      },
    );
  }

  /// Refresh products (pull-to-refresh)
  Future<void> _onRefreshProducts(
    RefreshProducts event,
    Emitter<CatalogState> emit,
  ) async {
    final currentState = state;
    
    // Keep current state while refreshing (no loading spinner)
    final category = currentState is CatalogLoaded ? currentState.activeCategory : null;
    final sortBy = currentState is CatalogLoaded ? currentState.activeSortBy : null;

    final result = await getProducts(
      page: AppConstants.initialPage,
      pageSize: AppConstants.pageSize,
      category: category,
      sortBy: sortBy,
    );

    result.fold(
      (failure) {
        // On refresh error, keep showing current products
        if (currentState is CatalogLoaded) {
          emit(currentState);
        } else {
          emit(CatalogError(failure.message));
        }
      },
      (paginatedResult) {
        emit(CatalogLoaded(
          products: paginatedResult.items,
          currentPage: paginatedResult.page,
          totalPages: paginatedResult.totalPages,
          hasMore: paginatedResult.hasNext,
          activeCategory: category,
          activeSortBy: sortBy,
        ));
      },
    );
  }

  /// Change category filter
  Future<void> _onChangeCategoryFilter(
    ChangeCategoryFilter event,
    Emitter<CatalogState> emit,
  ) async {
    final currentState = state;
    final sortBy = currentState is CatalogLoaded ? currentState.activeSortBy : null;

    // Reload with new category
    add(LoadProducts(category: event.category, sortBy: sortBy));
  }

  /// Change sort order
  Future<void> _onChangeSortOrder(
    ChangeSortOrder event,
    Emitter<CatalogState> emit,
  ) async {
    final currentState = state;
    final category = currentState is CatalogLoaded ? currentState.activeCategory : null;

    // Reload with new sort order
    add(LoadProducts(category: category, sortBy: event.sortBy));
  }
}