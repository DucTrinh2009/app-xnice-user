import 'package:flutter/material.dart';

/// Keeps interactive content below the status bar / notch.
class SafeScreenBody extends StatelessWidget {
  const SafeScreenBody({
    super.key,
    required this.child,
    this.bottom = true,
    this.left = true,
    this.right = true,
    this.top = true,
  });

  final Widget child;
  final bool top;
  final bool bottom;
  final bool left;
  final bool right;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: child,
    );
  }
}

/// Top inset for full-bleed headers (e.g. gradient hero) while keeping tappable UI below status bar.
double topSafeInset(BuildContext context, {double extra = 0}) {
  return MediaQuery.paddingOf(context).top + extra;
}
