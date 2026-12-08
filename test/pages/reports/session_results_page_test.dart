import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/api/session_api.dart';
import 'package:aaa/constants/app_enums.dart';
import 'package:aaa/generated/localization/app_localizations.dart';
import 'package:aaa/model/auth/auth_session.dart';
import 'package:aaa/model/report/session_report_summary.dart';
import 'package:aaa/model/report/session_results.dart';
import 'package:aaa/model/session/session_detail.dart';
import 'package:aaa/model/user/user.dart';
import 'package:aaa/pages/reports/session_results_page.dart';
import 'package:aaa/store/auth/auth_store.dart';
import 'package:aaa/store/sessions/session_results_store.dart';
import 'package:aaa/theme/app_theme.dart';
import 'package:provider/provider.dart';

import '../../helpers/auth_fakes.dart';

class _FakeSessionApi extends SessionApi {
  _FakeSessionApi(this.results) : super(Dio());

  final SessionResults results;

  @override
  Future<SessionResults> fetchResults(String sessionId) async => results;
}

SessionResults _results({bool timedOut = false}) {
  return SessionResults(
    session: const SessionReportSummary(
      id: 'uuid-session',
      token: 'SES-2026-0001',
      status: SessionStatus.completed,
      samplesCount: 1,
      participantsCount: 1,
    ),
    samples: const <SessionSample>[
      SessionSample(
        id: 41,
        sampleId: 5,
        code: 'SMP-0001',
        position: 1,
        answerKey: Verdict.good,
      ),
    ],
    participants: <SessionResultsParticipant>[
      SessionResultsParticipant(
        id: 7,
        user: const User(
          uuid: 'uuid-inspector',
          employeeCode: 'EMP-1000',
          name: 'Siti Inspector',
        ),
        resultsCount: 1,
        timedOutCount: timedOut ? 1 : 0,
        isComplete: true,
        results: <SessionResult>[
          SessionResult(
            id: 77,
            sessionSampleId: 41,
            position: 1,
            outcome: timedOut
                ? SessionOutcome.timedOut
                : SessionOutcome.answered,
            verdict: timedOut ? null : Verdict.defect,
            responseTimeMs: 15240,
            answeredAt: DateTime.utc(2026, 11, 12, 8, 15, 12),
          ),
        ],
      ),
    ],
  );
}

Future<AuthStore> _auth(UserRole role) async {
  final store = AuthStore(
    api: FakeAuthApi(),
    storage: InMemorySessionStorage()
      ..storedSession = AuthSession(
        token: 'token-1',
        user: User(
          uuid: 'uuid-user',
          employeeCode: 'EMP-0001',
          name: 'Signed in user',
          role: role,
          status: AccountStatus.active,
        ),
      ),
  );
  await store.restoreSession();
  return store;
}

Widget _app({required AuthStore auth, required SessionResults results}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthStore>.value(value: auth),
      ChangeNotifierProvider<SessionResultsStore>.value(
        value: SessionResultsStore(api: _FakeSessionApi(results)),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const SessionResultsPage(sessionId: 'uuid-session'),
    ),
  );
}

void main() {
  testWidgets('shows the answer key and verdict to an admin', (tester) async {
    await tester.pumpWidget(
      _app(auth: await _auth(UserRole.admin), results: _results()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hasil inspeksi'), findsOneWidget);
    expect(find.text('SMP-0001'), findsOneWidget);
    expect(find.text('Dijawab'), findsOneWidget);
    expect(find.text('Keputusan: Cacat'), findsOneWidget);
    expect(find.text('Kunci jawaban: Baik'), findsOneWidget);
    expect(find.text('1 hasil tersimpan'), findsOneWidget);
  });

  testWidgets('never shows the answer key to an inspector', (tester) async {
    await tester.pumpWidget(
      _app(auth: await _auth(UserRole.inspector), results: _results()),
    );
    await tester.pumpAndSettle();

    expect(find.text('SMP-0001'), findsOneWidget);
    expect(find.text('Keputusan: Cacat'), findsOneWidget);
    expect(find.textContaining('Kunci jawaban'), findsNothing);
  });

  testWidgets('renders a timeout without a verdict', (tester) async {
    await tester.pumpWidget(
      _app(
        auth: await _auth(UserRole.manager),
        results: _results(timedOut: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Waktu habis'), findsWidgets);
    expect(find.textContaining('Keputusan:'), findsNothing);
    expect(find.text('1 waktu habis'), findsOneWidget);
  });

  testWidgets('explains an empty results payload', (tester) async {
    await tester.pumpWidget(
      _app(auth: await _auth(UserRole.admin), results: const SessionResults()),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Belum ada hasil tersimpan. Sesi draf atau sesi yang belum dimulai '
        'tidak memiliki hasil.',
      ),
      findsOneWidget,
    );
  });
}
