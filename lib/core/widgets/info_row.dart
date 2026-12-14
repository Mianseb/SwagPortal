import 'package:flutter/material.dart';

import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';

/// Label on the left, value on the right.
class InfoRow extends StatelessWidget {
  const InfoRow({
    required this.label,
    required this.value,
    super.key,
    this.valueColor,
    this.bold = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final base = bold ? AppTextStyles.bodyMedium : AppTextStyles.body;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: base.copyWith(
                color: bold ? context.colors.text : context.colors.muted,
                fontWeight: bold ? FontWeight.w700 : null,
              ),
            ),
          ),
          Text(
            value,
            style: base.copyWith(
              color: valueColor ?? context.colors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
