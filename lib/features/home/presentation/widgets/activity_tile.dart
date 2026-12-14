import 'package:flutter/material.dart';

import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_radius.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';
import 'package:swagportal/core/utils/formatters.dart';
import 'package:swagportal/core/widgets/app_widgets.dart';
import 'package:swagportal/features/points/domain/ledger_entry.dart';

class ActivityTile extends StatelessWidget {
  const ActivityTile({required this.entry, super.key});

  final LedgerEntry entry;

  Color get _accent => switch (entry.kind) {
    LedgerKind.orderDelivered => AppColors.orange,
    LedgerKind.pointsAwarded => AppColors.blue,
    LedgerKind.recognition => AppColors.purple,
  };

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: const EdgeInsets.all(12),
    child: Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _accent.withValues(alpha: .14),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Icon(Icons.star_rounded, color: _accent),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.title,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                entry.description,
                style: AppTextStyles.caption.copyWith(
                  color: context.colors.muted,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              AppFormat.signedPoints(entry.points),
              style: AppTextStyles.bodyMedium.copyWith(
                color: entry.isSpend ? AppColors.red : AppColors.green,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              AppFormat.date(entry.createdAt),
              style: AppTextStyles.tiny.copyWith(
                color: context.colors.muted,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
