import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../generated/localization/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../utils/metric_format.dart';

/// Compares the two session-level agreement rates returned by the backend.
///
/// The widget only renders [allVsStandard] and [betweenAgreement]. It never
/// derives a rate or a judgement; a `null` rate is missing data and renders as
/// an empty column with the localized "not available" label.
class AgreementComparisonChart extends StatelessWidget {
  const AgreementComparisonChart({
    super.key,
    required this.allVsStandard,
    required this.betweenAgreement,
    this.height = 200,
  });

  final double? allVsStandard;
  final double? betweenAgreement;

  /// Total height of the plot. The dashboard shortens it so the bars and their
  /// axis labels stay above the fold on a phone.
  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = AppLocalizations.of(context);

    return Semantics(
      label:
          '${l10n.evaluationAllVsStandard}: '
          '${formatRate(context, allVsStandard)}. '
          '${l10n.evaluationBetweenAgreement}: '
          '${formatRate(context, betweenAgreement)}',
      child: SizedBox(
        height: height,
        child: BarChart(
          BarChartData(
            // Headroom so a 100% value label is not clipped at the top.
            maxY: 110,
            minY: 0,
            alignment: BarChartAlignment.spaceAround,
            groupsSpace: AppSpacing.xl,
            barTouchData: BarTouchData(enabled: false),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 25,
              getDrawingHorizontalLine: (_) => FlLine(
                color: palette.border.withValues(alpha: 0.8),
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 38,
                  interval: 25,
                  getTitlesWidget: (value, meta) => Text(
                    '${value.toInt()}%',
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 10,
                      color: palette.textSecondary,
                    ),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 34,
                  getTitlesWidget: (value, meta) {
                    final label = switch (value.toInt()) {
                      0 => l10n.chartAgreementStandardAxis,
                      1 => l10n.chartAgreementBetweenAxis,
                      _ => '',
                    };
                    return Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: palette.textSecondary,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            barGroups: [
              _group(
                context: context,
                x: 0,
                value: allVsStandard,
                color: palette.accent,
              ),
              _group(
                context: context,
                x: 1,
                value: betweenAgreement,
                color: palette.success,
              ),
            ],
          ),
        ),
      ),
    );
  }

  BarChartGroupData _group({
    required BuildContext context,
    required int x,
    required double? value,
    required Color color,
  }) {
    if (value == null) {
      return BarChartGroupData(x: x, barRods: const <BarChartRodData>[]);
    }

    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: value.clamp(0, 100).toDouble(),
          width: 38,
          color: color,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.sm),
          ),
          label: BarChartRodLabel(
            show: true,
            text: formatRate(context, value),
            style: AppTextStyles.label.copyWith(
              fontSize: 11,
              color: AppPalette.of(context).textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
