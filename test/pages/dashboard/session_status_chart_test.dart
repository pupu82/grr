import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grr/constants/app_enums.dart';
import 'package:grr/generated/localization/app_localizations.dart';
import 'package:grr/model/report/session_summary.dart';
import 'package:grr/pages/dashboard/session_status_chart.dart';
import 'package:grr/theme/app_theme.dart';

SessionSummary _session(String id, SessionStatus status) {
  return SessionSummary(id: id, token: id, status: status);
}

Widget _app(Widget child) {
  return MaterialApp(
    theme: AppTheme.light(),
    locale: const Locale('id'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SingleChildScrollView(child: SizedBox(width: 360, child: child)),
    ),
  );
}

void main() {
  testWidgets('renders one donut segment per present status', (tester) async {
    await tester.pumpWidget(
      _app(
        SessionStatusChart(
          sessions: [
            _session('a', SessionStatus.inProgress),
            _session('b', SessionStatus.completed),
            _session('c', SessionStatus.completed),
            _session('d', SessionStatus.draft),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final chart = tester.widget<PieChart>(find.byType(PieChart));
    expect(chart.data.sections, hasLength(3));
    expect(
      chart.data.sections.map((s) => s.value),
      containsAll(<double>[1, 2, 1]),
    );
    expect(find.text('Komposisi sesi'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('renders an unknown segment instead of crashing', (tester) async {
    await tester.pumpWidget(
      _app(SessionStatusChart(sessions: [_session('a', SessionStatus.draft)])),
    );
    await tester.pumpAndSettle();

    final chart = tester.widget<PieChart>(find.byType(PieChart));
    expect(chart.data.sections, hasLength(1));
  });
}
