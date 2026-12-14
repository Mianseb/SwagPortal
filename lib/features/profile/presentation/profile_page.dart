
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:swagportal/app/app_router.dart';
import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_spacing.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';
import 'package:swagportal/core/widgets/app_widgets.dart';
import 'package:swagportal/features/auth/domain/user.dart';
import 'package:swagportal/features/auth/presentation/auth_bloc.dart';
import 'package:swagportal/features/points/presentation/points_cubit.dart';
import 'package:swagportal/features/settings/presentation/locale_cubit.dart';
import 'package:swagportal/l10n/app_strings.dart';

class ProfilePage extends StatelessWidget {
const ProfilePage({super.key});

@override
Widget build(BuildContext context) {
final user = context.select<AuthBloc, User?>(
(bloc) => switch (bloc.state) {
AuthAuthenticated(:final user) => user,
_ => null,
},
);
final balance = context.select<PointsCubit, int?>(
(cubit) => switch (cubit.state) {
PointsSuccess(:final balance) => balance,
_ => null,
},
);

return StatusBarStyle(
lightIcons: false,
child: SafeArea(
bottom: false,
child: ListView(
padding: const EdgeInsets.fromLTRB(
20,
16,
20,
AppSpacing.navClearance,
),
children: [
Text(
context.tr('Profile'),
style: AppTextStyles.headline.copyWith(
color: context.colors.text,
),
),
const SizedBox(height: 16),
SurfaceCard(
padding: const EdgeInsets.all(14),
child: Row(
children: [
UserAvatar(name: user?.displayName ?? '', radius: 28),
const SizedBox(width: 14),
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
user?.displayName ?? '',
style: AppTextStyles.titleMedium,
maxLines: 1,
overflow: TextOverflow.ellipsis,
),
if (user?.username.isNotEmpty ?? false) ...[
const SizedBox(height: 4),
Text(
'@${user!.username}',
style: AppTextStyles.tiny.copyWith(
color: context.colors.muted,
),
maxLines: 1,
overflow: TextOverflow.ellipsis,
),
],
],
),
),
],
),
),
const SizedBox(height: 16),
SurfaceCard(
padding: EdgeInsets.zero,
child: Column(
children: [
_ProfileRow(
icon: Icons.star_rounded,
iconColor: AppColors.orange,
title: context.tr('Your Balance'),
trailing: balance == null ? '—' : '$balance pts',
),
_ProfileRow(
icon: Icons.person_outline_rounded,
title: context.tr('Account Information'),
onTap: () => context.push(AppRoutes.account),
),
_ProfileRow(
icon: Icons.notifications_none_rounded,
title: context.tr('Notifications'),
onTap: () => context.push(AppRoutes.notifications),
),
BlocBuilder<LocaleCubit, LocaleState>(
builder: (context, state) => _ProfileRow(
icon: Icons.language_rounded,
title: context.tr('Language'),
trailing: state.language.name,
onTap: () => _showLanguageDialog(context),
),
),
_ProfileRow(
icon: Icons.tune_rounded,
title: context.tr('Preferences'),
onTap: () => context.push(AppRoutes.preferences),
),
_ProfileRow(
icon: Icons.help_outline_rounded,
title: context.tr('Help & Support'),
onTap: () => context.push(AppRoutes.help),
),
_ProfileRow(
icon: Icons.info_outline_rounded,
title: context.tr('About SwagHub'),
onTap: () => context.push(AppRoutes.about),
showDivider: user?.isOperator ?? false,
),
if (user?.isOperator ?? false)
_ProfileRow(
icon: Icons.qr_code_scanner_rounded,
title: context.tr('Operator Mode'),
showDivider: false,
onTap: () => context.push(AppRoutes.operator),
),
],
),
),
const SizedBox(height: 12),
SurfaceCard(
padding: EdgeInsets.zero,
child: _ProfileRow(
icon: Icons.logout_rounded,
iconColor: AppColors.red,
title: context.tr('Sign out'),
titleColor: AppColors.red,
showChevron: false,
showDivider: false,
onTap: () => _confirmSignOut(context),
),
),
],
),
),
);
}
}


Future<void> _confirmSignOut(BuildContext context) async {
final colors = context.colors;
final shouldSignOut = await showDialog<bool>(
context: context,
barrierColor: Colors.black.withValues(alpha: 0.68),
builder: (dialogContext) => Dialog(
backgroundColor: Colors.transparent,
insetPadding: const EdgeInsets.symmetric(horizontal: 28),
child: Container(
padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
decoration: BoxDecoration(
color: colors.card,
borderRadius: BorderRadius.circular(24),
border: Border.all(color: colors.border),
boxShadow: [
BoxShadow(
color: Colors.black.withValues(alpha: 0.45),
blurRadius: 32,
offset: const Offset(0, 16),
),
],
),
child: Column(
mainAxisSize: MainAxisSize.min,
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
children: [
Container(
width: 48,
height: 48,
decoration: BoxDecoration(
color: AppColors.orange.withValues(alpha: 0.12),
shape: BoxShape.circle,
),
child: const Icon(
Icons.logout_rounded,
color: AppColors.orange,
size: 24,
),
),
const SizedBox(width: 16),
Expanded(
child: Text(
context.tr('Sign out?'),
style: AppTextStyles.titleLarge.copyWith(
color: colors.text,
fontWeight: FontWeight.w700,
),
),
),
],
),
const SizedBox(height: 16),
Text(
context.tr('Are you sure you want to sign out of your account?'),
style: AppTextStyles.bodyMedium.copyWith(
color: colors.muted,
height: 1.45,
),
),
const SizedBox(height: 24),
Row(
children: [
Expanded(
child: OutlinedButton(
onPressed: () => Navigator.of(dialogContext).pop(false),
style: OutlinedButton.styleFrom(
foregroundColor: colors.text,
side: BorderSide(color: colors.border),
minimumSize: const Size.fromHeight(50),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(14),
),
),
child: Text(
context.tr('Cancel'),
style: const TextStyle(fontWeight: FontWeight.w600),
),
),
),
const SizedBox(width: 12),
Expanded(
child: FilledButton(
onPressed: () => Navigator.of(dialogContext).pop(true),
style: FilledButton.styleFrom(
backgroundColor: AppColors.orange,
foregroundColor: const Color(0xFF071A33),
minimumSize: const Size.fromHeight(50),
elevation: 0,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(14),
),
),
child: Text(
context.tr('Sign out'),
style: const TextStyle(fontWeight: FontWeight.w700),
),
),
),
],
),
],
),
),
),
);

if (shouldSignOut == true && context.mounted) {
context.read<AuthBloc>().add(AuthSignedOut());
}
}

Future<void> _showLanguageDialog(BuildContext context) async {
final colors = context.colors;
final localeCubit = context.read<LocaleCubit>();
final currentCode = localeCubit.state.language.code;

await showDialog<void>(
context: context,
barrierColor: Colors.black.withValues(alpha: 0.68),
builder: (dialogContext) => Dialog(
backgroundColor: Colors.transparent,
insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
child: Container(
constraints: const BoxConstraints(maxHeight: 680),
decoration: BoxDecoration(
color: colors.card,
borderRadius: BorderRadius.circular(24),
border: Border.all(color: colors.border),
boxShadow: [
BoxShadow(
color: Colors.black.withValues(alpha: 0.45),
blurRadius: 32,
offset: const Offset(0, 16),
),
],
),
child: Column(
mainAxisSize: MainAxisSize.min,
children: [
Padding(
padding: const EdgeInsets.fromLTRB(24, 22, 20, 18),
child: Row(
children: [
Container(
width: 44,
height: 44,
decoration: BoxDecoration(
color: AppColors.orange.withValues(alpha: 0.12),
shape: BoxShape.circle,
),
child: const Icon(
Icons.language_rounded,
color: AppColors.orange,
size: 23,
),
),
const SizedBox(width: 14),
Expanded(
child: Text(
context.tr('Language'),
style: AppTextStyles.titleLarge.copyWith(
color: colors.text,
fontWeight: FontWeight.w700,
),
),
),
IconButton(
tooltip: context.tr('Close'),
onPressed: () => Navigator.of(dialogContext).pop(),
icon: Icon(
Icons.close_rounded,
color: colors.muted,
),
),
],
),
),
Divider(height: 1, color: colors.border),
Flexible(
child: ListView.separated(
shrinkWrap: true,
padding: const EdgeInsets.symmetric(
horizontal: 16,
vertical: 10,
),
itemCount: AppLanguage.all.length,
separatorBuilder: (_, _) => Divider(
height: 1,
color: colors.border,
),
itemBuilder: (context, index) {
final language = AppLanguage.all[index];
final selected = language.code == currentCode;

return Material(
color: Colors.transparent,
borderRadius: BorderRadius.circular(12),
clipBehavior: Clip.antiAlias,
child: ListTile(
minVerticalPadding: 8,
contentPadding: const EdgeInsets.symmetric(horizontal: 8),
leading: Icon(
Icons.language_rounded,
color: selected
? AppColors.orange
    : colors.muted,
),
title: Text(
language.name,
style: TextStyle(
color: selected
? colors.text
    : colors.muted,
fontWeight:
selected ? FontWeight.w600 : FontWeight.w400,
),
),
trailing: selected
? const Icon(
Icons.check_rounded,
color: AppColors.orange,
)
    : null,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(12),
),
onTap: () async {
await localeCubit.setLanguage(language);
if (dialogContext.mounted) {
Navigator.of(dialogContext).pop();
}
},
),
);
},
),
),
],
),
),
),
);
}

class _ProfileRow extends StatelessWidget {
const _ProfileRow({
required this.icon,
required this.title,
this.iconColor,
this.titleColor,
this.trailing,
this.onTap,
this.showChevron = true,
this.showDivider = true,
});

final IconData icon;
final String title;
final Color? iconColor;
final Color? titleColor;
final String? trailing;
final VoidCallback? onTap;
final bool showChevron;
final bool showDivider;

@override
Widget build(BuildContext context) => Column(
children: [
InkWell(
onTap: onTap,
child: Padding(
padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
child: Row(
children: [
Icon(icon, color: iconColor ?? context.colors.text, size: 22),
const SizedBox(width: 14),
Expanded(
child: Text(
title,
style: AppTextStyles.bodyMedium.copyWith(
color: titleColor ?? context.colors.text,
),
),
),
if (trailing != null)
Text(
trailing!,
style: AppTextStyles.label.copyWith(
color: context.colors.text,
),
)
else if (showChevron)
Icon(
Icons.chevron_right_rounded,
color: context.colors.muted,
size: 20,
),
],
),
),
),
if (showDivider) Divider(indent: 50, color: context.colors.border),
],
);
}


