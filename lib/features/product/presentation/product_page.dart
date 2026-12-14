import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:swagportal/app/app_router.dart';
import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_radius.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';
import 'package:swagportal/core/widgets/app_widgets.dart';
import 'package:swagportal/features/cart/presentation/cart_cubit.dart';
import 'package:swagportal/features/catalog/domain/product.dart';
import 'package:swagportal/features/favorites/presentation/favorite_button.dart';
import 'package:swagportal/l10n/app_strings.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({required this.product, super.key});

  final Product product;

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  int _imageIndex = 0;
  int _colorIndex = 0;
  late String? _size = widget.product.sizes.isEmpty
      ? null
      : (widget.product.sizes.contains('M') ? 'M' : widget.product.sizes.first);

  Product get _product => widget.product;

  String? get _variant {
    final parts = <String>[
      if (_product.colors.isNotEmpty) _product.colors[_colorIndex].name,
      ?_size,
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  void _addToCart() {
    context.read<CartCubit>().add(_product, variant: _variant);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(context.tr('Added to cart')),
          action: SnackBarAction(
            label: context.tr('View cart'),
            textColor: AppColors.orange,
            onPressed: () => context.push(AppRoutes.cart),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final product = _product;
    return AppScaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: context.pop,
          tooltip: context.tr('Back'),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
        ),
        actions: [
          FavoriteButton(productId: product.id, size: 26),
          const SizedBox(width: 8),
        ],
      ),
      bottomBar: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: AppButton(
          label: '${context.tr('Add to cart')} - ${product.points} ${context.tr('pts')}',
          onPressed: product.inStock ? _addToCart : null,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        children: [
          Hero(
            tag: 'product-${product.id}',
            child: AspectRatio(
              aspectRatio: 1.15,
              child: ProductArtwork(
                productId: product.id,
                radius: AppRadius.xl,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < 4; i++) ...[
                _Thumb(
                  productId: product.id,
                  selected: i == _imageIndex,
                  onTap: () => setState(() => _imageIndex = i),
                ),
                if (i < 3) const SizedBox(width: 10),
              ],
            ],
          ),
          const SizedBox(height: 20),
          Text(
            product.name,
            style: AppTextStyles.headline.copyWith(color: context.colors.text),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const StarBadge(size: 24),
              const SizedBox(width: 8),
              PointsAmount(
                points: product.points,
                style: AppTextStyles.title.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _RatingRow(rating: product.rating, reviews: product.reviewCount),
          const SizedBox(height: 12),
          Text(
            product.description,
            style: AppTextStyles.body.copyWith(color: context.colors.muted),
          ),
          if (product.colors.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              '${context.tr('Color')}: ${product.colors[_colorIndex].name}',
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                for (var i = 0; i < product.colors.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: _ColorDot(
                      color: product.colors[i],
                      selected: i == _colorIndex,
                      onTap: () => setState(() => _colorIndex = i),
                    ),
                  ),
              ],
            ),
          ],
          if (product.sizes.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(context.tr('Size'), style: AppTextStyles.bodyMedium),
            const SizedBox(height: 10),
            Row(
              children: [
                for (final size in product.sizes)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _SizeChip(
                        label: size,
                        selected: size == _size,
                        onTap: () => setState(() => _size = size),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.productId,
    required this.selected,
    required this.onTap,
  });

  final String productId;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: selected ? AppColors.orange : Colors.transparent,
          width: 2,
        ),
      ),
      child: ProductArtwork(productId: productId, size: 58, radius: 10),
    ),
  );
}

class _RatingRow extends StatelessWidget {
  const _RatingRow({required this.rating, required this.reviews});

  final double rating;
  final int reviews;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 0; i < 5; i++)
        Icon(
          i < rating.round() ? Icons.star_rounded : Icons.star_border_rounded,
          size: 16,
          color: AppColors.orange,
        ),
      const SizedBox(width: 6),
      Text(
        '$rating ($reviews ${context.tr('reviews')})',
        style: AppTextStyles.caption.copyWith(color: context.colors.muted),
      ),
    ],
  );
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final ProductColor color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: color.name,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.orange : Colors.transparent,
            width: 2,
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(shape: BoxShape.circle, color: color.color),
        ),
      ),
    ),
  );
}

class _SizeChip extends StatelessWidget {
  const _SizeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: 'Size $label',
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          color: selected ? AppColors.blueSoft : null,
          border: Border.all(
            color: selected ? AppColors.blue : context.colors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.bodyMedium.copyWith(
            color: selected ? AppColors.blue : context.colors.text,
          ),
        ),
      ),
    ),
  );
}
