import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../constants/app_enums.dart';
import '../../generated/localization/app_localizations.dart';
import '../../model/report/session_summary.dart';
import '../../theme/app_theme.dart';

/// Donut chart of the session statuses returned by the backend.
///
/// It only visualizes the list returned by `GET /api/v1/sessions`; the counts
/// are not quality metrics and no rate or judgement is derived here.
class SessionStatusChart extends StatelessWidget {
  const SessionStatusChart({super.key, required this.sessions});

  final List<SessionSummary> sessions;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = AppLocalizations.of(context);

    final draft = _count(SessionStatus.draft);
    final inProgress = _count(SessionStatus.inProgress);
    final completed = _count(SessionStatus.completed);
    final unknown = sessions.where((session) => session.status == null).length;
    final total = sessions.length;

    final segments = <_StatusSegment>[
      if (draft > 0)
        _StatusSegment(
          label: l10n.sessionStatusDraft,
          value: draft,
          color: palette.textSecondary,
        ),
      if (inProgress > 0)
        _StatusSegment(
          label: l10n.sessionStatusInProgress,
          value: inProgress,
          color: palette.warning,
        ),
      if (completed > 0)
        _StatusSegment(
          label: l10n.sessionStatusCompleted,
          value: completed,
          color: palette.success,
        ),
      if (unknown > 0)
        _StatusSegment(
          label: l10n.sessionStatusUnknown,
          value: unknown,
          color: palette.border,
        ),
    ];

    return Semantics(
      label:
          '${l10n.dashboardSessionComposition}: '
          '${segments.map((segment) => '${segment.label} ${segment.value}').join(', ')}',
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.dashboardSessionComposition,
                style: AppTextStyles.sectionTitle.copyWith(
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                l10n.dashboardSessionCompositionHint,
                style: AppTextStyles.caption.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 420;
                  final chart = SizedBox(
                    height: 168,
                    width: 168,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        PieChart(
                          PieChartData(
                            startDegreeOffset: -90,
                            sectionsSpace: 3,
                            centerSpaceRadius: 54,
                            sections: [
                              for (final segment in segments)
                                PieChartSectionData(
                                  value: segment.value.toDouble(),
                                  color: segment.color,
                                  radius: 18,
                                  showTitle: false,
                                ),
                            ],
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$total',
                              style: AppTextStyles.display.copyWith(
                                fontSize: 28,
                                color: palette.textPrimary,
                              ),
                            ),
                            Text(
                              l10n.dashboardSessionTotal,
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 10,
                                letterSpacing: 0.4,
                                color: palette.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );

                  final legend = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var index = 0; index < segments.length; index++) ...[
                        if (index > 0) const SizedBox(height: AppSpacing.md),
                        _StatusLegendRow(segment: segments[index]),
                      ],
                    ],
                  );

                  if (isWide) {
                    return Row(
                      children: [
                        chart,
                        const SizedBox(width: AppSpacing.xxl),
                        Expanded(child: legend),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      Center(child: chart),
                      const SizedBox(height: AppSpacing.xl),
                      legend,
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _count(SessionStatus status) {
    return sessions.where((session) => session.status == status).length;
  }
}

class _StatusSegment {
  const _StatusSegment({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;
}

class _StatusLegendRow extends StatelessWidget {
  const _StatusLegendRow({required this.segment});

  final _StatusSegment segment;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Row(
      children: [
        Container(
          height: 10,
          width: 10,
          decoration: BoxDecoration(
            color: segment.color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            segment.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          '${segment.value}',
          style: AppTextStyles.label.copyWith(
            color: palette.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
