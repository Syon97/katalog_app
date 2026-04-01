import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:katalog_app/features/catalog/domain/repositories/product_repository_impl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/api_service.dart';
import '../../data/datasources/product_remote_datasource.dart';
// import '../../data/repositories/product_repository_impl.dart';
import '../../domain/usecases/get_product_detail.dart';
import '../../domain/models/product.dart';
import '../bloc/product_detail_bloc.dart';
import '../bloc/product_detail_event.dart';
import '../bloc/product_detail_state.dart';

/// ─────────────────────────────────────────────
/// PRODUCT DETAIL PAGE
/// Full product details with hero animation
/// ─────────────────────────────────────────────

class ProductDetailPage extends StatelessWidget {
  final int productId;
  final String? heroTag;  // For hero animation

  const ProductDetailPage({
    super.key,
    required this.productId,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final apiService = ApiService();
        final remoteDataSource = ProductRemoteDataSourceImpl(apiService);
        final repository = ProductRepositoryImpl(remoteDataSource);
        final getProductDetail = GetProductDetail(repository);

        return ProductDetailBloc(getProductDetail: getProductDetail)
          ..add(LoadProductDetail(productId));
      },
      child: const _ProductDetailView(),
    );
  }
}

class _ProductDetailView extends StatelessWidget {
  const _ProductDetailView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.grey100,
      body: BlocBuilder<ProductDetailBloc, ProductDetailState>(
        builder: (context, state) {
          if (state is ProductDetailLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ProductDetailError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text(state.message, style: AppTextStyles.bodyLarge),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            );
          }

          if (state is ProductDetailLoaded) {
            return _ProductDetailContent(state: state);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _ProductDetailContent extends StatelessWidget {
  final ProductDetailLoaded state;

  const _ProductDetailContent({required this.state});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        _buildAppBar(context),
        _buildImageGallery(context),
        _buildProductInfo(context),
        _buildDescription(context),
        _buildSpecs(context),
        _buildReviews(context),
        const SliverToBoxAdapter(child: SizedBox(height: 100)), // Space for bottom button
      ],
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      backgroundColor: AppColors.white,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
              ),
            ],
          ),
          child: const Icon(Icons.arrow_back, size: 20),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Icon(
              state.isFavorite ? Icons.favorite : Icons.favorite_border,
              size: 20,
              color: state.isFavorite ? AppColors.error : AppColors.grey700,
            ),
          ),
          onPressed: () {
            context.read<ProductDetailBloc>().add(const ToggleFavorite());
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildImageGallery(BuildContext context) {
    return SliverToBoxAdapter(
      child: Column(
        children: [
          // Main image with hero animation
          Hero(
            tag: 'product_${state.product.id}',
            child: Container(
              height: 350,
              width: double.infinity,
              color: AppColors.white,
              child: CachedNetworkImage(
                imageUrl: state.selectedImage,
                fit: BoxFit.contain,
                placeholder: (context, url) => const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
            ),
          ).animate().fadeIn(duration: 300.ms),

          // Image thumbnails
          if (state.product.images.length > 1)
            Container(
              height: 80,
              color: AppColors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: state.product.images.length,
                itemBuilder: (context, index) {
                  final isSelected = index == state.selectedImageIndex;
                  return GestureDetector(
                    onTap: () {
                      context.read<ProductDetailBloc>().add(ChangeSelectedImage(index));
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 60,
                      height: 60,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: isSelected ? AppColors.navyDeep : AppColors.grey300,
                          width: isSelected ? 2 : 1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: CachedNetworkImage(
                          imageUrl: state.product.images[index],
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ).animate().slideX(begin: 0.2, duration: 400.ms, delay: 200.ms),
        ],
      ),
    );
  }

  Widget _buildProductInfo(BuildContext context) {
    return SliverToBoxAdapter(
      child: Container(
        color: AppColors.white,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Brand
            Text(
              state.product.brand,
              style: AppTextStyles.labelLarge.copyWith(color: AppColors.steelBlue),
            ).animate().fadeIn(delay: 100.ms),

            const SizedBox(height: 8),

            // Product name
            Text(
              state.product.name,
              style: AppTextStyles.displayMedium,
            ).animate().fadeIn(delay: 150.ms),

            const SizedBox(height: 12),

            // Rating and stock
            Row(
              children: [
                _buildRatingStars(),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStockColor().withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    state.product.stockStatus.displayText,
                    style: AppTextStyles.labelSmall.copyWith(
                      color: _getStockColor(),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ).animate().fadeIn(delay: 200.ms),

            const SizedBox(height: 16),

            // Price
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${state.product.price.toStringAsFixed(2)}',
                  style: AppTextStyles.priceHero,
                ),
                if (state.product.isOnSale) ...[
                  const SizedBox(width: 12),
                  Text(
                    '\$${state.product.originalPrice.toStringAsFixed(2)}',
                    style: AppTextStyles.priceStrikethrough.copyWith(fontSize: 16),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.steelBlue,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${state.product.discountPercentage.toStringAsFixed(0)}% OFF',
                      style: AppTextStyles.badge.copyWith(fontSize: 11),
                    ),
                  ),
                ],
              ],
            ).animate().fadeIn(delay: 250.ms).slideX(begin: -0.1, duration: 400.ms),
          ],
        ),
      ),
    );
  }

  Widget _buildDescription(BuildContext context) {
    return SliverToBoxAdapter(
      child: Container(
        margin: const EdgeInsets.only(top: 8),
        color: AppColors.white,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Description', style: AppTextStyles.headlineSmall),
            const SizedBox(height: 12),
            Text(
              state.product.description,
              style: AppTextStyles.bodyLarge,
            ),
          ],
        ),
      ).animate().fadeIn(delay: 300.ms),
    );
  }

  Widget _buildSpecs(BuildContext context) {
    final specs = <String, String>{
      if (state.product.weight != null) 
        'Weight': '${state.product.weight} g',
      if (state.product.dimensions != null) ...{
        'Dimensions': '${state.product.dimensions!.width} × ${state.product.dimensions!.height} × ${state.product.dimensions!.depth} cm',
      },
      if (state.product.warrantyInformation != null)
        'Warranty': state.product.warrantyInformation!,
      if (state.product.shippingInformation != null)
        'Shipping': state.product.shippingInformation!,
      if (state.product.returnPolicy != null)
        'Return Policy': state.product.returnPolicy!,
    };

    if (specs.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

    return SliverToBoxAdapter(
      child: Container(
        margin: const EdgeInsets.only(top: 8),
        color: AppColors.white,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Specifications', style: AppTextStyles.headlineSmall),
            const SizedBox(height: 12),
            ...specs.entries.map((entry) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 120,
                    child: Text(
                      entry.key,
                      style: AppTextStyles.labelLarge.copyWith(color: AppColors.grey500),
                    ),
                  ),
                  Expanded(
                    child: Text(entry.value, style: AppTextStyles.bodyMedium),
                  ),
                ],
              ),
            )),
          ],
        ),
      ).animate().fadeIn(delay: 350.ms),
    );
  }

  Widget _buildReviews(BuildContext context) {
    if (state.product.reviews.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverToBoxAdapter(
      child: Container(
        margin: const EdgeInsets.only(top: 8),
        color: AppColors.white,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Reviews', style: AppTextStyles.headlineSmall),
                Text(
                  '${state.product.reviews.length} reviews',
                  style: AppTextStyles.labelMedium.copyWith(color: AppColors.grey500),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...state.product.reviews.take(3).map((review) => _buildReviewCard(review)),
          ],
        ),
      ).animate().fadeIn(delay: 400.ms),
    );
  }

  Widget _buildReviewCard(Review review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.grey100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.navyGhost,
                child: Text(
                  review.reviewer[0].toUpperCase(),
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.navyDeep,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.reviewer, style: AppTextStyles.labelLarge),
                    Row(
                      children: List.generate(
                        5,
                        (index) => Icon(
                          index < review.rating ? Icons.star : Icons.star_border,
                          size: 14,
                          color: const Color(0xFFFFA726),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(review.comment, style: AppTextStyles.bodyMedium),
        ],
      ),
    );
  }

  Widget _buildRatingStars() {
    return Row(
      children: [
        ...List.generate(
          state.product.fullStars,
          (index) => const Icon(Icons.star, size: 18, color: Color(0xFFFFA726)),
        ),
        if (state.product.hasHalfStar)
          const Icon(Icons.star_half, size: 18, color: Color(0xFFFFA726)),
        ...List.generate(
          5 - state.product.fullStars - (state.product.hasHalfStar ? 1 : 0),
          (index) => const Icon(Icons.star_border, size: 18, color: Color(0xFFFFA726)),
        ),
        const SizedBox(width: 4),
        Text(
          state.product.rating.toStringAsFixed(1),
          style: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Color _getStockColor() {
    switch (state.product.stockStatus) {
      case StockStatus.inStock:
        return AppColors.success;
      case StockStatus.lowStock:
        return AppColors.warning;
      case StockStatus.outOfStock:
        return AppColors.error;
    }
  }
}

/// Floating Add to Cart Button
class AddToCartButton extends StatelessWidget {
  const AddToCartButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Added to cart!')),
            );
          },
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 56),
          ),
          child: const Text('Add to Cart'),
        ),
      ),
    );
  }
}