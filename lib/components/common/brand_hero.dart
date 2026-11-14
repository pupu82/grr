import 'package:flutter/material.dart';

/// Hero block shown on the dark brand backdrop.
///
/// Mirrors the authentication screens: a light-teal eyebrow, a white headline
/// and a soft white subtitle. An optional [child] is rendered below the text,
/// for example the identity chips of the dashboard.
class BrandHero extends StatelessWidget {
  const BrandHero({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.child,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: const TextStyle(
            color: Color(0xFFB2E2DF),
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w800,
            height: 1.15,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.88),
            fontSize: 13.5,
            height: 1.35,
          ),
        ),
        if (child != null) ...[const SizedBox(height: 16), child!],
      ],
    );
  }
}
