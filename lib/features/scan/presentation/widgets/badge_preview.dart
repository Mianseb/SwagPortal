import 'package:flutter/material.dart';

import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_radius.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';

/// Viewfinder placeholder: a badge inside orange corner brackets.
///
/// Replace the inner [_Badge] with a live camera preview (for example
/// `mobile_scanner`) when wiring up real scanning.
class BadgePreview extends StatelessWidget {
  const BadgePreview({super.key});

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: .98,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF2A3F63), Color(0xFF0E1B30)],
              ),
            ),
          ),
          const Center(child: _Badge()),
          Padding(
            padding: const EdgeInsets.all(18),
            child: CustomPaint(painter: _BracketPainter()),
          ),
        ],
      ),
    ),
  );
}

class _Badge extends StatelessWidget {
  const _Badge();

  @override
  Widget build(BuildContext context) => Container(
    width: 150,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(AppRadius.md),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 6,
          decoration: BoxDecoration(
            color: AppColors.navy3,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(height: 10),
        const CircleAvatar(
          radius: 28,
          backgroundColor: Color(0xFFE5EAF2),
          child: Icon(Icons.person_rounded, size: 36, color: AppColors.navy3),
        ),
        const SizedBox(height: 8),
        Text(
          'Amazon',
          style: AppTextStyles.label.copyWith(color: AppColors.navy),
        ),
        Text(
          'Employee',
          style: AppTextStyles.tiny.copyWith(color: AppColors.navy3),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 34,
          width: double.infinity,
          child: CustomPaint(painter: _BarcodePainter()),
        ),
      ],
    ),
  );
}

class _BarcodePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.navy;
    var x = 0.0;
    var i = 0;
    while (x < size.width) {
      final w = 1.0 + (i * 7 % 3);
      canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), paint);
      x += w + 1.5 + (i * 5 % 2);
      i++;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BracketPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.orange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    const len = 34.0;
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0, len)
      ..lineTo(0, 0)
      ..lineTo(len, 0)
      ..moveTo(w - len, 0)
      ..lineTo(w, 0)
      ..lineTo(w, len)
      ..moveTo(w, h - len)
      ..lineTo(w, h)
      ..lineTo(w - len, h)
      ..moveTo(len, h)
      ..lineTo(0, h)
      ..lineTo(0, h - len);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
