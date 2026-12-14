abstract final class AppSpacing {
  static const xxss = 0.0;
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const huge = 40.0;

  // Login composition: named tokens communicate design intent better than
  // unexplained per-screen numeric literals.
  static const loginBrandToWelcomeCompact = 24.0;
  static const loginBrandToWelcome = 36.0;
  static const loginWelcomeToFormCompact = 24.0;
  static const loginWelcomeToForm = 32.0;

  /// Bottom padding for scrollables so content clears the floating nav bar.
  static const navClearance = 104.0;
}
