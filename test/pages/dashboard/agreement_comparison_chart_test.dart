import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grr/generated/localization/app_localizations.dart';
import 'package:grr/pages/dashboard/agreement_comparison_chart.dart';

Widget _app(Widget child) {
  return MaterialApp(
    locale: const Locale('id'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Center(child: SizedBox(width: 420, height: 320, child: child)),
    ),
  );
}

void main() {
  testWidgets('renders empty groups when both backend rates are null', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const AgreementComparisonChart(
          allVsStandard: null,
          betweenAgreement: null,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final chart = tester.widget<BarChart>(find.byType(BarChart));
    expect(chart.data.barGroups, hasLength(2));
    // A null rate has no population to divide by; it must never become 0.
    expect(
      chart.data.barGroups.every((group) => group.barRods.isEmpty),
      isTrue,
    );
  });

  testWidgets('renders the backend rates without recalculating them', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const AgreementComparisonChart(allVsStandard: 40, betweenAgreement: 80),
      ),
    );
    await tester.pumpAndSettle();

    final chart = tester.widget<BarChart>(find.byType(BarChart));
    final standard = chart.data.barGroups[0].barRods.single;
    final between = chart.data.barGroups[1].barRods.single;

    expect(standard.toY, 40);
    expect(between.toY, 80);
    expect(standard.label.show, isTrue);
    expect(standard.label.text, endsWith('%'));
  });

  testWidgets('keeps a single null rate as an empty column', (tester) async {
    await tester.pumpWidget(
      _app(
        const AgreementComparisonChart(
          allVsStandard: null,
          betweenAgreement: 65,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final chart = tester.widget<BarChart>(find.byType(BarChart));
    expect(chart.data.barGroups[0].barRods, isEmpty);
    expect(chart.data.barGroups[1].barRods.single.toY, 65);
  });
}
