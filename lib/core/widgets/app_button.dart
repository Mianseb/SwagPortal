import 'package:flutter/material.dart';

import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_durations.dart';
import 'package:swagportal/core/theme/app_radius.dart';
import 'package:swagportal/core/theme/app_spacing.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';

enum AppButtonVariant {
  /// Solid Amazon orange.
  filled,

  /// Blue outline on light surfaces.
  outlined,

  /// Subtle white outline on navy surfaces.
  outlinedOnDark,

  /// Red outline for destructive exits.
  danger,
}

class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.loading = false,
    this.loadingIndicator,
    this.variant = AppButtonVariant.filled,
    this.icon,
    this.height = 52,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  /// Optional loading treatment for flows that need a branded indicator.
  final Widget? loadingIndicator;
  final AppButtonVariant variant;
  final IconData? icon;
  final double height;

  Color _foreground() => switch (variant) {
    AppButtonVariant.filled => AppColors.navy,
    AppButtonVariant.outlined => AppColors.blue,
    AppButtonVariant.outlinedOnDark => AppColors.white,
    AppButtonVariant.danger => AppColors.red,
  };

  Color _border() => switch (variant) {
    AppButtonVariant.filled => Colors.transparent,
    AppButtonVariant.outlined => AppColors.blue,
    AppButtonVariant.outlinedOnDark => AppColors.white.withValues(alpha: .35),
    AppButtonVariant.danger => AppColors.red,
  };

  @override
  Widget build(BuildContext context) {
    final fg = _foreground();
    final child = AnimatedSwitcher(
      duration: AppDurations.fast,
      child: loading
          ? KeyedSubtree(
              key: const ValueKey('loading'),
              child:
                  loadingIndicator ??
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                  ),
            )
          : Row(
              key: const ValueKey('label'),
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20),
                  const SizedBox(width: AppSpacing.xs),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.button,
                  ),
                ),
              ],
            ),
    );
    final onTap = loading ? null : onPressed;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
    );

    return SizedBox(
      width: double.infinity,
      height: height,
      child: variant == AppButtonVariant.filled
          ? FilledButton(onPressed: onTap, child: child)
          : OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: fg,
                side: BorderSide(color: _border()),
                shape: shape,
              ),
              child: child,
            ),
    );
  }
}
