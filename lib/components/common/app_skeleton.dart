import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// A neutral block that reserves space while typed content is loading.
///
/// Business-agnostic and non-interactive. Callers provide a localized semantic
/// label on the surrounding skeleton layout instead of on every block.
class AppSkeleton extends StatelessWidget {
  const AppSkeleton({
    super.key,
    this.width,
    this.height = 12,
    this.radius = AppRadius.sm,
    this.color,
  }) : assert(height > 0),
       assert(radius >= 0);

  final double? width;
  final double height;
  final double radius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return ExcludeSemantics(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color ?? palette.border.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}
