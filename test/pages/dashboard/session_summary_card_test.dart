import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/constants/app_enums.dart';
import 'package:aaa/generated/localization/app_localizations.dart';
import 'package:aaa/model/report/session_summary.dart';
import 'package:aaa/pages/dashboard/session_summary_card.dart';

Widget _app(Widget child) {
  return MaterialApp(
    locale: const Locale('id'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('renders the token and the localized session status', (
    tester,
  ) async {
    const session = SessionSummary(
      id: '6c1f0f7e-0000-0000-0000-000000000001',
      token: 'SES-2026-0001',
      status: SessionStatus.completed,
    );

    await tester.pumpWidget(_app(const SessionSummaryCard(session: session)));

    expect(find.text('SES-2026-0001'), findsOneWidget);
    expect(find.text('Selesai'), findsOneWidget);
  });

  testWidgets('hides the count chips when the backend omits the counts', (
    tester,
  ) async {
    const session = SessionSummary(
      id: '6c1f0f7e-0000-0000-0000-000000000001',
      token: 'SES-2026-0001',
      status: SessionStatus.inProgress,
    );

    await tester.pumpWidget(_app(const SessionSummaryCard(session: session)));

    expect(find.textContaining('sampel'), findsNothing);
    expect(find.textContaining('peserta'), findsNothing);
  });

  testWidgets('renders the sample and participant counts when present', (
    tester,
  ) async {
    const session = SessionSummary(
      id: '6c1f0f7e-0000-0000-0000-000000000001',
      token: 'SES-2026-0001',
      status: SessionStatus.inProgress,
      samplesCount: 20,
      participantsCount: 3,
    );

    await tester.pumpWidget(_app(const SessionSummaryCard(session: session)));

    expect(find.text('20 sampel'), findsOneWidget);
    expect(find.text('3 peserta'), findsOneWidget);
  });

  testWidgets('fits a narrow width without overflowing', (tester) async {
    const session = SessionSummary(
      id: '6c1f0f7e-0000-0000-0000-000000000001',
      token: 'SES-2026-0001',
      status: SessionStatus.completed,
      samplesCount: 120,
      participantsCount: 12,
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 300,
              child: SessionSummaryCard(session: session),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
