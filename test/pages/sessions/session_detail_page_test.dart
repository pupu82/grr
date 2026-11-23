import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grr/api/session_api.dart';
import 'package:grr/constants/app_enums.dart';
import 'package:grr/generated/localization/app_localizations.dart';
import 'package:grr/model/auth/auth_session.dart';
import 'package:grr/model/master_data/part_type.dart';
import 'package:grr/model/master_data/team.dart';
import 'package:grr/model/session/session_detail.dart';
import 'package:grr/model/user/user.dart';
import 'package:grr/pages/sessions/session_detail_page.dart';
import 'package:grr/store/auth/auth_store.dart';
import 'package:grr/store/sessions/session_detail_store.dart';
import 'package:grr/theme/app_theme.dart';
import 'package:provider/provider.dart';

import '../../helpers/auth_fakes.dart';

class _FakeSessionApi extends SessionApi {
  _FakeSessionApi(this.detail) : super(Dio());

  final SessionDetail detail;

  @override
  Future<SessionDetail> fetchSession(String sessionId) async => detail;
}

SessionDetail _detail({SessionStatus status = SessionStatus.draft}) {
  return SessionDetail(
    id: 'uuid-session',
    token: 'SES-2026-0001',
    team: const Team(id: 3, name: 'Line 1', plantId: 1),
    partType: const PartType(id: 2, name: 'Upper'),
    sessionDate: DateTime(2026, 11, 12),
    status: status,
    responseTimeLimitMs: 90000,
    sessionSamples: const <SessionSample>[
      SessionSample(
        id: 41,
        sampleId: 5,
        code: 'SMP-0001',
        position: 1,
        answerKey: Verdict.defect,
      ),
    ],
    participants: const <SessionParticipant>[
      SessionParticipant(
        id: 7,
        user: User(
          uuid: 'uuid-inspector',
          employeeCode: 'EMP-1000',
          name: 'Siti Inspector',
        ),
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

Widget _app({required AuthStore auth, SessionDetail? detail}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthStore>.value(value: auth),
      ChangeNotifierProvider<SessionDetailStore>.value(
        value: SessionDetailStore(api: _FakeSessionApi(detail ?? _detail())),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const SessionDetailPage(sessionId: 'uuid-session'),
    ),
  );
}

void main() {
  testWidgets('shows the answer key to an admin', (tester) async {
    await tester.pumpWidget(_app(auth: await _auth(UserRole.admin)));
    await tester.pumpAndSettle();

    expect(find.text('SMP-0001'), findsOneWidget);
    expect(find.textContaining('Kunci jawaban'), findsOneWidget);
  });

  testWidgets('never shows the answer key to an inspector', (tester) async {
    await tester.pumpWidget(_app(auth: await _auth(UserRole.inspector)));
    await tester.pumpAndSettle();

    expect(find.text('SMP-0001'), findsOneWidget);
    expect(find.textContaining('Kunci jawaban'), findsNothing);
  });

  testWidgets('offers the run action to an inspector on an active session', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        auth: await _auth(UserRole.inspector),
        detail: _detail(status: SessionStatus.inProgress),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mulai inspeksi'), findsOneWidget);
    expect(find.text('Tutup paksa'), findsNothing);
  });

  testWidgets('offers the force-close action to an admin instead', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        auth: await _auth(UserRole.admin),
        detail: _detail(status: SessionStatus.inProgress),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tutup paksa'), findsOneWidget);
    expect(find.text('Mulai inspeksi'), findsNothing);
  });

  testWidgets('offers the edit action to an admin on a draft', (tester) async {
    await tester.pumpWidget(_app(auth: await _auth(UserRole.admin)));
    await tester.pumpAndSettle();

    expect(find.text('Ubah sesi'), findsOneWidget);
  });

  testWidgets('hides the edit action outside a draft', (tester) async {
    await tester.pumpWidget(
      _app(
        auth: await _auth(UserRole.admin),
        detail: _detail(status: SessionStatus.inProgress),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ubah sesi'), findsNothing);
  });

  testWidgets('hides the edit action from a manager draft', (tester) async {
    await tester.pumpWidget(_app(auth: await _auth(UserRole.manager)));
    await tester.pumpAndSettle();

    expect(find.text('Ubah sesi'), findsNothing);
  });
}
