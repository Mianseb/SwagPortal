import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:swagportal/app/app_router.dart';

import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_radius.dart';
import 'package:swagportal/core/theme/app_spacing.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';
import 'package:swagportal/core/widgets/amazon_progress_indicator.dart';
import 'package:swagportal/core/widgets/app_button.dart';
import 'package:swagportal/core/widgets/app_scaffold.dart';
import 'package:swagportal/features/auth/presentation/auth_bloc.dart';
import 'package:swagportal/features/auth/presentation/widgets/login_brand_header.dart';
import 'package:swagportal/l10n/app_strings.dart';

/// Responsive employee sign-in screen for iOS and Android.
/// Authentication remains owned by [AuthBloc]; this page only collects input
/// and renders the resulting authentication state.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _showPassword = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthBloc>().add(
      AuthSubmitted(email: _username.text.trim(), password: _password.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppScaffold(
      dark: isDark,
      safeArea: false,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [
                    Color(0xFF121824),
                    Color(0xFF1E2640),
                    Color(0xFF081321),
                  ]
                : const [
                    Color(0xFFF8FAFD),
                    Color(0xFFEAF0F8),
                    Color(0xFFFFFFFF),
                  ],
            stops: const [0, 0.58, 1],
          ),
        ),
        child: Stack(
          children: [
            if (isDark) const Positioned.fill(child: _LoginBackdrop()),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxHeight < 700;
                  return SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.lg,
                      compact ? AppSpacing.lg : AppSpacing.xxl,
                      AppSpacing.lg,
                      AppSpacing.xl + bottomInset,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight:
                            (constraints.maxHeight -
                                    (compact ? AppSpacing.lg : AppSpacing.xxl) -
                                    AppSpacing.xl)
                                .clamp(0.0, double.infinity)
                                .toDouble(),
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              LoginBrandHeader(compact: compact),
                              SizedBox(
                                height: compact
                                    ? AppSpacing.loginWelcomeToFormCompact
                                    : AppSpacing.loginWelcomeToForm,
                              ),
                              BlocConsumer<AuthBloc, AuthState>(
                                listener: (context, state) {
                                  if (state case AuthFailureState(
                                    :final message,
                                  )) {
                                    ScaffoldMessenger.of(context)
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(
                                        SnackBar(
                                          content: Text(message),
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                  }
                                },
                                builder: (context, state) {
                                  final loading = state is AuthLoading;
                                  return AutofillGroup(
                                    child: Form(
                                      key: _formKey,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          _FieldLabel(
                                            text: context.tr('Amazon login'),
                                            color: colors.onCard,
                                          ),
                                          const SizedBox(height: AppSpacing.xs),
                                          _LoginTextField(
                                            controller: _username,
                                            hint: context.tr('Enter your employee login'),
                                            icon: Icons.person_outline_rounded,
                                            textInputAction:
                                                TextInputAction.next,
                                            autofillHints: const [
                                              AutofillHints.username,
                                            ],
                                            validator: (value) {
                                              if (value == null ||
                                                  value.trim().isEmpty) {
                                                return context.tr('Enter your Amazon login.');
                                              }
                                              return null;
                                            },
                                            onSubmitted: (_) =>
                                                _passwordFocus.requestFocus(),
                                          ),
                                          const SizedBox(height: AppSpacing.lg),
                                          _FieldLabel(
                                            text: context.tr('Password'),
                                            color: colors.onCard,
                                          ),
                                          const SizedBox(height: AppSpacing.xs),
                                          _LoginTextField(
                                            controller: _password,
                                            focusNode: _passwordFocus,
                                            hint: context.tr('Enter your password'),
                                            icon: Icons.lock_outline_rounded,
                                            obscureText: !_showPassword,
                                            textInputAction:
                                                TextInputAction.done,
                                            autofillHints: const [
                                              AutofillHints.password,
                                            ],
                                            suffix: IconButton(
                                              tooltip: _showPassword
                                                  ? context.tr('Hide password')
                                                  : context.tr('Show password'),
                                              onPressed: () => setState(
                                                () => _showPassword =
                                                    !_showPassword,
                                              ),
                                              icon: Icon(
                                                _showPassword
                                                    ? Icons
                                                          .visibility_off_outlined
                                                    : Icons.visibility_outlined,
                                                color: colors.muted,
                                                size: 21,
                                              ),
                                            ),
                                            validator: (value) {
                                              if (value == null ||
                                                  value.isEmpty) {
                                                return context.tr('Enter your password.');
                                              }
                                              return null;
                                            },
                                            onSubmitted: (_) {
                                              if (!loading) _submit();
                                            },
                                          ),
                                          Align(
                                            alignment:
                                                AlignmentDirectional.centerEnd,
                                            child: TextButton(
                                              onPressed: loading
                                                  ? null
                                                  : () => context.push(
                                                      AppRoutes.forgotPassword,
                                                    ),
                                              style: TextButton.styleFrom(
                                                minimumSize: const Size(48, 48),
                                                padding:
                                                    const EdgeInsetsDirectional.only(
                                                      start: 8,
                                                    ),
                                                foregroundColor: isDark
                                                    ? AppColors.skyBlue
                                                    : AppColors.blue,
                                                textStyle: AppTextStyles.caption
                                                    .copyWith(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                              child: Text(
                                                context.tr('Forgot password?'),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: AppSpacing.sm),
                                          AppButton(
                                            label: context.tr('Sign in'),
                                            loading: loading,
                                            loadingIndicator:
                                                const AmazonProgressIndicator(
                                                  size: 30,
                                                ),
                                            onPressed: loading ? null : _submit,
                                            height: 56,
                                          ),
                                          const SizedBox(height: AppSpacing.md),
                                          Text(
                                            context.tr('For authorised employees only'),
                                            textAlign: TextAlign.center,
                                            style: AppTextStyles.caption
                                                .copyWith(
                                                  color: colors.muted,
                                                  fontSize: 12,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: AppSpacing.xl),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppTextStyles.label.copyWith(
      color: color,
      fontWeight: FontWeight.w700,
    ),
  );
}

class _LoginTextField extends StatelessWidget {
  const _LoginTextField({
    required this.controller,
    required this.hint,
    required this.icon,
    required this.textInputAction,
    required this.autofillHints,
    required this.validator,
    this.focusNode,
    this.obscureText = false,
    this.suffix,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputAction textInputAction;
  final Iterable<String> autofillHints;
  final String? Function(String?) validator;
  final FocusNode? focusNode;
  final bool obscureText;
  final Widget? suffix;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      borderSide: BorderSide(color: colors.border),
    );

    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      obscureText: obscureText,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      validator: validator,
      onFieldSubmitted: onSubmitted,
      autocorrect: false,
      enableSuggestions: !obscureText,
      keyboardAppearance: isDark ? Brightness.dark : Brightness.light,
      style: AppTextStyles.body.copyWith(color: colors.text, fontSize: 15),
      cursorColor: AppColors.orange,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTextStyles.body.copyWith(
          color: colors.muted,
          fontSize: 14,
        ),
        prefixIcon: Icon(icon, color: colors.muted, size: 21),
        suffixIcon: suffix,
        filled: true,
        fillColor: colors.card,
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.lg,
        ),
        border: outline,
        enabledBorder: outline,
        focusedBorder: outline.copyWith(
          borderSide: const BorderSide(color: AppColors.orange, width: 1.5),
        ),
        errorBorder: outline.copyWith(
          borderSide: const BorderSide(color: AppColors.red),
        ),
        focusedErrorBorder: outline.copyWith(
          borderSide: const BorderSide(color: AppColors.red, width: 1.5),
        ),
      ),
    );
  }
}

class _LoginBackdrop extends StatelessWidget {
  const _LoginBackdrop();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      painter: const _BackdropPainter(),
      child: const SizedBox.expand(),
    ),
  );
}

class _BackdropPainter extends CustomPainter {
  const _BackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Restrained ambient lighting keeps the login form readable while giving
    // the background the premium navy, blue, and amber finish from the design.
    _drawGlow(
      canvas,
      size,
      center: Offset(size.width * 0.12, size.height * 0.08),
      radius: size.width * 0.8,
      color: const Color(0xFF0878D1),
      opacity: 0.12,
    );
    _drawGlow(
      canvas,
      size,
      center: Offset(size.width * 1.02, size.height * 0.42),
      radius: size.width * 0.56,
      color: const Color(0xFFFF9A24),
      opacity: 0.055,
    );
    _drawGlow(
      canvas,
      size,
      center: Offset(size.width * 0.86, size.height * 0.98),
      radius: size.width * 0.72,
      color: const Color(0xFF075BB0),
      opacity: 0.08,
    );

    // Fine curved light ribbons sit close to the edges, never behind the
    // main text or form fields where they could reduce contrast.
    _drawRibbon(
      canvas,
      color: const Color(0xFF168BFF),
      opacity: 0.42,
      blur: 5,
      pathBuilder: (path) => path
        ..moveTo(-size.width * 0.12, size.height * 0.16)
        ..cubicTo(
          size.width * 0.18,
          size.height * 0.08,
          size.width * 0.29,
          size.height * 0.025,
          size.width * 0.43,
          -size.height * 0.04,
        ),
    );
    _drawRibbon(
      canvas,
      color: const Color(0xFF168BFF),
      opacity: 0.2,
      blur: 0,
      pathBuilder: (path) => path
        ..moveTo(-size.width * 0.1, size.height * 0.19)
        ..cubicTo(
          size.width * 0.16,
          size.height * 0.1,
          size.width * 0.3,
          size.height * 0.035,
          size.width * 0.44,
          -size.height * 0.035,
        ),
    );
    _drawRibbon(
      canvas,
      color: const Color(0xFFFFA52D),
      opacity: 0.38,
      blur: 6,
      pathBuilder: (path) => path
        ..moveTo(size.width * 1.08, size.height * 0.19)
        ..cubicTo(
          size.width * 0.94,
          size.height * 0.25,
          size.width * 0.91,
          size.height * 0.31,
          size.width * 1.04,
          size.height * 0.37,
        ),
    );
    _drawRibbon(
      canvas,
      color: const Color(0xFFFFA52D),
      opacity: 0.2,
      blur: 0,
      pathBuilder: (path) => path
        ..moveTo(size.width * 1.08, size.height * 0.19)
        ..cubicTo(
          size.width * 0.94,
          size.height * 0.25,
          size.width * 0.91,
          size.height * 0.31,
          size.width * 1.04,
          size.height * 0.37,
        ),
    );
    _drawRibbon(
      canvas,
      color: const Color(0xFFFFA52D),
      opacity: 0.2,
      blur: 5,
      pathBuilder: (path) => path
        ..moveTo(size.width * 1.08, size.height * 0.84)
        ..cubicTo(
          size.width * 0.83,
          size.height * 0.91,
          size.width * 0.91,
          size.height * 0.94,
          size.width * 0.7,
          size.height * 1.04,
        ),
    );
    _drawRibbon(
      canvas,
      color: const Color(0xFFFFA52D),
      opacity: 0.14,
      blur: 0,
      pathBuilder: (path) => path
        ..moveTo(size.width * 1.08, size.height * 0.84)
        ..cubicTo(
          size.width * 0.83,
          size.height * 0.91,
          size.width * 0.91,
          size.height * 0.94,
          size.width * 0.7,
          size.height * 1.04,
        ),
    );
  }

  void _drawGlow(
    Canvas canvas,
    Size size, {
    required Offset center,
    required double radius,
    required Color color,
    required double opacity,
  }) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: opacity),
          color.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawRect(Offset.zero & size, paint);
  }

  void _drawRibbon(
    Canvas canvas, {
    required Color color,
    required double opacity,
    required double blur,
    required Path Function(Path) pathBuilder,
  }) {
    final path = pathBuilder(Path());
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = blur > 0 ? 2.8 : 1.2
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: opacity);
    if (blur > 0) {
      paint.maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter oldDelegate) => false;
}
