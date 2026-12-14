import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_radius.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';
import 'package:swagportal/core/widgets/app_widgets.dart';
import 'package:swagportal/app/app_router.dart';

class OperatorPage extends StatelessWidget {
  const OperatorPage({super.key});

  @override
  Widget build(BuildContext context) => AppScaffold(
    dark: true,
    appBar: AppBar(
      backgroundColor: AppColors.navy,
      foregroundColor: AppColors.white,
      automaticallyImplyLeading: false,
      leading: IconButton(
        onPressed: context.pop,
        tooltip: 'Back',
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
      ),
    ),
    body: Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        children: [
          const Icon(
            Icons.view_week_rounded,
            color: AppColors.white,
            size: 56,
            semanticLabel: 'Barcode',
          ),
          const SizedBox(height: 16),
          Text(
            'Operator Mode',
            style: AppTextStyles.headline.copyWith(color: AppColors.white),
          ),
          const SizedBox(height: 8),
          Text(
            'Lookup associates, process orders,\nand manage pickups.',
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(color: AppColors.mutedOnDark),
          ),
          const SizedBox(height: 28),
          _OperatorAction(
            icon: Icons.search_rounded,
            title: 'Lookup Associate',
            onTap: () => context.push(AppRoutes.scan),
          ),
          _OperatorAction(
            icon: Icons.inventory_2_outlined,
            title: 'Process Pickup',
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Pickup processing requires a connected operator service.',
                ),
              ),
            ),
          ),
          _OperatorAction(
            icon: Icons.format_list_bulleted_rounded,
            title: 'Manage Queue',
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'The live pickup queue is not connected in this demo.',
                ),
              ),
            ),
          ),
          const Spacer(),
          AppButton(
            label: 'Exit Operator Mode',
            variant: AppButtonVariant.danger,
            onPressed: context.pop,
          ),
        ],
      ),
    ),
  );
}

class _OperatorAction extends StatelessWidget {
  const _OperatorAction({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Material(
      color: AppColors.navy2,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.navyBorder),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.white),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.white,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.white),
            ],
          ),
        ),
      ),
    ),
  );
}
