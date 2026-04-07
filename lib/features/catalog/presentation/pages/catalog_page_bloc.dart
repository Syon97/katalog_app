import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:katalog_app/features/catalog/domain/repositories/product_repository_impl.dart';
import 'package:katalog_app/features/catalog/domain/usecases/search_products.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/api_service.dart';
import '../../data/datasources/product_remote_datasource.dart';
// import '../../data/repositories/product_repository_impl.dart';
import '../pages/product_detail_page.dart';
import '../../domain/usecases/get_products.dart';
import '../bloc/catalog_bloc.dart';
import '../bloc/catalog_event.dart';
import '../bloc/catalog_state.dart';
import '../widgets/product_card.dart';

/// ─────────────────────────────────────────────
/// CATALOG PAGE — With BLoC
/// Product grid with infinite scroll + filtering
/// ─────────────────────────────────────────────

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        // Dependency injection (manual for now)
        final apiService = ApiService();
        final remoteDataSource = ProductRemoteDataSourceImpl(apiService);
        final repository = ProductRepositoryImpl(remoteDataSource);
        final getProducts = GetProducts(repository);
        final searchProducts = SearchProducts(repository);

        return CatalogBloc(
          getProducts: getProducts, 
          searchProducts: searchProducts
        )..add(const LoadProducts());  // Load products on init
      },
      child: const _CatalogView(),
    );
  }
}

class _CatalogView extends StatefulWidget {
  const _CatalogView();

  @override
  State<_CatalogView> createState() => _CatalogViewState();
}

class _CatalogViewState extends State<_CatalogView> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  
  int _selectedNavIndex = 0;
  String? _selectedCategory;

  final List<String> _categories = [
    'All',
    'Beauty',
    'Fragrances',
    'Furniture',
    'Groceries',
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<CatalogBloc>().add(const LoadMoreProducts());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);  // Trigger at 90%
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.grey100,
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<CatalogBloc>().add(const RefreshProducts());
          // Wait for refresh to complete
          await Future.delayed(const Duration(milliseconds: 500));
        },
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            _buildSliverAppBar(),
            _buildCategoryChips(),
            _buildProductGrid(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      pinned: true,
      floating: true,
      backgroundColor: AppColors.white,
      elevation: 0,
      expandedHeight: 130,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          color: AppColors.white,
          padding: const EdgeInsets.fromLTRB(16, 52, 16, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Hello, Shopper! 👋',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.grey500),
                  ).animate().fadeIn(delay: 200.ms),
                  Text(
                    'Katalog',
                    style: AppTextStyles.headlineLarge.copyWith(color: AppColors.navyDeep),
                  ).animate().fadeIn(delay: 300.ms),
                ],
              ),
              _CartBadge(count: 3),
            ],
          ),
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(58),
        child: Container(
          color: AppColors.white,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: _SearchBar(controller: _searchController),
        ),
      ),
    );
  }

  Widget _buildCategoryChips() {
    return SliverToBoxAdapter(
      child: Container(
        color: AppColors.white,
        child: Column(
          children: [
            SizedBox(
              height: 46,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  final isSelected = category == 'All'
                      ? _selectedCategory == null
                      : _selectedCategory?.toLowerCase() == category.toLowerCase();

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = category == 'All' ? null : category.toLowerCase();
                      });
                      context.read<CatalogBloc>().add(
                            ChangeCategoryFilter(_selectedCategory),
                          );
                    },
                    child: _CategoryChip(
                      label: category,
                      isSelected: isSelected,
                      index: index,
                    ),
                  );
                },
              ),
            ),
            const Divider(height: 1),
          ],
        ),
      ),
    );
  }

  Widget _buildProductGrid() {
    return BlocBuilder<CatalogBloc, CatalogState>(
      builder: (context, state) {
        if (state is CatalogLoading) {
          return const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is CatalogError) {
          return SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text(state.message, style: AppTextStyles.bodyLarge),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<CatalogBloc>().add(const LoadProducts());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        if (state is CatalogEmpty) {
          return SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.inbox_outlined, size: 64, color: AppColors.grey500),
                  const SizedBox(height: 16),
                  Text(state.message, style: AppTextStyles.bodyLarge),
                ],
              ),
            ),
          );
        }

        if (state is CatalogLoaded) {
          return SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.72,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  // Show loading indicator at bottom
                  if (index == state.products.length) {
                    return state.isLoadingMore
                        ? const Center(child: CircularProgressIndicator())
                        : const SizedBox.shrink();
                  }

                  final product = state.products[index];
                  return ProductCard(
                    product: product,
                    index: index,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => ProductDetailPage(
                            productId: product.id,
                            heroTag: 'product_${product.id}',
                          ),
                        ),
                      );
                    },
                  );
                },
                childCount: state.products.length + (state.isLoadingMore ? 1 : 0),
              ),
            ),
          );
        }

        return const SliverFillRemaining(child: SizedBox.shrink());
      },
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.grey200)),
      ),
      child: NavigationBar(
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.navyGhost,
        selectedIndex: _selectedNavIndex,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (i) => setState(() => _selectedNavIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.navyDeep),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.category_outlined),
            selectedIcon: Icon(Icons.category_rounded, color: AppColors.navyDeep),
            label: 'Categories',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline_rounded),
            selectedIcon: Icon(Icons.favorite_rounded, color: AppColors.navyDeep),
            label: 'Wishlist',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: AppColors.navyDeep),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// ── Sub-widgets ────────────────────────────────────────────────────────────

class _CartBadge extends StatelessWidget {
  final int count;
  const _CartBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.navyGhost,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.shopping_bag_outlined, color: AppColors.navyDeep, size: 22),
        ),
        if (count > 0)
          Positioned(
            top: -4,
            right: -4,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: AppColors.steelBlue,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.white, width: 1.5),
              ),
              child: Center(child: Text('$count', style: AppTextStyles.badge)),
            ),
          ),
      ],
    ).animate().fadeIn(delay: 400.ms).slideX(begin: 0.3, end: 0, delay: 400.ms, duration: 350.ms);
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  const _SearchBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: AppTextStyles.bodyMedium,
      decoration: InputDecoration(
        hintText: 'Search products...',
        hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.grey500),
        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.grey500, size: 20),
        suffixIcon: Container(
          margin: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.navyDeep,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.tune_rounded, color: AppColors.white, size: 18),
        ),
        filled: true,
        fillColor: AppColors.grey100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    ).animate().fadeIn(delay: 500.ms, duration: 400.ms);
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final int index;
  const _CategoryChip({required this.label, required this.isSelected, required this.index});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppConstants.animFast,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.navyDeep : AppColors.grey100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelMedium.copyWith(
          color: isSelected ? AppColors.white : AppColors.grey700,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: 600 + (index * 80)), duration: 300.ms);
  }
}