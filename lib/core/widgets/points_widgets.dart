import 'package:flutter/material.dart';

import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';
import 'package:swagportal/l10n/app_strings.dart';

/// Orange points text, e.g. `32 pts`.
class PointsAmount extends StatelessWidget {
  const PointsAmount({
    required this.points,
    super.key,
    this.style,
    this.color = AppColors.orange,
  });

  final int points;
  final TextStyle? style;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
    '$points ${context.tr('pts')}',
    style: (style ?? AppTextStyles.bodyMedium).copyWith(color: color),
    semanticsLabel: '$points points',
  );
}

/// Round orange badge with a white star, used next to balances.
class StarBadge extends StatelessWidget {
  const StarBadge({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      color: AppColors.orange,
    ),
    child: Icon(Icons.star_rounded, color: AppColors.white, size: size * .62),
  );
}
