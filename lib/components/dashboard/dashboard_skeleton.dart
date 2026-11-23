import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../common/app_skeleton.dart';
import 'dashboard_kpi_card.dart';

enum _DashboardSkeletonLayout { overview, evaluation, list }

/// Placeholder that mirrors the shape of the dashboard while its typed data
/// loads. It never displays or derives business values.
class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton.overview({super.key, required this.semanticLabel})
    : _layout = _DashboardSkeletonLayout.overview;

  const DashboardSkeleton.evaluation({super.key, required this.semanticLabel})
    : _layout = _DashboardSkeletonLayout.evaluation;

  const DashboardSkeleton.list({super.key, required this.semanticLabel})
    : _layout = _DashboardSkeletonLayout.list;

  /// Localized description announced while the placeholder is visible.
  final String semanticLabel;
  final _DashboardSkeletonLayout _layout;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: switch (_layout) {
          _DashboardSkeletonLayout.overview => _overviewChildren(),
          _DashboardSkeletonLayout.evaluation => _evaluationChildren(),
          _DashboardSkeletonLayout.list => _listChildren(),
        },
      ),
    );
  }

  List<Widget> _overviewChildren() {
    return const [
      _SkeletonCompositionCard(),
      SizedBox(height: AppSpacing.xl),
      DashboardKpiGrid(
        children: [_SkeletonKpiCard(), _SkeletonKpiCard(), _SkeletonKpiCard()],
      ),
      SizedBox(height: AppSpacing.xl),
      _SkeletonSectionHeader(),
      SizedBox(height: AppSpacing.md),
      _SkeletonSessionCard(),
      SizedBox(height: AppSpacing.md),
      _SkeletonSessionCard(),
    ];
  }

  List<Widget> _evaluationChildren() {
    return const [
      _SkeletonEvaluationCard(),
      SizedBox(height: AppSpacing.xl),
      DashboardKpiGrid(
        children: [_SkeletonKpiCard(), _SkeletonKpiCard(), _SkeletonKpiCard()],
      ),
    ];
  }

  List<Widget> _listChildren() {
    return const [
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          _SkeletonFilterChip(),
          _SkeletonFilterChip(),
          _SkeletonFilterChip(),
          _SkeletonFilterChip(),
        ],
      ),
      SizedBox(height: AppSpacing.lg),
      _SkeletonSessionCard(),
      SizedBox(height: AppSpacing.md),
      _SkeletonSessionCard(),
      SizedBox(height: AppSpacing.md),
      _SkeletonSessionCard(),
      SizedBox(height: AppSpacing.md),
      _SkeletonSessionCard(),
    ];
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: child,
      ),
    );
  }
}

class _SkeletonCompositionCard extends StatelessWidget {
  const _SkeletonCompositionCard();

  @override
  Widget build(BuildContext context) {
    return const _SkeletonCard(
      child: SizedBox(
        height: 180,
        child: Row(
          children: [
            AppSkeleton(width: 132, height: 132, radius: 100),
            SizedBox(width: AppSpacing.xl),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppSkeleton(width: double.infinity, height: 12),
                  AppSkeleton(width: 190, height: 12),
                  AppSkeleton(width: 150, height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonEvaluationCard extends StatelessWidget {
  const _SkeletonEvaluationCard();

  @override
  Widget build(BuildContext context) {
    return const _SkeletonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSkeleton(width: 120, height: 10),
          SizedBox(height: AppSpacing.xs),
          AppSkeleton(width: 180, height: 20),
          SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                AppSkeleton(width: 28, height: 54, radius: AppRadius.sm),
                AppSkeleton(width: 28, height: 84, radius: AppRadius.sm),
                AppSkeleton(width: 28, height: 66, radius: AppRadius.sm),
                AppSkeleton(width: 28, height: 96, radius: AppRadius.sm),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppSkeleton(width: 110, height: 28),
              AppSkeleton(width: 110, height: 28),
              AppSkeleton(width: 140, height: 28),
            ],
          ),
        ],
      ),
    );
  }
}

class _SkeletonKpiCard extends StatelessWidget {
  const _SkeletonKpiCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Row(
              children: [
                AppSkeleton(width: 36, height: 36, radius: AppRadius.md),
                Spacer(),
                AppSkeleton(width: 44, height: 20),
              ],
            ),
            SizedBox(height: AppSpacing.lg),
            AppSkeleton(width: 90, height: 26),
            SizedBox(height: AppSpacing.xs),
            AppSkeleton(width: 140, height: 12),
          ],
        ),
      ),
    );
  }
}

class _SkeletonSectionHeader extends StatelessWidget {
  const _SkeletonSectionHeader();

  @override
  Widget build(BuildContext context) {
    return const AppSkeleton(width: 160, height: 18);
  }
}

class _SkeletonSessionCard extends StatelessWidget {
  const _SkeletonSessionCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Row(
              children: [
                Expanded(child: AppSkeleton(height: 16)),
                SizedBox(width: AppSpacing.sm),
                AppSkeleton(width: 72, height: 24),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            AppSkeleton(width: 130, height: 12),
            SizedBox(height: AppSpacing.md),
            Row(
              children: [
                AppSkeleton(width: 100, height: 12),
                Spacer(),
                AppSkeleton(width: 80, height: 32),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonFilterChip extends StatelessWidget {
  const _SkeletonFilterChip();

  @override
  Widget build(BuildContext context) {
    return const AppSkeleton(width: 68, height: 32);
  }
}
