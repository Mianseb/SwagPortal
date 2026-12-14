import 'package:flutter/material.dart';

import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_radius.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';

/// Compact `[-] 1 [+]` stepper with bordered square buttons.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    required this.value,
    required this.onDecrement,
    required this.onIncrement,
    super.key,
    this.min = 1,
    this.max = 99,
  });

  final int value;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _StepButton(
        icon: Icons.remove,
        tooltip: 'Decrease quantity',
        onTap: value > min ? onDecrement : null,
      ),
      SizedBox(
        width: 36,
        child: Semantics(
          label: 'Quantity $value',
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium,
          ),
        ),
      ),
      _StepButton(
        icon: Icons.add,
        tooltip: 'Increase quantity',
        onTap: value < max ? onIncrement : null,
      ),
    ],
  );
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: context.colors.border),
          ),
          child: Icon(
            icon,
            size: 16,
            color: enabled
                ? context.colors.text
                : context.colors.muted.withValues(alpha: .4),
          ),
        ),
      ),
    );
  }
}
