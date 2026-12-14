import 'package:flutter/material.dart';

import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_radius.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';
import 'package:swagportal/core/widgets/app_widgets.dart';
import 'package:swagportal/features/points/presentation/points_cubit.dart';
import 'package:swagportal/l10n/app_strings.dart';

/// "Your Swagies Balance" card with the four summary stats.
class BalanceCard extends StatelessWidget {
  const BalanceCard({
    required this.summary,
    required this.onViewHistory,
    super.key,
  });

  final PointsSuccess summary;
  final VoidCallback onViewHistory;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('Your Swagies Balance'),
            style: AppTextStyles.bodyMedium.copyWith(color: colors.text),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const StarBadge(size: 40),
              const SizedBox(width: 10),
              Text(
                '${summary.balance} pts',
                style: AppTextStyles.display.copyWith(color: colors.text),
                semanticsLabel: '${summary.balance} points',
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: onViewHistory,
                style: OutlinedButton.styleFrom(
                  foregroundColor: isDark ? AppColors.white : AppColors.blue,
                  side: const BorderSide(color: AppColors.blue),
                  backgroundColor: AppColors.blue.withValues(
                    alpha: isDark ? .25 : .08,
                  ),
                  visualDensity: VisualDensity.compact,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                label: Text(context.tr('View history')),
                icon: const Icon(Icons.arrow_forward_rounded, size: 14),
                iconAlignment: IconAlignment.end,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: colors.border),
          const SizedBox(height: 8),
          Row(
            children: [
              _Stat(
                value: summary.earned,
                label: context.tr('Total Assigned'),
                color: AppColors.orange,
              ),
              _Stat(
                value: summary.spent,
                label: context.tr('Total Spent'),
                color: const Color(0xFFFF7A59),
              ),
              _Stat(
                value: summary.orders,
                label: context.tr('Orders'),
                color: const Color(0xFF3DDC84),
              ),
              _Stat(
                value: summary.logins,
                label: context.tr('Logins'),
                color: AppColors.skyBlue,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.color});

  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(
          '$value',
          style: AppTextStyles.title.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
            fontSize: 22,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTextStyles.tiny.copyWith(color: context.colors.muted),
        ),
      ],
    ),
  );
}
