import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// A single KPI tile used by the role dashboards.
///
/// Business-agnostic: it renders typed values and never requests data or
/// interprets backend metrics.
class DashboardKpiCard extends StatelessWidget {
  const DashboardKpiCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.caption,
    this.accent,
    this.badge,
    this.isLoading = false,
  });

  final IconData icon;
  final String label;
  final String value;

  /// Optional secondary line, for example the backend judgement label.
  final String? caption;

  /// Accent color for the icon. Defaults to the palette accent.
  final Color? accent;

  /// Optional trailing widget aligned with the icon, for example a badge.
  final Widget? badge;

  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final tint = accent ?? palette.accent;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              tint.withValues(alpha: 0.10),
              palette.surfaceRaised.withValues(alpha: 0),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 36,
                    width: 36,
                    decoration: BoxDecoration(
                      color: tint.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(icon, size: 20, color: tint),
                  ),
                  const Spacer(),
                  if (badge != null) Flexible(child: badge!),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              if (isLoading)
                _ValuePlaceholder(color: palette.border)
              else
                Semantics(
                  label: '$label: $value',
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.display.copyWith(
                      fontSize: 26,
                      color: palette.textPrimary,
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              if (caption != null) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  caption!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: palette.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Lays out KPI cards in a responsive grid.
///
/// Three columns on wide screens, two on tablets and one on narrow phones.
/// Every card in a row keeps the same height.
class DashboardKpiGrid extends StatelessWidget {
  const DashboardKpiGrid({
    super.key,
    required this.children,
    this.spacing = AppSpacing.md,
  });

  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 720
            ? 3
            : width >= 420
            ? 2
            : 1;

        final rows = <Widget>[];
        for (var start = 0; start < children.length; start += columns) {
          if (start > 0) {
            rows.add(SizedBox(height: spacing));
          }
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var index = 0; index < columns; index++) ...[
                    if (index > 0) SizedBox(width: spacing),
                    Expanded(
                      child: start + index < children.length
                          ? children[start + index]
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          );
        }

        return Column(children: rows);
      },
    );
  }
}

class _ValuePlaceholder extends StatelessWidget {
  const _ValuePlaceholder({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      width: 80,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
    );
  }
}
