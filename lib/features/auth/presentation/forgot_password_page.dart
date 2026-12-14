import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:swagportal/app/app_router.dart';
import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_radius.dart';
import 'package:swagportal/core/theme/app_spacing.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';
import 'package:swagportal/core/widgets/app_scaffold.dart';
import 'package:swagportal/core/widgets/brand_logo.dart';
import 'package:swagportal/l10n/app_strings.dart';

/// Password-recovery UI. The actual recovery service will be connected when
/// the official employee API is available.
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _employeeLoginController = TextEditingController();

  @override
  void dispose() {
    _employeeLoginController.dispose();
    super.dispose();
  }

  void _continue() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            context.tr('Password recovery will be available when the employee recovery service is connected.'),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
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
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Keep navigation in the screen's top-left header area.
              // It is deliberately outside the centered, scrollable content.
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpacing.lg,
                  top: AppSpacing.sm,
                  end: AppSpacing.lg,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Material(
                    color: colors.tile,
                    shape: CircleBorder(
                      side: BorderSide(color: colors.border, width: 1),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go(AppRoutes.login);
                          }
                        },
                        tooltip: context.tr('Back to sign in'),
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          color: colors.text,
                          size: 23,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.xl,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const BrandLogo(width: 290),
                              const SizedBox(height: AppSpacing.xxl),
                              Container(
                                padding: const EdgeInsets.all(AppSpacing.lg),
                                decoration: BoxDecoration(
                                  color: colors.card,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.xl,
                                  ),
                                  border: Border.all(color: colors.border),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: isDark ? 0.16 : 0.06,
                                      ),
                                      blurRadius: 28,
                                      offset: const Offset(0, 12),
                                    ),
                                  ],
                                ),
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        context.tr('Reset your password'),
                                        style: AppTextStyles.title.copyWith(
                                          color: colors.text,
                                          fontSize: 22,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      Text(
                                        context.tr('Enter your Amazon login and we’ll guide you through the password recovery process.'),
                                        style: AppTextStyles.body.copyWith(
                                          color: colors.muted,
                                          height: 1.45,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.xl),
                                      Text(
                                        context.tr('AMAZON LOGIN'),
                                        style: AppTextStyles.label.copyWith(
                                          color: colors.text,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.35,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      TextFormField(
                                        controller: _employeeLoginController,
                                        textInputAction: TextInputAction.done,
                                        textCapitalization:
                                            TextCapitalization.none,
                                        autocorrect: false,
                                        style: AppTextStyles.body.copyWith(
                                          color: colors.text,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: context.tr(
                                            'Enter your employee login',
                                          ),
                                          hintStyle: AppTextStyles.body
                                              .copyWith(color: colors.muted),
                                          prefixIcon: Icon(
                                            Icons.person_outline_rounded,
                                            color: colors.muted,
                                          ),
                                          filled: true,
                                          fillColor: colors.tile,
                                          border: _inputBorder(colors),
                                          enabledBorder: _inputBorder(colors),
                                          focusedBorder: _inputBorder(
                                            colors,
                                            focused: true,
                                          ),
                                        ),
                                        validator: (value) {
                                          if (value == null ||
                                              value.trim().isEmpty) {
                                            return context.tr('Enter your Amazon login.');
                                          }
                                          return null;
                                        },
                                        onFieldSubmitted: (_) => _continue(),
                                      ),
                                      const SizedBox(height: AppSpacing.lg),
                                      SizedBox(
                                        height: 54,
                                        child: FilledButton(
                                          onPressed: _continue,
                                          style: FilledButton.styleFrom(
                                            backgroundColor: AppColors.orange,
                                            foregroundColor: AppColors.navy,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    AppRadius.md,
                                                  ),
                                            ),
                                          ),
                                          child: Text(
                                            context.tr('Continue'),
                                            style: AppTextStyles.button
                                                .copyWith(
                                                  color: AppColors.navy,
                                                ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      Text(
                                        context.tr('Need help? Contact your site’s Employee Resource Center (ERC).'),
                                        textAlign: TextAlign.center,
                                        style: AppTextStyles.caption.copyWith(
                                          color: colors.muted,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              TextButton(
                                onPressed: () => context.go(AppRoutes.login),
                                child: Text(
                                  context.tr('Back to sign in'),
                                  style: AppTextStyles.body.copyWith(
                                    color: isDark
                                        ? AppColors.skyBlue
                                        : AppColors.blue,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  OutlineInputBorder _inputBorder(AppColors colors, {bool focused = false}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        borderSide: BorderSide(
          color: focused ? AppColors.orange : colors.border,
          width: focused ? 1.5 : 1,
        ),
      );
}
