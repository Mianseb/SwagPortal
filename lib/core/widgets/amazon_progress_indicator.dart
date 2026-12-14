import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Amazon-inspired sign-in loader.
///
/// The supplied transparent smile asset stays fixed in the centre while the
/// navy progress arc rotates around the white disc.
class AmazonProgressIndicator extends StatefulWidget {
  const AmazonProgressIndicator({
    super.key,
    this.size = 44,
    this.backgroundColor = Colors.white,
    this.trackColor = const Color(0xFFD9E0E8),
    this.progressColor = const Color(0xFF14243B),
  });

  final double size;
  final Color backgroundColor;
  final Color trackColor;
  final Color progressColor;

  @override
  State<AmazonProgressIndicator> createState() =>
      _AmazonProgressIndicatorState();
}

class _AmazonProgressIndicatorState extends State<AmazonProgressIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Signing in',
      liveRegion: true,
      child: SizedBox.square(
        dimension: widget.size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Fixed white disc; the rotating ring is painted independently.
            DecoratedBox(
              decoration: BoxDecoration(
                color: widget.backgroundColor,
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(dimension: widget.size * 0.76),
            ),
            SizedBox.expand(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => CustomPaint(
                  painter: _ProgressRingPainter(
                    rotation: _controller.value,
                    trackColor: widget.trackColor,
                    progressColor: widget.progressColor,
                  ),
                ),
              ),
            ),
            // The transparent PNG is not rotated, stretched, or clipped.
            Image.asset(
              'assets/branding/amazon_smile_transparent.png',
              width: widget.size * 0.62,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              gaplessPlayback: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  const _ProgressRingPainter({
    required this.rotation,
    required this.trackColor,
    required this.progressColor,
  });

  final double rotation;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    if (side <= 0) return;

    final center = size.center(Offset.zero);
    final strokeWidth = side * 0.095;
    final radius = (side - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..isAntiAlias = true;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      rect,
      -math.pi / 2 + (math.pi * 2 * rotation),
      math.pi * 1.30,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) =>
      oldDelegate.rotation != rotation ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor;
}
