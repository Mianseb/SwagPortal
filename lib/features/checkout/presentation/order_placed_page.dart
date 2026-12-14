import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:swagportal/app/app_router.dart';
import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_radius.dart';
import 'package:swagportal/core/theme/app_spacing.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';
import 'package:swagportal/core/widgets/app_widgets.dart';
import 'package:swagportal/features/orders/domain/order.dart';

class OrderPlacedPage extends StatelessWidget {
  const OrderPlacedPage({required this.order, super.key});

  final Order order;

  /// Distance from the top safe-area edge to the centre of the success check
  /// (list top padding 56 + half of the 92 px check badge).
  static const double _checkCenterY = 56 + 46;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = context.colors;
    final pageBackground = isDark ? AppColors.navy : colors.background;
    final pageText = isDark ? AppColors.white : colors.text;

    return StatusBarStyle(
      lightIcons: isDark,
      child: Container(
        color: pageBackground,
        child: Stack(
          children: [
            SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  24,
                  56,
                  24,
                  AppSpacing.navClearance,
                ),
                children: [
                  Center(
                    child: Container(
                      width: 92,
                      height: 92,
                      decoration: BoxDecoration(
                        color: AppColors.green,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.green.withValues(alpha: .45),
                            blurRadius: 28,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: AppColors.white,
                        size: 56,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Order placed!',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.display.copyWith(
                      color: pageText,
                      fontSize: 30,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your order #${order.id} has been\nsuccessfully placed.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body.copyWith(
                      color: pageText.withValues(alpha: .9),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Column(
                      children: [
                        _SummaryRow(
                          leading: const StarBadge(size: 36),
                          label: 'Estimated points',
                          value: '${order.totalPoints} pts',
                          valueColor: AppColors.orange,
                        ),
                        const SizedBox(height: 14),
                        _SummaryRow(
                          leading: Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              color: AppColors.blue,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.location_on_rounded,
                              color: AppColors.white,
                              size: 20,
                            ),
                          ),
                          label: 'Pickup location',
                          value: order.pickupLocation,
                          detail: 'Your assigned collection site',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppButton(
                    label: 'View order details',
                    onPressed: () =>
                        context.go(AppRoutes.transaction, extra: order),
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    label: 'Continue shopping',
                    variant: isDark
                        ? AppButtonVariant.outlinedOnDark
                        : AppButtonVariant.outlined,
                    onPressed: () => context.go(AppRoutes.shop),
                  ),
                ],
              ),
            ),
            Positioned.fill(
              child: _ConfettiBurst(
                originY: MediaQuery.paddingOf(context).top + _checkCenterY,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.leading,
    required this.label,
    required this.value,
    this.valueColor,
    this.detail,
  });

  final Widget leading;
  final String label;
  final String value;
  final String? detail;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      leading,
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.light.muted,
              ),
            ),
            Text(
              value,
              style: AppTextStyles.titleMedium.copyWith(
                color: valueColor ?? AppColors.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (detail != null)
              Text(
                detail!,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.light.muted,
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

/// Firework-style confetti: the existing small pieces burst outward from the
/// success check, then fall with gravity, rotate and fade out.
class _ConfettiBurst extends StatefulWidget {
  const _ConfettiBurst({required this.originY});

  /// Vertical centre of the success check, in logical pixels from the top.
  final double originY;

  @override
  State<_ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<_ConfettiBurst>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 1900);
  static const _count = 28;

  late final AnimationController _controller;
  late final List<_ConfettiPiece> _pieces;

  @override
  void initState() {
    super.initState();
    final random = math.Random(7);
    _pieces = List.generate(_count, (i) {
      final angle = random.nextDouble() * 2 * math.pi;
      final speed = 170 + random.nextDouble() * 430;
      return _ConfettiPiece(
        color: _ConfettiPainter.colors[i % _ConfettiPainter.colors.length],
        vx: math.cos(angle) * speed,
        vy: math.sin(angle) * speed - 120,
        drag: 2.2 + random.nextDouble() * 1.6,
        gravity: 620 + random.nextDouble() * 520,
        sway: (random.nextDouble() - 0.5) * 60,
        swayFrequency: 2 + random.nextDouble() * 3,
        rotation: random.nextDouble() * math.pi,
        spin: (random.nextDouble() - 0.5) * 16,
        delay: random.nextDouble() * 0.06,
        startRadius: 50 + random.nextDouble() * 14,
      );
    });
    _controller = AnimationController(vsync: this, duration: _duration)
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: RepaintBoundary(
        child: LayoutBuilder(
          builder: (context, constraints) => CustomPaint(
            size: constraints.biggest,
            painter: _ConfettiPainter(
              progress: _controller,
              pieces: _pieces,
              origin: Offset(constraints.maxWidth / 2, widget.originY),
              totalSeconds: _duration.inMilliseconds / 1000,
            ),
          ),
        ),
      ),
    );
  }
}

class _ConfettiPiece {
  const _ConfettiPiece({
    required this.color,
    required this.vx,
    required this.vy,
    required this.drag,
    required this.gravity,
    required this.sway,
    required this.swayFrequency,
    required this.rotation,
    required this.spin,
    required this.delay,
    required this.startRadius,
  });

  final Color color;
  final double vx;
  final double vy;
  final double drag;
  final double gravity;
  final double sway;
  final double swayFrequency;
  final double rotation;
  final double spin;
  final double delay;
  final double startRadius;
}

/// Paints the confetti pieces for the current animation progress.
class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({
    required this.progress,
    required this.pieces,
    required this.origin,
    required this.totalSeconds,
  }) : super(repaint: progress);

  static const colors = [
    AppColors.orange,
    AppColors.blue,
    AppColors.green,
    AppColors.skyBlue,
    AppColors.red,
  ];

  final Animation<double> progress;
  final List<_ConfettiPiece> pieces;
  final Offset origin;
  final double totalSeconds;
  final Paint _paint = Paint()..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    final p = progress.value;
    final elapsed = p * totalSeconds;
    final fade =
        1 - Curves.easeIn.transform(((p - 0.55) / 0.45).clamp(0.0, 1.0));
    if (fade <= 0) return;

    for (final piece in pieces) {
      final t = elapsed - piece.delay;
      if (t <= 0) continue;

      final burst = (1 - math.exp(-piece.drag * t)) / piece.drag;
      final direction = Offset(piece.vx, piece.vy);
      final length = direction.distance == 0 ? 1.0 : direction.distance;
      final start = direction / length * piece.startRadius;

      final x =
          origin.dx +
              start.dx +
              piece.vx * burst +
              math.sin(t * piece.swayFrequency) * piece.sway * (t / totalSeconds);
      final y =
          origin.dy + start.dy + piece.vy * burst + 0.5 * piece.gravity * t * t;

      final opacity = fade * (t / 0.05).clamp(0.0, 1.0);
      if (opacity <= 0) continue;

      _paint.color = piece.color.withValues(alpha: opacity);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(piece.rotation + piece.spin * t)
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: 5, height: 11),
            const Radius.circular(1.5),
          ),
          _paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => false;
}