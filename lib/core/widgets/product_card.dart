import 'package:flutter/material.dart';

import 'package:swagportal/core/theme/app_radius.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';
import 'package:swagportal/core/widgets/points_widgets.dart';
import 'package:swagportal/core/widgets/product_artwork.dart';
import 'package:swagportal/features/catalog/domain/product.dart';
import 'package:swagportal/l10n/app_strings.dart';

/// Grid card: artwork tile with a trailing [favorite] slot, name, points.
class ProductCard extends StatelessWidget {
  const ProductCard({
    required this.product,
    required this.favorite,
    required this.onTap,
    super.key,
  });

  final Product product;
  final Widget favorite;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final inStock = product.stock > 0;
    return Semantics(
      button: true,
      label:
          '${product.name}, ${product.points} points'
          '${inStock ? '' : ', out of stock'}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.08,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Opacity(
                    opacity: inStock ? 1 : .45,
                    child: ProductArtwork(
                      productId: product.id,
                      radius: AppRadius.lg,
                    ),
                  ),
                  Positioned(top: 2, right: 2, child: favorite),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            if (inStock)
              PointsAmount(points: product.points, style: AppTextStyles.label)
            else
              Text(
                context.tr('Out of stock'),
                style: AppTextStyles.label.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
