import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:swagportal/app/app_router.dart';
import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_spacing.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';
import 'package:swagportal/core/utils/formatters.dart';
import 'package:swagportal/core/widgets/app_widgets.dart';
import 'package:swagportal/features/orders/domain/order.dart';
import 'package:swagportal/features/orders/presentation/order_status_style.dart';

class TransactionPage extends StatelessWidget {
  const TransactionPage({required this.order, super.key});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final first = order.items.first;
    final headline = order.items.length == 1
        ? first.product.name
        : '${order.itemCount} items';
    return StatusBarStyle(
      lightIcons: false,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppTopBar(
              title: 'Transaction Details',
              onBack: () => context.canPop()
                  ? context.pop()
                  : context.go(AppRoutes.orders),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  8,
                  20,
                  AppSpacing.navClearance,
                ),
                children: [
                  SurfaceCard(
                    child: Row(
                      children: [
                        ProductArtwork(productId: first.product.id, size: 60),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                headline,
                                style: AppTextStyles.bodyMedium.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '#${order.id}',
                                style: AppTextStyles.caption.copyWith(
                                  color: context.colors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        StatusChip(
                          label: order.status.label,
                          color: order.status.color,
                          icon: order.status.icon,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  InfoRow(
                    label: 'Date',
                    value: AppFormat.dateTime(order.createdAt),
                  ),
                  const InfoRow(label: 'Type', value: 'Purchase'),
                  InfoRow(
                    label: 'Points',
                    value: AppFormat.signedPoints(-order.totalPoints),
                    valueColor: AppColors.red,
                  ),
                  InfoRow(
                    label: 'Status',
                    value: order.status.label,
                    valueColor: order.status.color,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pickup location',
                    style: AppTextStyles.titleMedium.copyWith(
                      color: context.colors.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.pickupLocation,
                              style: AppTextStyles.bodyMedium,
                            ),
                            Text(
                              'Your assigned collection site',
                              style: AppTextStyles.caption.copyWith(
                                color: context.colors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const WarehouseThumbnail(width: 96, height: 56),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Items (${order.itemCount})',
                    style: AppTextStyles.titleMedium.copyWith(
                      color: context.colors.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final item in order.items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SurfaceCard(
                        child: Row(
                          children: [
                            ProductArtwork(
                              productId: item.product.id,
                              size: 56,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.product.name,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (item.variant != null)
                                    Text(
                                      item.variant!,
                                      style: AppTextStyles.caption.copyWith(
                                        color: context.colors.muted,
                                      ),
                                    ),
                                  Text(
                                    'Qty: ${item.quantity}',
                                    style: AppTextStyles.tiny.copyWith(
                                      color: context.colors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PointsAmount(points: item.subtotal),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
