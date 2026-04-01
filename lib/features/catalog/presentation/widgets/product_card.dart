import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/models/product.dart';

/// ─────────────────────────────────────────────
/// PRODUCT CARD — WITH HERO ANIMATION
/// Grid item showing a single product
/// ─────────────────────────────────────────────

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final int index;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.index = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
          border: Border.all(color: AppColors.grey200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Product Image with Hero ───────────
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  _buildImage(),
                  _buildDiscountBadge(),
                  _buildFavoriteButton(),
                ],
              ),
            ),

            // ── Product Info ──────────────────────
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBrand(),
                    const SizedBox(height: 4),
                    _buildName(),
                    const Spacer(),
                    _buildRating(),
                    const SizedBox(height: 6),
                    _buildPrice(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: 50 * index), duration: 300.ms)
        .slideY(
          begin: 0.1,
          end: 0,
          delay: Duration(milliseconds: 50 * index),
          duration: 300.ms,
          curve: Curves.easeOutCubic,
        );
  }

  Widget _buildImage() {
    return Hero(
      tag: 'product_${product.id}',
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppConstants.cardBorderRadius),
        ),
        child: CachedNetworkImage(
          imageUrl: product.thumbnail,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            color: AppColors.grey100,
            child: const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
          errorWidget: (context, url, error) => Container(
            color: AppColors.grey100,
            child: const Icon(Icons.image_not_supported, color: AppColors.grey500),
          ),
        ),
      ),
    );
  }

  Widget _buildDiscountBadge() {
    if (!product.isOnSale) return const SizedBox.shrink();

    return Positioned(
      top: 8,
      left: 8,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.steelBlue,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '-${product.discountPercentage.toStringAsFixed(0)}%',
          style: AppTextStyles.badge,
        ),
      ),
    );
  }

  Widget _buildFavoriteButton() {
    return Positioned(
      top: 8,
      right: 8,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColors.white.withOpacity(0.9),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.favorite_border_rounded,
          size: 16,
          color: AppColors.grey700,
        ),
      ),
    );
  }

  Widget _buildBrand() {
    return Text(
      product.brand,
      style: AppTextStyles.labelSmall.copyWith(
        color: AppColors.grey500,
        fontWeight: FontWeight.w500,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildName() {
    return Text(
      product.name,
      style: AppTextStyles.bodyMedium.copyWith(
        fontWeight: FontWeight.w600,
        color: AppColors.grey900,
        height: 1.3,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildRating() {
    return Row(
      children: [
        const Icon(Icons.star_rounded, size: 14, color: Color(0xFFFFA726)),
        const SizedBox(width: 4),
        Text(
          product.rating.toStringAsFixed(1),
          style: AppTextStyles.labelSmall.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.grey700,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '(${product.stock})',
          style: AppTextStyles.labelSmall.copyWith(color: AppColors.grey500),
        ),
      ],
    );
  }

  Widget _buildPrice() {
    return Row(
      children: [
        Text(
          '\$${product.price.toStringAsFixed(2)}',
          style: AppTextStyles.priceRegular.copyWith(fontSize: 15),
        ),
        if (product.isOnSale) ...[
          const SizedBox(width: 6),
          Text(
            '\$${product.originalPrice.toStringAsFixed(2)}',
            style: AppTextStyles.priceStrikethrough.copyWith(fontSize: 11),
          ),
        ],
      ],
    );
  }
}