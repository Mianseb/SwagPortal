import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Sets status-bar icon brightness for the page below it.
class StatusBarStyle extends StatelessWidget {
  const StatusBarStyle({
    required this.lightIcons,
    required this.child,
    super.key,
  });

  /// `true` for pages with a dark background at the top.
  final bool lightIcons;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: (lightIcons ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
        .copyWith(statusBarColor: Colors.transparent),
    child: child,
  );
}
