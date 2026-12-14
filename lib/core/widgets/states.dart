import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_durations.dart';
import 'package:swagportal/core/theme/app_radius.dart';
import 'package:swagportal/core/theme/app_spacing.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';
import 'package:swagportal/l10n/app_strings.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.title,
    required this.message,
    super.key,
    this.icon = Icons.inbox_outlined,
    this.onRetry,
  });

  final String title;
  final String message;
  final IconData icon;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 52, color: context.colors.muted),
          const SizedBox(height: AppSpacing.md),
          Text(
            context.tr(title),
            textAlign: TextAlign.center,
            style: AppTextStyles.title.copyWith(color: context.colors.text),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            context.tr(message),
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(color: context.colors.muted),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              onPressed: onRetry,
              child: Text(context.tr('Retry')),
            ),
          ],
        ],
      ),
    ),
  );
}

class ErrorState extends StatelessWidget {
  const ErrorState({required this.message, required this.onRetry, super.key});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: Icons.error_outline_rounded,
    title: 'Something went wrong',
    message: message,
    onRetry: onRetry,
  );
}

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    required this.height,
    super.key,
    this.width = double.infinity,
    this.radius = AppRadius.md,
  });

  final double height;
  final double width;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    width: width,
    decoration: BoxDecoration(
      color: context.colors.tile,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({required this.visible, super.key});

  final bool visible;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: AppDurations.normal,
    child: visible
        ? Container(
            key: const ValueKey('offline'),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            color: context.colors.error,
            child: Text(
              context.tr('You are offline. Some actions are unavailable.'),
              textAlign: TextAlign.center,
              style: AppTextStyles.caption.copyWith(color: AppColors.white),
            ),
          )
        : const SizedBox(key: ValueKey('online')),
  );
}

class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    required this.url,
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => CachedNetworkImage(
    imageUrl: url,
    width: width,
    height: height,
    fit: fit,
    placeholder: (context, url) =>
        SkeletonBox(width: width ?? double.infinity, height: height ?? 100),
    errorWidget: (context, url, error) =>
        Icon(Icons.image_not_supported_outlined, color: context.colors.muted),
  );
}
