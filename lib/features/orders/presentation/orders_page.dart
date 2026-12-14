import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:swagportal/app/app_router.dart';
import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_radius.dart';
import 'package:swagportal/core/theme/app_spacing.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';
import 'package:swagportal/core/widgets/app_widgets.dart';
import 'package:swagportal/features/orders/domain/order.dart';
import 'package:swagportal/features/orders/presentation/order_status_style.dart';
import 'package:swagportal/features/orders/presentation/orders_bloc.dart';
import 'package:swagportal/l10n/app_strings.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  void _changeFilter(BuildContext context, OrdersFilter filter) {
    context.read<OrdersBloc>().add(OrdersFilterChanged(filter));
  }

  @override
  Widget build(BuildContext context) => StatusBarStyle(
    lightIcons: false,
    child: SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Text(
              context.tr('My Orders'),
              style: AppTextStyles.headline.copyWith(
                color: context.colors.text,
              ),
            ),
          ),
          const _FilterTabs(),
          Expanded(
            child: BlocBuilder<OrdersBloc, OrdersState>(
              builder: (context, state) => switch (state) {
                OrdersLoading() => const _OrdersSkeleton(),
                OrdersFailure(:final message) => ErrorState(
                  message: message,
                  onRetry: () =>
                      context.read<OrdersBloc>().add(OrdersRetryRequested()),
                ),
                OrdersSuccess(:final visible, :final filter) => GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragEnd: (details) {
                    final velocity = details.primaryVelocity ?? 0;
                    if (velocity < -180 && filter == OrdersFilter.all) {
                      _changeFilter(context, OrdersFilter.readyForPickup);
                    } else if (velocity > 180 &&
                        filter == OrdersFilter.readyForPickup) {
                      _changeFilter(context, OrdersFilter.all);
                    }
                  },
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 260),
                    reverseDuration: const Duration(milliseconds: 220),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.035, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: visible.isEmpty
                        ? const EmptyState(
                            key: ValueKey('orders-empty'),
                            title: 'No orders ready for pickup',
                            message:
                                'Orders awaiting collection will appear here.',
                          )
                        : ListView.separated(
                            key: ValueKey('orders-${filter.name}'),
                            padding: const EdgeInsets.fromLTRB(
                              20,
                              16,
                              20,
                              AppSpacing.navClearance,
                            ),
                            itemCount: visible.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) =>
                                _OrderTile(order: visible[index]),
                          ),
                  ),
                ),
              },
            ),
          ),
        ],
      ),
    ),
  );
}

class _FilterTabs extends StatelessWidget {
  const _FilterTabs();

  @override
  Widget build(BuildContext context) =>
      BlocSelector<OrdersBloc, OrdersState, OrdersFilter>(
        selector: (state) =>
            state is OrdersSuccess ? state.filter : OrdersFilter.all,
        builder: (context, selected) {
          final isReady = selected == OrdersFilter.readyForPickup;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              height: 48,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: context.colors.tile,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: context.colors.border.withValues(alpha: 0.65),
                ),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final segmentWidth = constraints.maxWidth / 2;
                  return Stack(
                    children: [
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeInOutCubic,
                        left: isReady ? segmentWidth : 0,
                        top: 0,
                        bottom: 0,
                        width: segmentWidth,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.blue,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.blue.withValues(alpha: 0.22),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          _Tab(
                            label: context.tr('All Orders'),
                            selected: !isReady,
                            onTap: () => context.read<OrdersBloc>().add(
                              const OrdersFilterChanged(OrdersFilter.all),
                            ),
                          ),
                          _Tab(
                            label: context.tr('Ready for Pickup'),
                            selected: isReady,
                            onTap: () => context.read<OrdersBloc>().add(
                              const OrdersFilterChanged(
                                OrdersFilter.readyForPickup,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      );
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: Center(
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              style: AppTextStyles.bodyMedium.copyWith(
                color: selected ? Colors.white : context.colors.muted,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ),
        ),
      ),
    ),
  );
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final caption = order.statusCaption;
    return SurfaceCard(
      onTap: () => context.push(AppRoutes.transaction, extra: order),
      child: Row(
        children: [
          ProductArtwork(productId: order.items.first.product.id, size: 56),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '#${order.id}',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${order.itemCount} ${order.itemCount == 1 ? 'item' : 'items'} · ${order.totalPoints} pts',
                  style: AppTextStyles.caption.copyWith(
                    color: context.colors.muted,
                  ),
                ),
                const SizedBox(height: 6),
                StatusChip(
                  label: order.status.label,
                  color: order.status.color,
                  icon: order.status.icon,
                ),
                if (caption != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    caption,
                    style: AppTextStyles.tiny.copyWith(
                      color: context.colors.muted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: context.colors.muted),
        ],
      ),
    );
  }
}

class _OrdersSkeleton extends StatelessWidget {
  const _OrdersSkeleton();

  @override
  Widget build(BuildContext context) => ListView.separated(
    padding: const EdgeInsets.all(20),
    itemCount: 4,
    separatorBuilder: (_, _) => const SizedBox(height: 10),
    itemBuilder: (_, _) => const SkeletonBox(height: 88, radius: AppRadius.lg),
  );
}
