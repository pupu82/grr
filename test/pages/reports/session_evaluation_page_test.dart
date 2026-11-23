import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grr/api/session_api.dart';
import 'package:grr/constants/app_enums.dart';
import 'package:grr/generated/localization/app_localizations.dart';
import 'package:grr/model/auth/auth_session.dart';
import 'package:grr/model/report/session_agreement.dart';
import 'package:grr/model/report/session_evaluation_result.dart';
import 'package:grr/model/report/session_report_summary.dart';
import 'package:grr/model/user/user.dart';
import 'package:grr/pages/reports/session_evaluation_page.dart';
import 'package:grr/store/auth/auth_store.dart';
import 'package:grr/store/sessions/session_evaluation_store.dart';
import 'package:grr/theme/app_theme.dart';
import 'package:provider/provider.dart';

import '../../helpers/auth_fakes.dart';

class _FakeSessionApi extends SessionApi {
  _FakeSessionApi(this.result) : super(Dio());

  final SessionEvaluationResult result;

  @override
  Future<SessionEvaluationResult> fetchEvaluation(String sessionId) async =>
      result;
}

SessionEvaluationResult _result() {
  final participant = EvaluationParticipant(
    participantId: 7,
    user: const User(
      uuid: 'uuid-inspector',
      employeeCode: 'EMP-1000',
      name: 'Siti Inspector',
    ),
    isComplete: true,
  );
  const agreement = SessionAgreement(
    participantsCompared: 2,
    comparedSamples: 10,
    excludedSamples: 0,
    betweenAgreement: 90,
    allVsStandard: 80,
    judgement: Judgement.marginal,
  );

  return SessionEvaluationResult(
    session: const SessionReportSummary(
      id: 'uuid-session',
      token: 'SES-2026-0001',
      status: SessionStatus.completed,
      samplesCount: 20,
      participantsCount: 2,
    ),
    participants: <EvaluationParticipant>[participant],
    agreement: agreement,
    partTypes: <EvaluationPartType>[
      EvaluationPartType(
        partTypeId: 2,
        partTypeName: 'Upper',
        isPrimary: true,
        samplesCount: 12,
        participants: <EvaluationParticipant>[participant],
        agreement: agreement,
      ),
      EvaluationPartType(
        partTypeId: 7,
        partTypeName: 'Lower',
        isPrimary: false,
        samplesCount: 8,
        agreement: const SessionAgreement(comparedSamples: 8),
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

Widget _app({
  required AuthStore auth,
  required SessionEvaluationResult result,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthStore>.value(value: auth),
      ChangeNotifierProvider<SessionEvaluationStore>.value(
        value: SessionEvaluationStore(api: _FakeSessionApi(result)),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const SessionEvaluationPage(sessionId: 'uuid-session'),
    ),
  );
}

void main() {
  testWidgets('shows the per-part-type breakdown to a manager', (tester) async {
    await tester.pumpWidget(
      _app(auth: await _auth(UserRole.manager), result: _result()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Evaluasi per tipe part'), findsOneWidget);
    expect(find.text('Upper'), findsOneWidget);
    expect(find.text('Lower'), findsOneWidget);
    expect(find.text('Utama'), findsOneWidget);
    expect(find.text('Kesesuaian sesi'), findsNWidgets(3));
    expect(find.text('Siti Inspector'), findsNWidgets(2));
  });

  testWidgets('does not request or display evaluations for an inspector', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(auth: await _auth(UserRole.inspector), result: _result()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Evaluasi per tipe part'), findsNothing);
    expect(find.text('Upper'), findsNothing);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
  });
}
