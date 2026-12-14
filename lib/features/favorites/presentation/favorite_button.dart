import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/features/favorites/presentation/favorites_cubit.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({required this.productId, super.key, this.size = 22});

  final String productId;
  final double size;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<FavoritesCubit, Set<String>, bool>(
        selector: (favorites) => favorites.contains(productId),
        builder: (context, isFavorite) => IconButton(
          onPressed: () => context.read<FavoritesCubit>().toggle(productId),
          tooltip: isFavorite ? 'Remove from favourites' : 'Add to favourites',
          visualDensity: VisualDensity.compact,
          icon: Icon(
            isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            size: size,
            color: isFavorite ? AppColors.red : AppColors.navy,
          ),
        ),
      );
}
