import 'package:flutter/material.dart';

import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_radius.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';

/// Rounded search field styled for the navy header.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    required this.controller,
    required this.hintText,
    super.key,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onChanged: onChanged,
    textInputAction: TextInputAction.search,
    style: AppTextStyles.body.copyWith(color: AppColors.navy),
    decoration: InputDecoration(
      isDense: true,
      hintText: hintText,
      hintStyle: AppTextStyles.bodySmall.copyWith(
        color: const Color(0xFF7C8AA0),
      ),
      prefixIcon: const Icon(Icons.search, color: Color(0xFF3E5273), size: 20),
      fillColor: AppColors.searchFill,
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        borderSide: const BorderSide(color: AppColors.orange, width: 1.5),
      ),
    ),
  );
}
