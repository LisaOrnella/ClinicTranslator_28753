import 'package:flutter/material.dart';

/// Screen-size breakpoints (Material 3 window size classes).
class Breakpoints {
  Breakpoints._();

  /// Tablets in landscape, laptops, desktop browsers.
  static const double expanded = 900;

  /// Large tablets in portrait, small browser windows.
  static const double medium = 600;

  static bool isExpanded(BuildContext context) => MediaQuery.sizeOf(context).width >= expanded;
  static bool isMedium(BuildContext context) => MediaQuery.sizeOf(context).width >= medium;
}

/// Centres a page and limits its width so content does not stretch across a
/// wide browser or tablet window. On phones it changes nothing.
class ResponsiveBody extends StatelessWidget {
  const ResponsiveBody({super.key, required this.child, this.maxWidth = 720});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
