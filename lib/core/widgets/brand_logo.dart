import 'package:flutter/material.dart';

/// Renders the approved Amazon Swag wordmark at a predictable, bounded width.
///
/// Pass [width] when a layout has a deliberate size; otherwise the logo uses
/// the available width while respecting the screen and tablet size limits.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.width});

  final double? width;

  static const String _darkAssetPath =
      'assets/branding/amazon_swag_splash_logo.png';
  static const String _lightAssetPath =
      'assets/branding/amazon_swag_splash_logo_light.png';
  static const double _aspectRatio = 2172 / 724;
  static const double _screenWidthFactor = 0.45;
  static const double _maximumWidth = 360;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final maxWidth = (screenWidth * _screenWidthFactor)
        .clamp(0.0, _maximumWidth)
        .toDouble();

    return LayoutBuilder(
      builder: (context, constraints) {
        final parentWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : screenWidth;
        final requestedWidth = width ?? parentWidth;
        final logoWidth = requestedWidth.clamp(0.0, maxWidth).toDouble();

        final assetPath = Theme.of(context).brightness == Brightness.light
            ? _lightAssetPath
            : _darkAssetPath;

        return Center(
          child: Semantics(
            label: 'Amazon Swag',
            image: true,
            child: Image.asset(
              assetPath,
              width: logoWidth,
              height: logoWidth / _aspectRatio,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              excludeFromSemantics: true,
            ),
          ),
        );
      },
    );
  }
}
