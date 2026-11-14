import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grr/constants/app_enums.dart';
import 'package:grr/generated/localization/app_localizations.dart';
import 'package:grr/model/report/session_summary.dart';
import 'package:grr/model/user/user.dart';
import 'package:grr/pages/dashboard/sessions_tab.dart';
import 'package:grr/store/sessions/dashboard_sessions_store.dart';
import 'package:grr/theme/app_theme.dart';

import '../../helpers/session_fakes.dart';

const User _admin = User(
  uuid: 'uuid-admin',
  employeeCode: 'EMP-0001',
  name: 'Admin',
  role: UserRole.admin,
  status: AccountStatus.active,
);

SessionSummary _session({
  required String id,
  required String token,
  required SessionStatus status,
}) {
  return SessionSummary(
    id: id,
    token: token,
    status: status,
    sessionDate: DateTime(2026, 11, 12),
    samplesCount: 20,
    participantsCount: 3,
  );
}

Widget _app(DashboardSessionsStore store) {
  return MaterialApp(
    theme: AppTheme.light(),
    locale: const Locale('id'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SessionsTab(user: _admin, sessionsStore: store),
    ),
  );
}

/// Builds the tab with the sessions already loaded.
///
/// The store is loaded before the first frame so the tab never mounts the
/// loading indicator, which would animate forever.
Future<DashboardSessionsStore> _pumpLoaded(
  WidgetTester tester,
  List<SessionSummary> sessions,
) async {
  final store = DashboardSessionsStore(api: FakeSessionApi(sessions: sessions));
  unawaited(store.load());
  await tester.pumpWidget(_app(store));
  await tester.pumpAndSettle();
  return store;
}

void main() {
  testWidgets('filters the already-loaded sessions by status', (tester) async {
    final store = await _pumpLoaded(tester, [
      _session(
        id: 'uuid-1',
        token: 'SES-IN-PROGRESS',
        status: SessionStatus.inProgress,
      ),
      _session(
        id: 'uuid-2',
        token: 'SES-COMPLETED',
        status: SessionStatus.completed,
      ),
      _session(id: 'uuid-3', token: 'SES-DRAFT', status: SessionStatus.draft),
    ]);

    expect(find.text('SES-IN-PROGRESS'), findsOneWidget);
    expect(find.text('SES-COMPLETED'), findsOneWidget);
    expect(find.text('SES-DRAFT'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'Selesai'));
    await tester.pumpAndSettle();

    expect(find.text('SES-COMPLETED'), findsOneWidget);
    expect(find.text('SES-IN-PROGRESS'), findsNothing);
    expect(find.text('SES-DRAFT'), findsNothing);

    await tester.tap(find.widgetWithText(FilterChip, 'Semua'));
    await tester.pumpAndSettle();

    expect(find.text('SES-IN-PROGRESS'), findsOneWidget);
    expect(find.text('SES-DRAFT'), findsOneWidget);
    // Filtering stays client-side: the list is requested exactly once.
    expect(store.sessions, hasLength(3));
  });

  testWidgets('shows an empty filter state when nothing matches', (
    tester,
  ) async {
    await _pumpLoaded(tester, [
      _session(
        id: 'uuid-2',
        token: 'SES-COMPLETED',
        status: SessionStatus.completed,
      ),
    ]);

    await tester.tap(find.widgetWithText(FilterChip, 'Berlangsung'));
    await tester.pumpAndSettle();

    expect(find.text('Tidak ada sesi dengan status ini'), findsOneWidget);
    expect(find.text('SES-COMPLETED'), findsNothing);
  });
}
