import 'package:flutter/material.dart';

/// Corporate dark-teal backdrop shared by the authentication and dashboard
/// screens.
///
/// The gradient and the subtle grid are decorative only; the [child] keeps the
/// full height and width of the screen.
class BrandBackdrop extends StatelessWidget {
  const BrandBackdrop({super.key, required this.child});

  /// Gradient colors of the brand backdrop.
  static const List<Color> gradientColors = <Color>[
    Color(0xFF0C4644),
    Color(0xFF147572),
  ];

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: gradientColors,
        ),
      ),
      child: CustomPaint(painter: const BrandGridPainter(), child: child),
    );
  }
}

/// Paints the faint white grid used by [BrandBackdrop].
class BrandGridPainter extends CustomPainter {
  const BrandGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = 1.0;

    const double horizontalSpacing = 38.0;
    for (double y = 0; y <= size.height; y += horizontalSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    const double verticalSpacing = 42.0;
    for (double x = 0; x <= size.width; x += verticalSpacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
