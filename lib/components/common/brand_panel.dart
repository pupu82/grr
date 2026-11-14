import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Raised content panel with rounded top corners.
///
/// It sits on the dark [BrandBackdrop] and holds the light content of the
/// authentication and dashboard screens.
class BrandPanel extends StatelessWidget {
  const BrandPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      decoration: BoxDecoration(
        color: palette.surfaceRaised,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
