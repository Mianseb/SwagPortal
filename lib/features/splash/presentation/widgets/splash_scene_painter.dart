import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:swagportal/features/splash/presentation/widgets/splash_timeline.dart';

/// Paints the curved road, the Swag packages and the Swag delivery van.
///
/// The van always loads at the same fixed point on top of the road curve.
/// Packages follow a curved route to the van's rear cargo area and are hidden
/// by the van body (the van is painted after the packages). When a package is
/// inside, the van drives away to the right along the road curve.
class SplashScenePainter extends CustomPainter {
  SplashScenePainter({
    required Animation<double> timeline,
    this.parked = false,
  }) : _timeline = timeline,
       super(repaint: timeline);

  final Animation<double> _timeline;

  /// Reduced-motion mode: a single van rests at the loading position.
  final bool parked;

  static const Curve _appearCurve = Cubic(0.2, 0.7, 0.3, 1);
  static const Curve _leaveCurve = Cubic(0.5, 0, 0.85, 0.6);
  static const Curve _packageCurve = Cubic(0.35, 0, 0.7, 0.9);

  static const Color _orange = Color(0xFFFF8C00);
  static const Color _ink = Color(0xFF0A0F1C);
  static const Color _chassis = Color(0xFF0B1C3A);

  /// Package routes in design units relative to the loading position. Each one
  /// is a cubic Bezier: start, two control points, end (inside the cargo).
  static const List<_PackageRoute> _routes = <_PackageRoute>[
    _PackageRoute(
      Offset(-173, 4),
      Offset(-115, -20),
      Offset(-65, -40),
      Offset(-17, -26),
    ),
    _PackageRoute(
      Offset(-173, 8),
      Offset(-117, -22),
      Offset(-63, -42),
      Offset(-17, -27),
    ),
    _PackageRoute(
      Offset(-173, 2),
      Offset(-113, -18),
      Offset(-67, -38),
      Offset(-17, -25),
    ),
  ];

  late final TextPainter _swagText = TextPainter(
    text: const TextSpan(
      text: 'Swag',
      style: TextStyle(
        color: Colors.white,
        fontSize: 15,
        fontWeight: FontWeight.w800,
        fontStyle: FontStyle.italic,
        height: 1,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final road = _Road(size)..paint(canvas);

    if (parked) {
      _paintVan(canvas, road, const _VanPose.parked());
      return;
    }

    final t = _timeline.value * SplashTimeline.totalSeconds;
    const cycles = SplashTimeline.cycles;

    // Packages first, so the van body occludes them as they enter.
    for (var i = 0; i < cycles.length; i++) {
      _paintPackage(canvas, road, cycles[i], _routes[i], t);
    }

    for (final cycle in cycles) {
      if (t >= cycle.vanAppears && t < cycle.vanGone) {
        _paintVan(canvas, road, _poseFor(cycle, t, road));
        break;
      }
    }
  }

  // ---------------------------------------------------------------- van pose

  _VanPose _poseFor(SplashCycle cycle, double t, _Road road) {
    final appear = _appearCurve.transform(
      ((t - cycle.vanAppears) / SplashTimeline.vanAppearSeconds)
          .clamp(0.0, 1.0)
          .toDouble(),
    );
    final leaveRaw = ((t - cycle.vanLeaves) / (cycle.vanGone - cycle.vanLeaves))
        .clamp(0.0, 1.0)
        .toDouble();
    final leave = _leaveCurve.transform(leaveRaw);

    final lineRise = ((t - (cycle.vanLeaves + 0.04)) / 0.16)
        .clamp(0.0, 1.0)
        .toDouble();
    final lineFall = ((cycle.vanGone - t) / 0.12).clamp(0.0, 1.0).toDouble();

    final pitch =
        _bump(
          t,
          cycle.vanAppears + 0.1,
          cycle.vanAppears + 0.22,
          cycle.vanAppears + 0.5,
          0.9,
        ) +
        _bump(
          t,
          cycle.vanLeaves,
          cycle.vanLeaves + 0.14,
          cycle.vanLeaves + 0.5,
          -1.4,
        );

    return _VanPose(
      roadT: 0.5 + (road.exitT - 0.5) * leave,
      opacity: appear,
      scale: 0.92 + 0.08 * appear,
      pitch: pitch * math.pi / 180,
      wheelAngle: leave * 1000 * math.pi / 180,
      bob: 0.5 + 0.5 * math.sin(t * 2 * math.pi / 0.34),
      beam: 0.56 + 0.06 * math.sin(t * 2 * math.pi / 2.4),
      lineOpacity: 0.9 * lineRise * lineFall,
      lineScale: 0.4 + 0.6 * lineRise,
    );
  }

  /// Smooth up-and-down pulse used for the subtle suspension pitch.
  static double _bump(
    double t,
    double start,
    double peak,
    double end,
    double value,
  ) {
    if (t <= start || t >= end) return 0;
    if (t < peak) {
      return value * Curves.easeInOut.transform((t - start) / (peak - start));
    }
    return value * Curves.easeInOut.transform(1 - (t - peak) / (end - peak));
  }

  // --------------------------------------------------------------------- van

  void _paintVan(Canvas canvas, _Road road, _VanPose pose) {
    final unit = road.unit;
    final anchor = road.point(pose.roadT);
    final tangent = road.tangent(pose.roadT);
    final angle = math.atan2(tangent.dy, tangent.dx);

    final fading = pose.opacity < 1;
    if (fading) {
      canvas.saveLayer(
        null,
        Paint()..color = Colors.white.withValues(alpha: pose.opacity),
      );
    }

    canvas
      ..save()
      ..translate(anchor.dx, anchor.dy)
      ..rotate(angle + pose.pitch)
      // Rests a hair above the surface, with a very subtle suspension bob.
      ..translate(0, -(1.5 * unit + pose.bob * 0.5 * unit))
      ..scale(unit * 1.08 * pose.scale)
      // Ground-contact point of the van (design units).
      ..translate(-50, -57);

    _paintVanBody(canvas, pose);

    canvas.restore();
    if (fading) canvas.restore();
  }

  void _paintVanBody(Canvas canvas, _VanPose pose) {
    if (pose.lineOpacity > 0.01) {
      final linePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2;
      void speedLine(double y, double length, Color color) {
        canvas.drawLine(
          Offset(-4 - length * pose.lineScale, y),
          Offset(-4, y),
          linePaint..color = color.withValues(alpha: pose.lineOpacity),
        );
      }

      speedLine(17, 30, _orange);
      speedLine(25, 22, const Color(0xFF8FA3BF));
      speedLine(33, 34, _orange);
    }

    // Restrained headlight beam.
    final beamColor = const Color(
      0xFFFFE9A6,
    ).withValues(alpha: 0.75 * pose.beam);
    canvas.drawPath(
      Path()
        ..moveTo(97, 34)
        ..lineTo(132, 24)
        ..lineTo(132, 45)
        ..close(),
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(97, 0),
          const Offset(132, 0),
          <Color>[beamColor, beamColor.withValues(alpha: 0)],
        ),
    );

    // Gift ribbon on the roof.
    final ribbon = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = _orange;
    canvas.drawLine(
      const Offset(22, 2),
      const Offset(44, 2),
      ribbon..strokeWidth = 4,
    );
    canvas.drawPath(
      Path()
        ..moveTo(33, 0)
        ..cubicTo(28, -8, 22, -4, 28, -1)
        ..moveTo(33, 0)
        ..cubicTo(38, -8, 44, -4, 38, -1),
      ribbon..strokeWidth = 3,
    );

    // Cargo box.
    final cargo = RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, 2, 64, 42),
      const Radius.circular(3),
    );
    canvas.drawRRect(
      cargo,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, 2),
          const Offset(0, 44),
          const <Color>[Color(0xFF2262B4), Color(0xFF123C78)],
        ),
    );

    // Swag branding on the cargo box.
    final white = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.white;
    canvas
      ..drawPath(
        Path()
          ..moveTo(32, 12)
          ..cubicTo(29, 6, 25, 8, 28, 11)
          ..moveTo(32, 12)
          ..cubicTo(35, 6, 39, 8, 36, 11),
        white..strokeWidth = 1.2,
      )
      ..drawPath(
        Path()
          ..moveTo(18, 33)
          ..quadraticBezierTo(32, 40, 46, 32),
        white..strokeWidth = 1.7,
      )
      ..drawPath(
        Path()
          ..moveTo(42, 31.5)
          ..lineTo(46.5, 31.8)
          ..lineTo(45, 36),
        white..strokeWidth = 1.5,
      );
    final baseline = _swagText.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    _swagText.paint(
      canvas,
      Offset(32 - _swagText.width / 2, 29 - baseline),
    );

    // Cab.
    canvas.drawPath(
      Path()
        ..moveTo(64, 14)
        ..lineTo(82, 14)
        ..lineTo(95, 28)
        ..lineTo(97, 44)
        ..lineTo(64, 44)
        ..close(),
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, 14),
          const Offset(0, 44),
          const <Color>[Color(0xFF1F5AA8), Color(0xFF12407C)],
        ),
    );
    canvas
      ..drawPath(
        Path()
          ..moveTo(69, 18)
          ..lineTo(81, 18)
          ..lineTo(90, 28)
          ..lineTo(69, 28)
          ..close(),
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(69, 18),
            const Offset(90, 28),
            const <Color>[Color(0xFF8EDBFF), Color(0xFF2F9BE8)],
          ),
      )
      ..drawLine(
        const Offset(66, 31),
        const Offset(72, 31),
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 1.4
          ..color = _chassis,
      );

    // Chassis, bumper and headlight.
    final chassis = Paint()..color = _chassis;
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-2, 43, 102, 5),
          const Radius.circular(2),
        ),
        chassis,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(95, 37, 5, 6),
          const Radius.circular(1.5),
        ),
        chassis,
      )
      ..drawCircle(
        const Offset(97.5, 33.5),
        2,
        Paint()..color = const Color(0xFFFFE9A6),
      );

    _paintWheel(canvas, 22, pose.wheelAngle);
    _paintWheel(canvas, 78, pose.wheelAngle);
  }

  void _paintWheel(Canvas canvas, double cx, double angle) {
    final center = Offset(cx, 48);
    canvas
      ..drawCircle(center, 9, Paint()..color = _ink)
      ..drawCircle(center, 5.2, Paint()..color = Colors.white)
      ..drawCircle(
        center + Offset(3 * math.sin(angle), -3 * math.cos(angle)),
        1.3,
        Paint()..color = _ink,
      );
  }

  // ----------------------------------------------------------------- package

  void _paintPackage(
    Canvas canvas,
    _Road road,
    SplashCycle cycle,
    _PackageRoute route,
    double t,
  ) {
    if (t < cycle.packageStarts || t >= cycle.packageEnters) return;

    final raw = (t - cycle.packageStarts) /
        (cycle.packageEnters - cycle.packageStarts);
    final travel = _packageCurve.transform(raw.clamp(0.0, 1.0).toDouble());
    final fade = ((t - cycle.packageStarts) / 0.1).clamp(0.0, 1.0).toDouble();

    final unit = road.unit;
    final origin = road.point(0.5);
    Offset at(Offset p) => origin + p * unit;
    final position = _cubic(
      at(route.start),
      at(route.control1),
      at(route.control2),
      at(route.end),
      travel,
    );

    if (fade < 1) {
      canvas.saveLayer(
        null,
        Paint()..color = Colors.white.withValues(alpha: fade),
      );
    }
    canvas
      ..save()
      ..translate(position.dx, position.dy)
      ..scale(unit * (0.85 + 0.15 * fade))
      ..translate(-12, -9);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 24, 18),
        const Radius.circular(2.5),
      ),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          const Offset(0, 18),
          const <Color>[Color(0xFF2E74D0), Color(0xFF1A4A92)],
        ),
    );
    canvas
      ..drawRect(
        const Rect.fromLTWH(10, 0, 4, 18),
        Paint()..color = _orange,
      )
      ..drawRect(
        const Rect.fromLTWH(0, 7, 24, 3.4),
        Paint()..color = _orange.withValues(alpha: 0.9),
      )
      ..drawPath(
        Path()
          ..moveTo(12, 4.4)
          ..cubicTo(8.5, -1.2, 4.5, 1.4, 8, 4.4)
          ..moveTo(12, 4.4)
          ..cubicTo(15.5, -1.2, 19.5, 1.4, 16, 4.4),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 1.8
          ..color = _orange,
      );

    canvas.restore();
    if (fade < 1) canvas.restore();
  }

  static Offset _cubic(Offset p0, Offset p1, Offset p2, Offset p3, double t) {
    final mt = 1 - t;
    return p0 * (mt * mt * mt) +
        p1 * (3 * mt * mt * t) +
        p2 * (3 * mt * t * t) +
        p3 * (t * t * t);
  }

  @override
  bool shouldRepaint(covariant SplashScenePainter oldDelegate) =>
      oldDelegate._timeline != _timeline || oldDelegate.parked != parked;
}

/// Cubic Bezier route of a package, in design units (390 px wide layout)
/// relative to the van's loading position.
class _PackageRoute {
  const _PackageRoute(this.start, this.control1, this.control2, this.end);

  final Offset start;
  final Offset control1;
  final Offset control2;
  final Offset end;
}

/// Everything that changes about the van from frame to frame.
class _VanPose {
  const _VanPose({
    required this.roadT,
    required this.opacity,
    required this.scale,
    required this.pitch,
    required this.wheelAngle,
    required this.bob,
    required this.beam,
    required this.lineOpacity,
    required this.lineScale,
  });

  const _VanPose.parked()
    : roadT = 0.5,
      opacity = 1,
      scale = 1,
      pitch = 0,
      wheelAngle = 0,
      bob = 0,
      beam = 0.56,
      lineOpacity = 0,
      lineScale = 1;

  final double roadT;
  final double opacity;
  final double scale;
  final double pitch;
  final double wheelAngle;
  final double bob;
  final double beam;
  final double lineOpacity;
  final double lineScale;
}

/// The curved road: a symmetric quadratic Bezier whose apex (t = 0.5) is the
/// fixed loading position. Positions and tangents on it drive the van.
class _Road {
  _Road(Size size) : this._(size, size.width / 390, size.height * 646 / 844);

  _Road._(this.size, this.unit, this.apexY)
    : p0 = Offset(-size.width / 3, apexY + 83.4 * unit),
      p1 = Offset(size.width / 2, apexY - 83.4 * unit),
      p2 = Offset(size.width * 4 / 3, apexY + 83.4 * unit);

  final Size size;

  /// Scale factor from the 390 px wide design to the current screen.
  final double unit;
  final double apexY;
  final Offset p0;
  final Offset p1;
  final Offset p2;

  /// Curve parameter at which the van is fully off-screen to the right.
  double get exitT =>
      ((size.width + 70 * unit - p0.dx) / (p2.dx - p0.dx))
          .clamp(0.5, 1.0)
          .toDouble();

  Offset point(double t) {
    final mt = 1 - t;
    return p0 * (mt * mt) + p1 * (2 * mt * t) + p2 * (t * t);
  }

  Offset tangent(double t) => (p1 - p0) * (2 * (1 - t)) + (p2 - p1) * (2 * t);

  void paint(Canvas canvas) {
    final surface = Path()
      ..moveTo(p0.dx, p0.dy)
      ..quadraticBezierTo(p1.dx, p1.dy, p2.dx, p2.dy);

    final fill = Path.from(surface)
      ..lineTo(p2.dx, size.height)
      ..lineTo(p0.dx, size.height)
      ..close();

    canvas
      ..drawPath(
        fill,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, apexY),
            Offset(0, size.height),
            const <Color>[
              Color(0xFF10346A),
              Color(0xFF0B2753),
              Color(0xFF071A33),
            ],
            const <double>[0, 0.35, 1],
          ),
      )
      ..drawPath(
        surface,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4 * unit
          ..color = const Color(0xFF2B66B8).withValues(alpha: 0.55),
      );
  }
}
