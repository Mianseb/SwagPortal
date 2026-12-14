import 'package:flutter/material.dart';

import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';
import 'package:swagportal/core/widgets/status_bar_style.dart';

/// Page scaffold. Set [dark] for full-bleed navy pages (login, scan, operator).
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.body,
    super.key,
    this.dark = false,
    this.appBar,
    this.bottomBar,
    this.safeArea = true,
  });

  final Widget body;
  final bool dark;
  final PreferredSizeWidget? appBar;
  final Widget? bottomBar;
  final bool safeArea;

  @override
  Widget build(BuildContext context) => StatusBarStyle(
    lightIcons: dark,
    child: Scaffold(
      backgroundColor: dark ? AppColors.navy : null,
      appBar: appBar,
      body: safeArea ? SafeArea(bottom: bottomBar == null, child: body) : body,
      bottomNavigationBar: bottomBar == null
          ? null
          : SafeArea(top: false, child: bottomBar!),
    ),
  );
}

/// Simple top bar: optional back button, title, optional trailing actions.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    required this.title,
    super.key,
    this.onBack,
    this.actions = const [],
    this.centerTitle = true,
    this.dark = false,
  });

  final String title;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final bool centerTitle;
  final bool dark;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final fg = dark ? AppColors.white : Theme.of(context).colorScheme.onSurface;
    return AppBar(
      backgroundColor: dark ? AppColors.navy : null,
      foregroundColor: fg,
      centerTitle: centerTitle,
      automaticallyImplyLeading: false,
      leading: onBack == null
          ? null
          : IconButton(
              onPressed: onBack,
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            ),
      title: Text(title, style: AppTextStyles.titleMedium.copyWith(color: fg)),
      actions: actions,
    );
  }
}
