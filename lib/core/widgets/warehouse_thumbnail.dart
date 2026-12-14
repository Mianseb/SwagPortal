import 'package:flutter/material.dart';

import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_radius.dart';

/// Placeholder photo for pickup locations until real imagery is available.
class WarehouseThumbnail extends StatelessWidget {
  const WarehouseThumbnail({super.key, this.width, this.height = 64});

  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      gradient: const LinearGradient(
        colors: [AppColors.navy3, Color(0xFF5B8DEF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: const Center(
      child: Icon(Icons.warehouse_rounded, color: AppColors.white, size: 30),
    ),
  );
}
