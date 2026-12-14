import 'package:flutter/material.dart';

/// Central colour definitions for Swag Hub.
///
/// Theme-dependent colours live on the [AppColors] extension instance
/// (`context.colors`). Brand constants that never change between themes
/// (the navy hero surfaces, the Amazon orange, status colours) are static.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primary,
    required this.accent,
    required this.background,
    required this.surface,
    required this.card,
    required this.tile,
    required this.onCard,
    required this.text,
    required this.muted,
    required this.border,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
  });

  // Theme-dependent instance colours.
  final Color primary;
  final Color accent;
  final Color background;
  final Color surface;
  final Color card;

  /// Soft grey tile behind product artwork and icon chips.
  final Color tile;
  final Color onCard;
  final Color text;
  final Color muted;
  final Color border;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;

  // Brand palette (theme independent).
  static const Color navyDeep = Color(0xFF061326);
  static const Color navy = Color(0xFF0B1F3A);
  static const Color navy2 = Color(0xFF12294A);
  static const Color navy3 = Color(0xFF1B3358);
  static const Color navySoft = Color(0xFF1B2A41);
  static const Color navyBorder = Color(0xFF27406A);

  static const Color orange = Color(0xFFFF9900);
  static const Color orangeSoft = Color(0xFFFFF1DB);
  static const Color blue = Color(0xFF2B6CF3);
  static const Color blueSoft = Color(0xFFE7F0FF);
  static const Color skyBlue = Color(0xFF4FB3FF);
  static const Color cyan = Color(0xFF06B6D4);
  static const Color green = Color(0xFF16A34A);
  static const Color greenSoft = Color(0xFFE3F8EA);
  static const Color purple = Color(0xFF7C3AED);
  static const Color purpleSoft = Color(0xFFEFE7FF);
  static const Color red = Color(0xFFE5484D);
  static const Color redSoft = Color(0xFFFDE8E9);
  static const Color white = Color(0xFFFFFFFF);
  static const Color searchFill = Color(0xFFEFF4FB);
  static const Color mutedOnDark = Color(0xFFB8C4D6);

  // Aliases kept for older call sites.
  static const Color softGreen = greenSoft;
  static const Color softBlue = blueSoft;
  static const Color ink = navy;

  static const AppColors light = AppColors(
    primary: navy,
    accent: orange,
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    tile: Color(0xFFF2F4F7),
    onCard: navy,
    text: navy,
    muted: Color(0xFF6B7788),
    border: Color(0xFFE6EAF0),
    success: green,
    warning: Color(0xFFD97706),
    error: red,
    info: blue,
  );

  static const AppColors dark = AppColors(
    primary: orange,
    accent: orange,
    background: navyDeep,
    surface: Color(0xFF0F2038),
    card: Color(0xFF12253F),
    tile: Color(0xFF16294A),
    onCard: white,
    text: white,
    muted: Color(0xFFA9B6C9),
    border: Color(0xFF24395A),
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFBBF24),
    error: Color(0xFFF87171),
    info: Color(0xFF60A5FA),
  );

  @override
  AppColors copyWith({
    Color? primary,
    Color? accent,
    Color? background,
    Color? surface,
    Color? card,
    Color? tile,
    Color? onCard,
    Color? text,
    Color? muted,
    Color? border,
    Color? success,
    Color? warning,
    Color? error,
    Color? info,
  }) => AppColors(
    primary: primary ?? this.primary,
    accent: accent ?? this.accent,
    background: background ?? this.background,
    surface: surface ?? this.surface,
    card: card ?? this.card,
    tile: tile ?? this.tile,
    onCard: onCard ?? this.onCard,
    text: text ?? this.text,
    muted: muted ?? this.muted,
    border: border ?? this.border,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    error: error ?? this.error,
    info: info ?? this.info,
  );

  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      primary: Color.lerp(primary, other.primary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      card: Color.lerp(card, other.card, t)!,
      tile: Color.lerp(tile, other.tile, t)!,
      onCard: Color.lerp(onCard, other.onCard, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      border: Color.lerp(border, other.border, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      info: Color.lerp(info, other.info, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;
}
