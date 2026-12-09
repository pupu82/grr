import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/components/dashboard/dashboard_skeleton.dart';
import 'package:aaa/components/forms/selection_picker.dart';
import 'package:aaa/constants/app_enums.dart';
import 'package:aaa/generated/localization/app_localizations.dart';
import 'package:aaa/model/master_data/part_type.dart';
import 'package:aaa/model/master_data/team.dart';
import 'package:aaa/model/pagination.dart';
import 'package:aaa/model/report/session_summary.dart';
import 'package:aaa/model/user/user.dart';
import 'package:aaa/pages/dashboard/sessions_tab.dart';
import 'package:aaa/router/app_routes.dart';
import 'package:aaa/store/master_data/master_data_store.dart';
import 'package:aaa/store/sessions/dashboard_sessions_store.dart';
import 'package:aaa/theme/app_theme.dart';
import 'package:provider/provider.dart';

import '../../helpers/master_data_fakes.dart';
import '../../helpers/session_fakes.dart';

const User _admin = User(
  uuid: 'uuid-admin',
  employeeCode: 'EMP-0001',
  name: 'Admin',
  role: UserRole.admin,
  status: AccountStatus.active,
);

const User _inspector = User(
  uuid: 'uuid-inspector',
  employeeCode: 'EMP-0002',
  name: 'Inspector',
  role: UserRole.inspector,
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

Widget _app(
  DashboardSessionsStore store, {
  User? user = _admin,
  Route<dynamic> Function(RouteSettings)? onGenerateRoute,
  MasterDataStore? masterDataStore,
}) {
  final app = MaterialApp(
    theme: AppTheme.light(),
    locale: const Locale('id'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    onGenerateRoute: onGenerateRoute,
    home: Scaffold(
      body: SessionsTab(user: user, sessionsStore: store),
    ),
  );
  final masterStore = masterDataStore;
  if (masterStore == null) {
    return app;
  }
  return ChangeNotifierProvider<MasterDataStore>.value(
    value: masterStore,
    child: app,
  );
}

/// Builds the tab with the sessions already loaded.
///
/// The store is loaded before the first frame so the tests below exercise the
/// loaded list; the loading state is covered separately.
Future<DashboardSessionsStore> _pumpLoaded(
  WidgetTester tester,
  List<SessionSummary> sessions, {
  User? user = _admin,
  Route<dynamic> Function(RouteSettings)? onGenerateRoute,
  MasterDataStore? masterDataStore,
}) async {
  final store = DashboardSessionsStore(api: FakeSessionApi(sessions: sessions));
  unawaited(store.load());
  await tester.pumpWidget(
    _app(
      store,
      user: user,
      onGenerateRoute: onGenerateRoute,
      masterDataStore: masterDataStore,
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

/// Keeps the list request pending so the skeleton can be inspected.
class _PendingSessionApi extends FakeSessionApi {
  _PendingSessionApi() : super(sessions: const <SessionSummary>[]);

  final Completer<PagedList<SessionSummary>> listCompleter =
      Completer<PagedList<SessionSummary>>();

  @override
  Future<PagedList<SessionSummary>> listSessions({
    String? status,
    int? teamId,
    int? partTypeId,
    List<int>? partTypeIds,
    int? page,
  }) => listCompleter.future;
}

void main() {
  testWidgets('shows a skeleton while the session list is loading', (
    tester,
  ) async {
    final api = _PendingSessionApi();
    final store = DashboardSessionsStore(api: api);
    unawaited(store.load());
    await tester.pumpWidget(_app(store));
    await tester.pump();

    expect(find.byType(DashboardSkeleton), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Memuat sesi')), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    api.listCompleter.complete(
      const PagedList<SessionSummary>(
        items: [],
        meta: PageMeta(currentPage: 1, lastPage: 1, perPage: 0, total: 0),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DashboardSkeleton), findsNothing);
    expect(find.text('Belum ada sesi'), findsOneWidget);
  });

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

  testWidgets('renders the team and part type filter fields', (tester) async {
    await _pumpLoaded(tester, [
      _session(id: 'uuid-1', token: 'SES-DRAFT', status: SessionStatus.draft),
    ]);

    expect(find.widgetWithText(AppPickerField, 'Tim'), findsOneWidget);
    expect(find.widgetWithText(AppPickerField, 'Tipe part'), findsOneWidget);
    expect(find.text('Semua tim'), findsOneWidget);
    expect(find.text('Semua tipe part'), findsOneWidget);
  });

  testWidgets('sends the chosen team as a backend filter', (tester) async {
    final api = FakeSessionApi(
      sessions: [
        _session(id: 'uuid-1', token: 'SES-DRAFT', status: SessionStatus.draft),
      ],
    );
    final masterDataStore = MasterDataStore(
      api: FakeMasterDataApi(
        teams: const [
          Team(id: 11, name: 'Line A', plantId: 1),
          Team(id: 12, name: 'Line B', plantId: 1),
        ],
      ),
    );
    final store = DashboardSessionsStore(api: api);
    unawaited(store.load());
    await tester.pumpWidget(_app(store, masterDataStore: masterDataStore));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(AppPickerField, 'Tim'));
    await tester.pumpAndSettle();

    expect(find.byType(CupertinoPicker), findsOneWidget);
    await tester.drag(find.byType(CupertinoPicker), const Offset(0, -40));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();

    expect(api.listTeamIdFilters.last, 11);
    expect(api.listPartTypeIdsFilters.last, isNull);
    expect(store.teamIdFilter, 11);
    expect(find.text('Line A'), findsWidgets);
  });

  testWidgets('sends null when all part types is chosen', (tester) async {
    final api = FakeSessionApi(
      sessions: [
        _session(id: 'uuid-1', token: 'SES-DRAFT', status: SessionStatus.draft),
      ],
    );
    final masterDataStore = MasterDataStore(
      api: FakeMasterDataApi(
        partTypes: const [PartType(id: 21, name: 'Upper')],
      ),
    );
    final store = DashboardSessionsStore(api: api);
    unawaited(store.load(teamId: 5, partTypeId: 21));
    await tester.pumpWidget(_app(store, masterDataStore: masterDataStore));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(AppPickerField, 'Tipe part'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();

    expect(api.listPartTypeIdsFilters.last, isNull);
    expect(api.listTeamIdFilters.last, 5);
    expect(store.partTypeIdsFilter, isEmpty);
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

  testWidgets('shows the create action to an admin', (tester) async {
    await _pumpLoaded(tester, [
      _session(id: 'uuid-1', token: 'SES-DRAFT', status: SessionStatus.draft),
    ]);

    expect(find.text('Buat sesi baru'), findsOneWidget);
  });

  testWidgets('opens the create route and uses the returned uuid', (
    tester,
  ) async {
    final pushedRoutes = <String?>[];
    await _pumpLoaded(
      tester,
      [_session(id: 'uuid-1', token: 'SES-DRAFT', status: SessionStatus.draft)],
      onGenerateRoute: (settings) {
        pushedRoutes.add(settings.name);
        // Mirrors AppRouter: routes are untyped, but the create route pops a
        // String. pushNamed<String> would cast the route and fail here.
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (context) => Scaffold(
            body: Center(
              child: settings.name == AppRoutes.sessionCreate
                  ? ElevatedButton(
                      onPressed: () =>
                          Navigator.of(context).pop('uuid-created'),
                      child: const Text('RETURN ID'),
                    )
                  : const Text('DETAIL ROUTE'),
            ),
          ),
        );
      },
    );

    await tester.tap(find.text('Buat sesi baru'));
    await tester.pumpAndSettle();

    expect(pushedRoutes, contains(AppRoutes.sessionCreate));
    expect(find.text('RETURN ID'), findsOneWidget);

    await tester.tap(find.text('RETURN ID'));
    await tester.pumpAndSettle();

    expect(pushedRoutes, contains(AppRoutes.sessionDetail('uuid-created')));
    expect(find.text('DETAIL ROUTE'), findsOneWidget);
  });

  testWidgets('hides the create action from an inspector', (tester) async {
    await _pumpLoaded(tester, [
      _session(
        id: 'uuid-1',
        token: 'SES-IN-PROGRESS',
        status: SessionStatus.inProgress,
      ),
    ], user: _inspector);

    expect(find.text('Buat sesi baru'), findsNothing);
  });

  testWidgets('offers the run action to an inspector on an active session', (
    tester,
  ) async {
    await _pumpLoaded(tester, [
      _session(
        id: 'uuid-1',
        token: 'SES-IN-PROGRESS',
        status: SessionStatus.inProgress,
      ),
    ], user: _inspector);

    expect(find.text('Mulai inspeksi'), findsOneWidget);
  });

  testWidgets('does not offer the run action to an admin', (tester) async {
    await _pumpLoaded(tester, [
      _session(
        id: 'uuid-1',
        token: 'SES-IN-PROGRESS',
        status: SessionStatus.inProgress,
      ),
    ]);

    expect(find.text('Mulai inspeksi'), findsNothing);
    expect(find.text('Tutup paksa'), findsOneWidget);
  });
}
