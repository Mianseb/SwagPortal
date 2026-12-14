import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:swagportal/app/app_router.dart';
import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_radius.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';
import 'package:swagportal/core/widgets/app_widgets.dart';
import 'package:swagportal/features/cart/presentation/cart_cubit.dart';
import 'package:swagportal/features/auth/domain/user.dart';
import 'package:swagportal/features/auth/presentation/auth_bloc.dart';
import 'package:swagportal/features/checkout/presentation/checkout_cubit.dart';
import 'package:swagportal/features/checkout/presentation/widgets/checkout_stepper.dart';
import 'package:swagportal/features/points/presentation/points_cubit.dart';

enum _CheckoutStep { pickup, review }

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  _CheckoutStep _step = _CheckoutStep.pickup;
  static const String _defaultWorkSite = 'SNN5 - FC (Dublin, IE)';

  void _onCheckoutState(BuildContext context, CheckoutState state) {
    switch (state) {
      case CheckoutSuccess(:final result):
        context.read<CartCubit>().clear();
        unawaited(context.read<PointsCubit>().load());
        context.go(AppRoutes.orderPlaced, extra: result.order);
      case CheckoutFailure(:final message):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: context.colors.error,
          ),
        );
      case CheckoutIdle() || CheckoutSubmitting():
        break;
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<CheckoutCubit, CheckoutState>(
        listener: _onCheckoutState,
        builder: (context, checkout) {
          final submitting = checkout is CheckoutSubmitting;
          final cart = context.watch<CartCubit>().state;
          final onReview = _step == _CheckoutStep.review;
          final employee = context.select<AuthBloc, User?>(
            (bloc) => switch (bloc.state) {
              AuthAuthenticated(:final user) => user,
              _ => null,
            },
          );
          final workSite = employee?.site.trim().isNotEmpty == true
              ? employee!.site
              : _defaultWorkSite;

          return PopScope(
            canPop: !onReview && !submitting,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop && onReview && !submitting) {
                setState(() => _step = _CheckoutStep.pickup);
              }
            },
            child: AppScaffold(
              appBar: AppBar(
                automaticallyImplyLeading: false,
                leading: IconButton(
                  onPressed: submitting
                      ? null
                      : () => onReview
                            ? setState(() => _step = _CheckoutStep.pickup)
                            : context.pop(),
                  tooltip: 'Back',
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                ),
              ),
              bottomBar: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: AppButton(
                  label: onReview
                      ? 'Place order - ${cart.totalPoints} pts'
                      : 'Continue',
                  loading: submitting,
                  onPressed: cart.items.isEmpty
                      ? null
                      : onReview
                      ? () => unawaited(
                          context.read<CheckoutCubit>().submit(
                            items: cart.items,
                            pickupLocation: workSite,
                          ),
                        )
                      : () => setState(() => _step = _CheckoutStep.review),
                ),
              ),
              body: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                children: [
                  CheckoutStepper(current: onReview ? 2 : 1),
                  const SizedBox(height: 24),
                  if (onReview)
                    _ReviewStep(workSite: workSite)
                  else
                    _PickupStep(workSite: workSite),
                ],
              ),
            ),
          );
        },
      );
}

class _PickupStep extends StatelessWidget {
  const _PickupStep({required this.workSite});
  final String workSite;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Collect from your work site',
        style: AppTextStyles.title.copyWith(color: context.colors.text),
      ),
      const SizedBox(height: 4),
      Text(
        'Your reward will be prepared for collection at your assigned Amazon site.',
        style: AppTextStyles.caption.copyWith(color: context.colors.muted),
      ),
      const SizedBox(height: 18),
      SurfaceCard(
        padding: const EdgeInsets.all(16),
        borderColor: AppColors.orange,
        borderWidth: 1.4,
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.orange.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.warehouse_rounded,
                color: AppColors.orange,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your assigned work site',
                    style: AppTextStyles.caption.copyWith(
                      color: context.colors.muted,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    workSite,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Collection location',
                    style: AppTextStyles.tiny.copyWith(color: AppColors.green),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.check_circle_rounded,
              color: AppColors.orange,
              size: 23,
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.blue.withValues(alpha: .10),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.notifications_active_outlined,
              size: 19,
              color: AppColors.blue,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'We’ll notify you when your order is ready. Collect it from your assigned site and follow the instructions in the order update.',
                style: AppTextStyles.caption.copyWith(
                  color: context.colors.muted,
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _ReviewStep extends StatelessWidget {
  const _ReviewStep({required this.workSite});

  final String workSite;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartCubit>().state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Review your order',
          style: AppTextStyles.title.copyWith(color: context.colors.text),
        ),
        const SizedBox(height: 16),
        for (final item in cart.items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SurfaceCard(
              child: Row(
                children: [
                  ProductArtwork(productId: item.product.id, size: 52),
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
                        Text(
                          [?item.variant, 'Qty ${item.quantity}'].join(' · '),
                          style: AppTextStyles.caption.copyWith(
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
        const SizedBox(height: 8),
        Text(
          'Pickup location',
          style: AppTextStyles.titleMedium.copyWith(color: context.colors.text),
        ),
        const SizedBox(height: 8),
        SurfaceCard(
          child: Row(
            children: [
              const Icon(Icons.location_on_rounded, color: AppColors.blue),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workSite,
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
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
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Divider(),
        InfoRow(
          label: 'Estimated total',
          value: '${cart.totalPoints} pts',
          valueColor: AppColors.orange,
          bold: true,
        ),
      ],
    );
  }
}
