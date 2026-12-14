import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:swagportal/app/app_router.dart';
import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_radius.dart';
import 'package:swagportal/core/theme/app_spacing.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';
import 'package:swagportal/core/widgets/app_widgets.dart';
import 'package:swagportal/features/scan/presentation/widgets/badge_preview.dart';

enum _ScanMode { badge, search }

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  _ScanMode _mode = _ScanMode.badge;
  bool _flash = false;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StatusBarStyle(
    lightIcons: true,
    child: ColoredBox(
      color: AppColors.navy,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppTopBar(
              title: 'Employee Scan',
              dark: true,
              onBack: () => context.go(AppRoutes.home),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  0,
                  20,
                  AppSpacing.navClearance,
                ),
                children: [
                  Text(
                    'Lookup any associate by alias or employee ID',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.mutedOnDark,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _ModeSwitch(
                    mode: _mode,
                    onChanged: (mode) => setState(() => _mode = mode),
                  ),
                  const SizedBox(height: 16),
                  if (_mode == _ScanMode.badge) ...[
                    const BadgePreview(),
                    const SizedBox(height: 12),
                    Text(
                      'Align the badge within the frame',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.mutedOnDark,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _ToolButton(
                            icon: _flash
                                ? Icons.flash_on_rounded
                                : Icons.flash_off_rounded,
                            label: _flash ? 'Turn off Flash' : 'Turn on Flash',
                            onTap: () => setState(() => _flash = !_flash),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _ToolButton(
                            icon: Icons.keyboard_alt_outlined,
                            label: 'Enter Manually',
                            onTap: () =>
                                setState(() => _mode = _ScanMode.search),
                          ),
                        ),
                      ],
                    ),
                  ] else
                    TextField(
                      controller: _search,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.white,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Alias or employee ID',
                        hintStyle: AppTextStyles.body.copyWith(
                          color: AppColors.mutedOnDark,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: AppColors.white,
                        ),
                        fillColor: AppColors.navy2,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({required this.mode, required this.onChanged});

  final _ScanMode mode;
  final ValueChanged<_ScanMode> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: AppColors.navy2,
      borderRadius: BorderRadius.circular(AppRadius.md),
    ),
    child: Row(
      children: [
        _ModeTab(
          label: 'Scan Badge',
          selected: mode == _ScanMode.badge,
          onTap: () => onChanged(_ScanMode.badge),
        ),
        _ModeTab(
          label: 'Search',
          selected: mode == _ScanMode.search,
          onTap: () => onChanged(_ScanMode.search),
        ),
      ],
    ),
  );
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.blue : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Text(
            label,
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.white),
          ),
        ),
      ),
    ),
  );
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.navy2,
    borderRadius: BorderRadius.circular(AppRadius.md),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            Icon(icon, color: AppColors.white),
            const SizedBox(height: 6),
            Text(
              label,
              style: AppTextStyles.tiny.copyWith(color: AppColors.white),
            ),
          ],
        ),
      ),
    ),
  );
}
