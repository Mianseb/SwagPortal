import 'package:flutter/material.dart';

import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';

/// Four-step progress: Cart, Pickup, Review, Confirm.
///
/// [current] is the zero-based index of the active step; earlier steps show a
/// check mark.
class CheckoutStepper extends StatelessWidget {
  const CheckoutStepper({required this.current, super.key});

  final int current;

  static const _labels = ['Cart', 'Pickup', 'Review', 'Confirm'];

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 0; i < _labels.length; i++)
        Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: _Line(active: i > 0 && i <= current)),
                  _Dot(index: i, current: current),
                  Expanded(
                    child: _Line(
                      active: i < _labels.length - 1 && i < current,
                      hidden: i == _labels.length - 1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _labels[i],
                style: AppTextStyles.tiny.copyWith(
                  color: i <= current
                      ? context.colors.text
                      : context.colors.muted,
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

class _Line extends StatelessWidget {
  const _Line({required this.active, this.hidden = false});

  final bool active;
  final bool hidden;

  @override
  Widget build(BuildContext context) => Container(
    height: 2,
    color: hidden
        ? Colors.transparent
        : (active ? AppColors.blue : context.colors.border),
  );
}

class _Dot extends StatelessWidget {
  const _Dot({required this.index, required this.current});

  final int index;
  final int current;

  @override
  Widget build(BuildContext context) {
    final done = index < current;
    final active = index == current;
    final filled = done || active;
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? AppColors.blue : context.colors.tile,
        border: active
            ? Border.all(color: AppColors.blue.withValues(alpha: .3), width: 3)
            : null,
      ),
      alignment: Alignment.center,
      child: done
          ? const Icon(Icons.check_rounded, size: 15, color: AppColors.white)
          : Text(
              '${index + 1}',
              style: AppTextStyles.tiny.copyWith(
                color: filled ? AppColors.white : context.colors.muted,
              ),
            ),
    );
  }
}
