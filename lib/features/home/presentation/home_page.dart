import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:swagportal/app/app_router.dart';
import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_spacing.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';
import 'package:swagportal/core/utils/formatters.dart';
import 'package:swagportal/core/widgets/app_widgets.dart';
import 'package:swagportal/features/auth/domain/user.dart';
import 'package:swagportal/features/auth/presentation/auth_bloc.dart';
import 'package:swagportal/features/home/presentation/widgets/activity_tile.dart';
import 'package:swagportal/features/home/presentation/widgets/balance_card.dart';
import 'package:swagportal/features/home/presentation/widgets/quick_action_tile.dart';
import 'package:swagportal/features/points/presentation/points_cubit.dart';
import 'package:swagportal/l10n/app_strings.dart';

/// Authenticated rewards dashboard. The page is fully scrollable and uses
/// slivers so its content receives finite, viewport-derived constraints.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return StatusBarStyle(
      lightIcons: isDark,
      child: Scaffold(
        backgroundColor: colors.background,
        body: RefreshIndicator(
          onRefresh: context.read<PointsCubit>().load,
          edgeOffset: MediaQuery.paddingOf(context).top,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: DarkHeader(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                    
                      const SizedBox(height: AppSpacing.sm),
                      const _Greeting(),
                      const SizedBox(height: AppSpacing.lg),
                      BlocBuilder<PointsCubit, PointsState>(
                        builder: (context, state) => switch (state) {
                          PointsLoading() => const SkeletonBox(height: 168),
                          PointsFailure(:final message) => ErrorState(
                            message: message,
                            onRetry: context.read<PointsCubit>().load,
                          ),
                          final PointsSuccess success => BalanceCard(
                            summary: success,
                            onViewHistory: () =>
                                context.push(AppRoutes.transactions),
                          ),
                        },
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.navClearance,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    SectionHeader(title: context.tr('Quick Actions')),
                    const SizedBox(height: 8),
                    BlocBuilder<PointsCubit, PointsState>(
                      builder: (context, state) {
                        if (state is! PointsSuccess) {
                          return const SizedBox.shrink();
                        }
                        final allocations = state.ledger
                            .where((entry) => entry.points > 0)
                            .toList(growable: false);
                        if (allocations.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        final panel = context.colors;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: Card(
                            color: panel.card,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(color: panel.border),
                            ),
                            child: ExpansionTile(
                              leading: const CircleAvatar(
                                backgroundColor: AppColors.orange,
                                child: Icon(
                                  Icons.stars_rounded,
                                  color: AppColors.navy,
                                ),
                              ),
                              title: Text(
                                context.tr('Latest Swag Received'),
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: panel.text,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                '${allocations.length} ${context.tr('recent reward allocations')}',
                                style: AppTextStyles.caption.copyWith(
                                  color: panel.muted,
                                ),
                              ),
                              iconColor: panel.text,
                              collapsedIconColor: panel.text,
                              tilePadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              childrenPadding: const EdgeInsets.fromLTRB(
                                16,
                                0,
                                16,
                                12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide.none,
                              ),
                              collapsedShape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide.none,
                              ),
                              clipBehavior: Clip.antiAlias,
                              children: [
                                for (final entry in allocations)
                                  ListTile(
                                    dense: true,
                                    contentPadding: EdgeInsets.zero,
                                    visualDensity: const VisualDensity(
                                      vertical: -1,
                                    ),
                                    title: Text(
                                      entry.title,
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: panel.text,
                                      ),
                                    ),
                                    subtitle: Text(
                                      entry.description,
                                      style: AppTextStyles.caption.copyWith(
                                        color: panel.muted,
                                      ),
                                    ),
                                    trailing: Text(
                                      '+${entry.points} pts',
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: AppColors.green,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const _QuickActionsGrid(),
                    const SizedBox(height: 8),
                    SectionHeader(
                      title: context.tr('Recent Activity'),
                      actionLabel: context.tr('See all'),
                      onAction: () => context.push(AppRoutes.transactions),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    BlocBuilder<PointsCubit, PointsState>(
                      builder: (context, state) => switch (state) {
                        PointsSuccess(:final ledger) => Column(
                          children: [
                            for (final entry in ledger.take(3))
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: ActivityTile(entry: entry),
                              ),
                          ],
                        ),
                        PointsFailure(:final message) => ErrorState(
                          message: message,
                          onRetry: context.read<PointsCubit>().load,
                        ),
                        _ => const SkeletonBox(height: 84),
                      },
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Keep two comfortable columns on phones, add columns on larger
        // layouts, and cap the grid at four columns on wide screens.
        final width = constraints.maxWidth;
        final columns = width >= 1000
            ? 4
            : width >= 700
            ? 3
            : 2;
        final imageHeight = width >= 700 ? 112.0 : 64.0;
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final tileHeight =
            (width >= 700 ? 174.0 : 140.0) +
            (textScale > 1 ? (textScale - 1) * 40 : 0);

        final actions = <_QuickActionData>[
          _QuickActionData(
            imageAsset: 'assets/swag_shop.png',
            title: context.tr('Swag Shop'),
            subtitle: context.tr('Browse rewards'),
            onTap: () => context.go(AppRoutes.shop),
          ),
          _QuickActionData(
            imageAsset: 'assets/my_orders.png',
            title: context.tr('My Orders'),
            subtitle: context.tr('Track rewards'),
            onTap: () => context.go(AppRoutes.orders),
          ),
          _QuickActionData(
            imageAsset: 'assets/transactions.png',
            title: context.tr('Transactions'),
            subtitle: context.tr('View history'),
            onTap: () => context.push(AppRoutes.transactions),
          ),
          _QuickActionData(
            imageAsset: 'assets/help_support.png',
            title: context.tr('Help & Support'),
            subtitle: context.tr('Get assistance'),
            onTap: () => context.push(AppRoutes.help),
          ),
        ];

        return GridView.builder(
          itemCount: actions.length,
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: AppSpacing.sm,
            mainAxisSpacing: AppSpacing.sm,
            mainAxisExtent: tileHeight,
          ),
          itemBuilder: (context, index) {
            final action = actions[index];
            return QuickActionTile(
              imageAsset: action.imageAsset,
              title: action.title,
              subtitle: action.subtitle,
              onTap: action.onTap,
              imageHeight: imageHeight,
            );
          },
        );
      },
    );
  }
}

class _QuickActionData {
  const _QuickActionData({
    required this.imageAsset,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String imageAsset;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
}

class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AuthBloc, AuthState, User?>(
      selector: (state) => state is AuthAuthenticated ? state.user : null,
      builder: (context, user) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${context.tr(AppFormat.greeting(DateTime.now()))},',
                  style: AppTextStyles.titleMedium.copyWith(
                    color: context.colors.onCard,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${user?.firstName ?? 'there'} 👋',
                  style: AppTextStyles.headline.copyWith(
                    color: context.colors.onCard,
                    fontSize: 28,
                  ),
                ),
                if (user != null)
                  Text(
                    '${user.jobTitle}  |  ${user.site}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: context.colors.muted,
                    ),
                  ),
              ],
            ),
          ),
          UserAvatar(name: user?.displayName ?? ''),
          const SizedBox(width: 10),
          IconButton(
            tooltip: context.tr('Notifications'),
            onPressed: () => context.push(AppRoutes.notifications),
            icon: Icon(
              Icons.notifications_none_rounded,
              color: context.colors.onCard,
            ),
          ),
        ],
      ),
    );
  }
}
