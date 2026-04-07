import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/usecases/get_products.dart';
import '../../domain/usecases/search_products.dart';
import 'catalog_event.dart';
import 'catalog_state.dart';

/// ─────────────────────────────────────────────
/// CATALOG BLOC — WITH SEARCH
/// ─────────────────────────────────────────────

class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  final GetProducts getProducts;
  final SearchProducts searchProducts;

  CatalogBloc({
    required this.getProducts,
    required this.searchProducts,
  }) : super(const CatalogInitial()) {
    on<LoadProducts>(_onLoadProducts);
    on<LoadMoreProducts>(_onLoadMoreProducts);
    on<RefreshProducts>(_onRefreshProducts);
    on<ChangeCategoryFilter>(_onChangeCategoryFilter);
    on<ChangeSortOrder>(_onChangeSortOrder);
    on<SearchProductsEvent>(_onSearchProducts);
    on<ClearSearch>(_onClearSearch);
  }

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

  Future<void> _onLoadMoreProducts(
    LoadMoreProducts event,
    Emitter<CatalogState> emit,
  ) async {
    final currentState = state;
    if (currentState is! CatalogLoaded) return;
    if (!currentState.hasMore) return;
    if (currentState.isLoadingMore) return;

    emit(currentState.copyWith(isLoadingMore: true));

    // If in search mode, use search pagination
    if (currentState.isSearchMode) {
      final result = await searchProducts(
        query: currentState.searchQuery!,
        page: currentState.currentPage + 1,
        pageSize: AppConstants.pageSize,
      );

      result.fold(
        (failure) => emit(currentState.copyWith(isLoadingMore: false)),
        (paginatedResult) {
          emit(CatalogLoaded(
            products: [...currentState.products, ...paginatedResult.items],
            currentPage: paginatedResult.page,
            totalPages: paginatedResult.totalPages,
            hasMore: paginatedResult.hasNext,
            searchQuery: currentState.searchQuery,
            isLoadingMore: false,
          ));
        },
      );
    } else {
      // Normal pagination
      final result = await getProducts(
        page: currentState.currentPage + 1,
        pageSize: AppConstants.pageSize,
        category: currentState.activeCategory,
        sortBy: currentState.activeSortBy,
      );

      result.fold(
        (failure) => emit(currentState.copyWith(isLoadingMore: false)),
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
  }

  Future<void> _onRefreshProducts(
    RefreshProducts event,
    Emitter<CatalogState> emit,
  ) async {
    final currentState = state;
    
    final category = currentState is CatalogLoaded ? currentState.activeCategory : null;
    final sortBy = currentState is CatalogLoaded ? currentState.activeSortBy : null;
    final searchQuery = currentState is CatalogLoaded ? currentState.searchQuery : null;

    // If in search mode, re-search
    if (searchQuery != null && searchQuery.isNotEmpty) {
      add(SearchProductsEvent(searchQuery));
      return;
    }

    // Normal refresh
    final result = await getProducts(
      page: AppConstants.initialPage,
      pageSize: AppConstants.pageSize,
      category: category,
      sortBy: sortBy,
    );

    result.fold(
      (failure) {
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

  Future<void> _onChangeCategoryFilter(
    ChangeCategoryFilter event,
    Emitter<CatalogState> emit,
  ) async {
    final currentState = state;
    final sortBy = currentState is CatalogLoaded ? currentState.activeSortBy : null;

    add(LoadProducts(category: event.category, sortBy: sortBy));
  }

  Future<void> _onChangeSortOrder(
    ChangeSortOrder event,
    Emitter<CatalogState> emit,
  ) async {
    final currentState = state;
    final category = currentState is CatalogLoaded ? currentState.activeCategory : null;

    add(LoadProducts(category: category, sortBy: event.sortBy));
  }

  /// NEW: Search products
  Future<void> _onSearchProducts(
    SearchProductsEvent event,
    Emitter<CatalogState> emit,
  ) async {
    emit(const CatalogLoading());

    final result = await searchProducts(
      query: event.query,
      page: AppConstants.initialPage,
      pageSize: AppConstants.pageSize,
    );

    result.fold(
      (failure) => emit(CatalogError(failure.message)),
      (paginatedResult) {
        if (paginatedResult.items.isEmpty) {
          emit(CatalogEmpty('No results found', event.query));
        } else {
          emit(CatalogLoaded(
            products: paginatedResult.items,
            currentPage: paginatedResult.page,
            totalPages: paginatedResult.totalPages,
            hasMore: paginatedResult.hasNext,
            searchQuery: event.query,
          ));
        }
      },
    );
  }

  /// NEW: Clear search and return to normal browsing
  void _onClearSearch(
    ClearSearch event,
    Emitter<CatalogState> emit,
  ) {
    add(const LoadProducts());
  }
}