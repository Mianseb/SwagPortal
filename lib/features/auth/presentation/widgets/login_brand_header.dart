import 'package:flutter/material.dart';

import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_spacing.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';
import 'package:swagportal/core/widgets/brand_logo.dart';
import 'package:swagportal/l10n/app_strings.dart';

/// Owns the login screen's brand and welcome presentation.
///
/// Authentication and form state intentionally remain in the login page.
class LoginBrandHeader extends StatelessWidget {
  const LoginBrandHeader({super.key, required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        BrandLogo(width: compact ? 280 : 320),
        SizedBox(
          height: compact
              ? AppSpacing.loginBrandToWelcomeCompact
              : AppSpacing.loginBrandToWelcome,
        ),
        const _AccentDivider(),
        const SizedBox(height: AppSpacing.lg),
        Text(
          context.tr('Welcome to\nSwagHub Portal'),
          textAlign: TextAlign.center,
          style: AppTextStyles.display.copyWith(
            color: context.colors.text,
            fontSize: compact ? 30 : 34,
            height: 1.12,
            letterSpacing: -0.7,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const _WelcomeMark(),
        const SizedBox(height: AppSpacing.md),
        Text(
          context.tr('Earn rewards.\nYou make it happen.'),
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(
            color: context.colors.muted,
            fontSize: 15,
            height: 1.35,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _AccentDivider extends StatelessWidget {
  const _AccentDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 2,
      decoration: BoxDecoration(
        color: AppColors.skyBlue.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

class _WelcomeMark extends StatelessWidget {
  const _WelcomeMark();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Expanded(child: _WelcomeRule()),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 18),
            child: Icon(Icons.star_rounded, color: Color(0xFFFFC928), size: 34),
          ),
          const Expanded(child: _WelcomeRule()),
        ],
      ),
    );
  }
}

class _WelcomeRule extends StatelessWidget {
  const _WelcomeRule();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1.5,
      decoration: BoxDecoration(
        color: AppColors.skyBlue.withValues(alpha: 0.48),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
