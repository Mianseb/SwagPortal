import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:swagportal/app/app_router.dart';
import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';
import 'package:swagportal/core/widgets/app_widgets.dart';
import 'package:swagportal/features/cart/domain/cart_item.dart';
import 'package:swagportal/features/cart/presentation/cart_cubit.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  Future<void> _confirmClear(BuildContext context) async {
    final cubit = context.read<CartCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.navy2,
        surfaceTintColor: Colors.transparent,
        elevation: 24,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: AppColors.navyBorder.withValues(alpha: .8)),
        ),
        icon: Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: AppColors.red.withValues(alpha: .13),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.delete_outline_rounded,
            color: AppColors.red,
            size: 27,
          ),
        ),
        title: Text(
          'Clear your cart?',
          style: AppTextStyles.title.copyWith(color: AppColors.white),
        ),
        content: Text(
          'All items will be removed. You can add them again from the Swag Shop.',
          textAlign: TextAlign.center,
          style: AppTextStyles.caption.copyWith(color: AppColors.mutedOnDark),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
        actions: [
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.white,
              side: BorderSide(color: AppColors.navyBorder),
              minimumSize: const Size(112, 46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep items'),
          ),
          const SizedBox(width: 8),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: AppColors.white,
              minimumSize: const Size(112, 46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear cart'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) cubit.clear();
  }

  void _remove(BuildContext context, CartItem item) {
    final cubit = context.read<CartCubit>();
    final removed = cubit.remove(item.lineId);
    if (removed == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${removed.product.name} removed'),
          action: SnackBarAction(
            label: 'Undo',
            textColor: AppColors.orange,
            onPressed: () => cubit.restore(removed),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) => AppScaffold(
    appBar: AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: 20,
      title: BlocSelector<CartCubit, CartState, int>(
        selector: (state) => state.count,
        builder: (_, count) => Text(
          'Your Cart ($count)',
          style: AppTextStyles.headline.copyWith(color: context.colors.text),
        ),
      ),
      actions: [
        IconButton(
          onPressed: () => _confirmClear(context),
          tooltip: 'Clear cart',
          icon: const Icon(Icons.delete_outline_rounded),
        ),
        const SizedBox(width: 8),
      ],
    ),
    body: BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        if (state.items.isEmpty) {
          return const EmptyState(
            icon: Icons.shopping_cart_outlined,
            title: 'Your cart is empty',
            message: 'Choose something from the Swag Shop to get started.',
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            for (final item in state.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _CartLine(
                  item: item,
                  onDecrement: () =>
                      context.read<CartCubit>().decrement(item.lineId),
                  onIncrement: () =>
                      context.read<CartCubit>().increment(item.lineId),
                  onDelete: () => _remove(context, item),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              'Order summary',
              style: AppTextStyles.titleMedium.copyWith(
                color: context.colors.text,
              ),
            ),
            const SizedBox(height: 8),
            InfoRow(
              label: 'Items (${state.itemCount})',
              value: '${state.totalPoints} pts',
            ),
            const Divider(),
            InfoRow(
              label: 'Estimated total',
              value: '${state.totalPoints} pts',
              valueColor: AppColors.orange,
              bold: true,
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Proceed to checkout',
              onPressed: () => context.push(AppRoutes.checkout),
            ),
          ],
        );
      },
    ),
  );
}

class _CartLine extends StatelessWidget {
  const _CartLine({
    required this.item,
    required this.onDecrement,
    required this.onIncrement,
    required this.onDelete,
  });

  final CartItem item;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: const EdgeInsets.all(12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProductArtwork(productId: item.product.id, size: 76),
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
              PointsAmount(points: item.subtotal, style: AppTextStyles.label),
              const SizedBox(height: 8),
              Row(
                children: [
                  QuantityStepper(
                    value: item.quantity,
                    max: item.product.stock,
                    onDecrement: onDecrement,
                    onIncrement: onIncrement,
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: onDelete,
                    tooltip: 'Remove ${item.product.name}',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
