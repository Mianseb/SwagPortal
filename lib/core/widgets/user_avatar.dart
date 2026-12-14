import 'package:flutter/material.dart';

import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';

/// Circular avatar showing the person's initials.
class UserAvatar extends StatelessWidget {
  const UserAvatar({required this.name, super.key, this.radius = 22});

  final String name;
  final double radius;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+'))
      ..removeWhere((part) => part.isEmpty);
    if (parts.isEmpty) return '?';
    final first = parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: radius,
    backgroundColor: AppColors.blue,
    child: Text(
      _initials,
      style: AppTextStyles.label.copyWith(
        color: AppColors.white,
        fontSize: radius * .7,
      ),
    ),
  );
}
