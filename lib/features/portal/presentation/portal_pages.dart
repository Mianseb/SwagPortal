import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_spacing.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';
import 'package:swagportal/core/widgets/app_widgets.dart';
import 'package:swagportal/features/auth/domain/user.dart';
import 'package:swagportal/features/auth/presentation/auth_bloc.dart';
import 'package:swagportal/features/points/domain/ledger_entry.dart';
import 'package:swagportal/features/points/presentation/points_cubit.dart';
import 'package:swagportal/features/settings/presentation/theme_cubit.dart';
import 'package:swagportal/features/settings/presentation/locale_cubit.dart';
import 'package:swagportal/l10n/app_strings.dart';

class PortalInfoPage extends StatelessWidget {
  const PortalInfoPage({required this.kind, super.key});
  final PortalPageKind kind;

  @override
  Widget build(BuildContext context) {
    final user = context.select<AuthBloc, User?>(
      (bloc) => bloc.state is AuthAuthenticated
          ? (bloc.state as AuthAuthenticated).user
          : null,
    );
    final data = switch (kind) {
      PortalPageKind.account => (
        'Account Information',
        'Your employee profile',
        <(IconData, String, String)>[
          (Icons.badge_outlined, 'Employee name', user?.displayName ?? '—'),
          (
            Icons.alternate_email,
            'Amazon username',
            (user?.username.isNotEmpty ?? false) ? user!.username : '—',
          ),
          (Icons.work_outline, 'Job title', user?.jobTitle ?? '—'),
          (
            Icons.supervisor_account_outlined,
            'Reporting manager',
            (user?.managerName.isNotEmpty ?? false)
                ? user!.managerName
                : 'Not provided in the demo profile',
          ),
          (Icons.location_on_outlined, 'Work location', user?.site ?? '—'),

          (Icons.fingerprint, 'Employee reference', user?.id ?? '—'),
          (Icons.verified_user_outlined, 'Account status', 'Active'),
        ],
      ),
      PortalPageKind.notifications => (
        'Notifications',
        'Recent account and rewards updates',
        <(IconData, String, String)>[
          (
            Icons.card_giftcard,
            'Rewards update',
            'Your rewards balance and allocations are shown on your Home screen.',
          ),
          (
            Icons.inventory_2_outlined,
            'Order updates',
            'Order status changes appear in My Orders.',
          ),
          (
            Icons.info_outline,
            'Stay informed',
            'This demo currently uses local sample data; push notifications are not connected.',
          ),
        ],
      ),
      PortalPageKind.preferences => (
        'Preferences',
        'Manage how the portal looks and behaves',
        <(IconData, String, String)>[
          (
            Icons.dark_mode_outlined,
            'Appearance',
            'The current SwagHub navy theme is enabled.',
          ),
          (Icons.language_outlined, 'Language', 'English'),
          (
            Icons.accessibility_new,
            'Accessibility',
            'Text scaling follows your device settings.',
          ),
        ],
      ),
      PortalPageKind.about => (
        'About SwagHub',
        'Employee rewards and recognition portal',
        <(IconData, String, String)>[
          (
            Icons.stars_rounded,
            'Purpose',
            'Browse eligible rewards and redeem your available points.',
          ),
          (
            Icons.security_outlined,
            'Privacy',
            'This sample app stores demo session data locally on this device.',
          ),
          (Icons.info_outline, 'Version', '1.0.0'),
        ],
      ),
      PortalPageKind.help => (
        'Help & Support',
        'Quick answers and support options',
        <(IconData, String, String)>[
          (
            Icons.account_balance_wallet_outlined,
            'How do points work?',
            'Your available balance is calculated from the reward ledger. Positive entries add points; purchases deduct points.',
          ),
          (
            Icons.shopping_bag_outlined,
            'How do I redeem a reward?',
            'Choose an in-stock item, select its available options, add it to your cart, then complete checkout.',
          ),
          (
            Icons.local_shipping_outlined,
            'Where is my order?',
            'Open My Orders and select an order to view its status, items and pickup details.',
          ),
          (
            Icons.storefront_outlined,
            'How do I collect an order?',
            'You’ll receive an order update when your reward is ready. Collect it from your assigned work site and follow the instructions in the notification.',
          ),
        ],
      ),
    };

    return AppScaffold(
      appBar: AppTopBar(title: context.tr(data.$1), onBack: () => context.pop()),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            context.tr(data.$2),
            style: AppTextStyles.caption.copyWith(color: context.colors.muted),
          ),
          const SizedBox(height: AppSpacing.md),
          if (kind == PortalPageKind.preferences) ...[
            const _AppearancePreference(),
            const SizedBox(height: AppSpacing.md),
          ],
          for (final item in data.$3)
            if (kind != PortalPageKind.preferences ||
                item.$2 != 'Appearance')
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: SurfaceCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(item.$1, color: AppColors.orange),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr(item.$2),
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              context.tr(item.$3),
                              style: AppTextStyles.caption.copyWith(
                                color: context.colors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          if (kind == PortalPageKind.help) ...[
            const SizedBox(height: AppSpacing.md),
            Text(context.tr('Need more help?'), style: AppTextStyles.titleMedium),
            const SizedBox(height: 6),
            Text(
              'Contact your site rewards or HR support team through your approved internal Amazon support channel. Do not share your password or one-time codes.',
              style: AppTextStyles.caption.copyWith(
                color: context.colors.muted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AppearancePreference extends StatelessWidget {
  const _AppearancePreference();

  @override
  Widget build(BuildContext context) => BlocBuilder<ThemeCubit, ThemeState>(
    builder: (context, state) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.tr('Appearance'), style: AppTextStyles.titleMedium),
          const SizedBox(height: 5),
          Text(
            context.tr('Choose how SwagHub looks on this device.'),
            style: AppTextStyles.caption.copyWith(color: context.colors.muted),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ThemeOption(
            title: context.tr('SwagHub Navy'),
            subtitle: context.tr('The original dark navy experience'),
            mode: AppThemeMode.dark,
            selected: state.mode == AppThemeMode.dark,
            preview: const [Color(0xFF061326), Color(0xFF12294A)],
          ),
          const SizedBox(height: AppSpacing.sm),
          _ThemeOption(
            title: context.tr('Clean Light'),
            subtitle: context.tr('A bright, minimal alternative'),
            mode: AppThemeMode.light,
            selected: state.mode == AppThemeMode.light,
            preview: const [Color(0xFFFFFFFF), Color(0xFFEAF0F8)],
          ),
        ],
      );
    },
  );
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.title,
    required this.subtitle,
    required this.mode,
    required this.selected,
    required this.preview,
  });

  final String title;
  final String subtitle;
  final AppThemeMode mode;
  final bool selected;
  final List<Color> preview;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.card,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.read<ThemeCubit>().setMode(mode),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.orange : context.colors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: preview,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.colors.border),
              ),
              child: Icon(
                mode == AppThemeMode.dark
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                color: mode == AppThemeMode.dark
                    ? AppColors.orange
                    : AppColors.navy,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption.copyWith(
                      color: context.colors.muted,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? AppColors.orange : context.colors.muted,
            ),
          ],
        ),
      ),
    ),
  );
}

enum PortalPageKind { account, notifications, preferences, help, about }

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  late final PageController _pageController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) => AppScaffold(
    appBar: AppTopBar(title: context.tr('Transactions'), onBack: () => context.pop()),
    body: BlocBuilder<PointsCubit, PointsState>(
      builder: (context, state) => switch (state) {
        PointsLoading() => const Center(child: CircularProgressIndicator()),
        PointsFailure(:final message) => ErrorState(
          message: message,
          onRetry: context.read<PointsCubit>().load,
        ),
        PointsSuccess(:final ledger) => _buildLedger(context, ledger),
      },
    ),
  );

  Widget _buildLedger(BuildContext context, List<LedgerEntry> ledger) {
    final earned = ledger.where((entry) {
      final points = entry.points;
      return points > 0;
    }).toList();
    final purchases = ledger.where((entry) {
      final points = entry.points;
      return points < 0;
    }).toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: _TransactionSegmentedControl(
            selectedIndex: _selectedIndex,
            onSelected: _selectTab,
          ),
        ),
        Expanded(
          child: PageView(
            controller: _pageController,
            onPageChanged: (index) => setState(() => _selectedIndex = index),
            physics: const BouncingScrollPhysics(),
            children: [
              _LedgerList(entries: earned, isEarned: true),
              _LedgerList(entries: purchases, isEarned: false),
            ],
          ),
        ),
      ],
    );
  }
}

class _TransactionSegmentedControl extends StatelessWidget {
  const _TransactionSegmentedControl({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      height: 60,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.tile,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border.withValues(alpha: .75)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segmentWidth = constraints.maxWidth / 2;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                left: selectedIndex * segmentWidth,
                top: 0,
                bottom: 0,
                width: segmentWidth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF3678F6), Color(0xFF2865E8)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.blue.withValues(alpha: .24),
                        blurRadius: 12,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  _SegmentButton(
                    label: 'Reward Allocation',
                    selected: selectedIndex == 0,
                    onTap: () => onSelected(0),
                  ),
                  _SegmentButton(
                    label: 'Purchase History',
                    selected: selectedIndex == 1,
                    onTap: () => onSelected(1),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            style: AppTextStyles.label.copyWith(
              color: selected ? AppColors.white : context.colors.muted,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            ),
            child: Text(label, textAlign: TextAlign.center),
          ),
        ),
      ),
    ),
  );
}

class _LedgerList extends StatelessWidget {
  const _LedgerList({required this.entries, required this.isEarned});
  final List<LedgerEntry> entries;
  final bool isEarned;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return EmptyState(
        title: isEarned ? 'No rewards yet' : 'No purchases yet',
        message: isEarned
            ? 'Your reward allocations will appear here.'
            : 'Your redeemed rewards will appear here.',
      );
    }
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final entry = entries[index];
        final points = entry.points;
        final positive = points > 0;
        return SurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: positive
                      ? AppColors.blue.withValues(alpha: .16)
                      : AppColors.orange.withValues(alpha: .16),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  positive ? Icons.star_rounded : Icons.shopping_bag_rounded,
                  color: positive ? AppColors.blue : AppColors.orange,
                  size: 27,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title,
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      entry.description,
                      style: AppTextStyles.caption.copyWith(
                        color: context.colors.muted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      MaterialLocalizations.of(context)
                          .formatMediumDate(entry.createdAt),
                      style: AppTextStyles.tiny.copyWith(
                        color: context.colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${positive ? '+' : ''}${entry.points} pts',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: positive ? AppColors.green : AppColors.red,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
