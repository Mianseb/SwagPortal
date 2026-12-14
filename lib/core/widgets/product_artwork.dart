import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_radius.dart';

/// Renders `assets/artwork/<productId>.svg` on a rounded tile.
class ProductArtwork extends StatelessWidget {
  const ProductArtwork({
    required this.productId,
    super.key,
    this.size,
    this.radius = AppRadius.md,
  });

  final String productId;
  final double? size;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: SizedBox(
      width: size,
      height: size,
      child: SvgPicture.asset(
        'assets/artwork/$productId.svg',
        fit: BoxFit.cover,
        semanticsLabel: productId,
        errorBuilder: (context, error, stackTrace) => ColoredBox(
          color: context.colors.tile,
          child: Icon(
            Icons.card_giftcard_rounded,
            color: AppColors.orange,
            size: (size ?? 48) * .45,
          ),
        ),
      ),
    ),
  );
}
