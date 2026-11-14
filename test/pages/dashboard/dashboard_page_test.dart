import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:grr/constants/app_enums.dart';
import 'package:grr/generated/localization/app_localizations.dart';
import 'package:grr/model/auth/auth_session.dart';
import 'package:grr/model/master_data/plant.dart';
import 'package:grr/model/master_data/team.dart';
import 'package:grr/model/report/session_agreement.dart';
import 'package:grr/model/report/session_evaluation_result.dart';
import 'package:grr/model/report/session_summary.dart';
import 'package:grr/model/user/user.dart';
import 'package:grr/pages/dashboard/dashboard_page.dart';
import 'package:grr/store/auth/auth_store.dart';
import 'package:grr/store/locale/locale_store.dart';
import 'package:grr/store/master_data/master_data_store.dart';
import 'package:grr/store/sessions/dashboard_metrics_store.dart';
import 'package:grr/store/sessions/dashboard_sessions_store.dart';
import 'package:grr/theme/app_theme.dart';
import 'package:provider/provider.dart';

import '../../helpers/auth_fakes.dart';
import '../../helpers/locale_fakes.dart';
import '../../helpers/master_data_fakes.dart';
import '../../helpers/session_fakes.dart';

const User _adminUser = User(
  uuid: 'uuid-admin',
  employeeCode: 'EMP-0001',
  name: 'Rina',
  role: UserRole.admin,
  status: AccountStatus.active,
);

const User _managerUser = User(
  uuid: 'uuid-manager',
  employeeCode: 'EMP-0002',
  name: 'Budi',
  role: UserRole.manager,
  status: AccountStatus.active,
);

Future<AuthStore> _authStore({User user = _adminUser}) async {
  final store = AuthStore(
    api: FakeAuthApi(),
    storage: InMemorySessionStorage()
      ..storedSession = AuthSession(token: 'token-1', user: user),
  );
  await store.restoreSession();
  return store;
}

Widget _app({
  required AuthStore authStore,
  required DashboardSessionsStore sessionsStore,
  required DashboardMetricsStore metricsStore,
  required LocaleStore localeStore,
  MasterDataStore? masterDataStore,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthStore>.value(value: authStore),
      ChangeNotifierProvider<DashboardSessionsStore>.value(
        value: sessionsStore,
      ),
      ChangeNotifierProvider<DashboardMetricsStore>.value(value: metricsStore),
      ChangeNotifierProvider<MasterDataStore>.value(
        value: masterDataStore ?? MasterDataStore(api: FakeMasterDataApi()),
      ),
      ChangeNotifierProvider<LocaleStore>.value(value: localeStore),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const DashboardPage(),
    ),
  );
}

void _useLargeSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 2200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('shows the brand header, identity chips and navigation tabs', (
    tester,
  ) async {
    _useLargeSurface(tester);
    final api = FakeSessionApi();

    await tester.pumpWidget(
      _app(
        authStore: await _authStore(),
        sessionsStore: DashboardSessionsStore(api: api),
        metricsStore: DashboardMetricsStore(api: api),
        localeStore: LocaleStore(storage: InMemoryLocaleStorage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Halo, Rina'), findsOneWidget);
    expect(find.text('RINGKASAN OPERASIONAL'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);
    expect(find.text('EMP-0001'), findsOneWidget);
    expect(find.text('Aktif'), findsOneWidget);

    expect(find.text('Dasbor'), findsOneWidget);
    expect(find.text('Sesi'), findsOneWidget);
    expect(find.text('Master Data'), findsOneWidget);
    expect(find.text('Pengaturan'), findsNothing);
  });

  testWidgets('manager navigation omits the master-data tab', (tester) async {
    _useLargeSurface(tester);
    final api = FakeSessionApi();

    await tester.pumpWidget(
      _app(
        authStore: await _authStore(user: _managerUser),
        sessionsStore: DashboardSessionsStore(api: api),
        metricsStore: DashboardMetricsStore(api: api),
        localeStore: LocaleStore(storage: InMemoryLocaleStorage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(GButton), findsNWidgets(2));
    expect(find.text('Dasbor'), findsOneWidget);
    expect(find.text('Sesi'), findsOneWidget);
    expect(find.text('Master Data'), findsNothing);
  });

  testWidgets('switches the hero text with the selected tab', (tester) async {
    _useLargeSurface(tester);
    final api = FakeSessionApi();

    await tester.pumpWidget(
      _app(
        authStore: await _authStore(),
        sessionsStore: DashboardSessionsStore(api: api),
        metricsStore: DashboardMetricsStore(api: api),
        localeStore: LocaleStore(storage: InMemoryLocaleStorage()),
      ),
    );
    await tester.pumpAndSettle();

    // Tapping the nav text of an inactive tab misses: the label is collapsed to
    // zero width until the tab becomes active, so tap the button itself.
    await tester.tap(find.byType(GButton).at(1));
    await tester.pumpAndSettle();

    expect(find.text('SESI INSPEKSI'), findsOneWidget);
    expect(find.text('Sesi inspeksi'), findsOneWidget);
    expect(
      find.text('Telusuri sesi sesuai peran dan status Anda.'),
      findsOneWidget,
    );
    expect(find.text('Halo, Rina'), findsNothing);

    await tester.tap(find.byType(GButton).at(2));
    await tester.pumpAndSettle();

    expect(find.text('MASTER DATA'), findsOneWidget);
    expect(find.text('Master data'), findsOneWidget);
    expect(
      find.text('Kelola plant, tipe part, tim, dan sampel inspeksi.'),
      findsOneWidget,
    );
    expect(find.text('Pengaturan'), findsNothing);
  });

  testWidgets('admin drawer opens a master-data section', (tester) async {
    _useLargeSurface(tester);
    final api = FakeSessionApi();
    final masterApi = FakeMasterDataApi(
      plants: const [Plant(id: 1, code: 'PLT-01', name: 'Cikarang')],
      teams: const [
        Team(
          id: 1,
          name: 'Line A',
          plantId: 1,
          plant: Plant(id: 1, code: 'PLT-01', name: 'Cikarang'),
        ),
      ],
    );

    await tester.pumpWidget(
      _app(
        authStore: await _authStore(),
        sessionsStore: DashboardSessionsStore(api: api),
        metricsStore: DashboardMetricsStore(api: api),
        localeStore: LocaleStore(storage: InMemoryLocaleStorage()),
        masterDataStore: MasterDataStore(api: masterApi),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();

    expect(find.text('MASTER DATA'), findsOneWidget);
    expect(find.text('Plant'), findsOneWidget);
    expect(find.text('Tipe Part'), findsOneWidget);
    expect(find.text('Tim'), findsOneWidget);
    expect(find.text('Sampel'), findsOneWidget);

    await tester.tap(find.text('Tim'));
    await tester.pumpAndSettle();

    expect(find.text('Master data'), findsOneWidget);
    expect(find.text('Line A'), findsOneWidget);
    expect(find.text('Plant: Cikarang'), findsOneWidget);
  });

  testWidgets('manager drawer has no master-data section', (tester) async {
    _useLargeSurface(tester);
    final api = FakeSessionApi();

    await tester.pumpWidget(
      _app(
        authStore: await _authStore(user: _managerUser),
        sessionsStore: DashboardSessionsStore(api: api),
        metricsStore: DashboardMetricsStore(api: api),
        localeStore: LocaleStore(storage: InMemoryLocaleStorage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();

    expect(find.text('MASTER DATA'), findsNothing);
    expect(find.text('Tim'), findsNothing);
    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.text('Muat ulang'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);
  });

  testWidgets('fits a phone-sized viewport without overflowing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _app(
        authStore: await _authStore(),
        sessionsStore: DashboardSessionsStore(api: FakeSessionApi()),
        metricsStore: DashboardMetricsStore(api: FakeSessionApi()),
        localeStore: LocaleStore(storage: InMemoryLocaleStorage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Halo, Rina'), findsOneWidget);
    expect(find.text('Dasbor'), findsOneWidget);
  });

  testWidgets('insets the bottom navigation from the screen edges', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _app(
        authStore: await _authStore(),
        sessionsStore: DashboardSessionsStore(api: FakeSessionApi()),
        metricsStore: DashboardMetricsStore(api: FakeSessionApi()),
        localeStore: LocaleStore(storage: InMemoryLocaleStorage()),
      ),
    );
    await tester.pumpAndSettle();

    final nav = tester.getRect(find.byType(GNav));
    expect(nav.left, greaterThanOrEqualTo(AppSpacing.lg));
    expect(nav.right, lessThanOrEqualTo(360 - AppSpacing.lg));
    // Vertical breathing room above and below the labels.
    expect(nav.height, greaterThanOrEqualTo(48));

    final firstTab = tester.getRect(find.byType(GButton).first);
    final lastTab = tester.getRect(find.byType(GButton).last);
    // The selected pill must not sit flush against the screen edge.
    expect(firstTab.left, greaterThan(AppSpacing.lg));
    expect(lastTab.right, lessThan(360 - AppSpacing.lg));
    // Every tab keeps a comfortable touch target.
    expect(firstTab.height, greaterThanOrEqualTo(48));
  });

  testWidgets('keeps the session composition chart above the fold', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final api = FakeSessionApi(
      sessions: [
        SessionSummary(
          id: 'session-a',
          token: 'SES-2026-0001',
          status: SessionStatus.inProgress,
        ),
        SessionSummary(
          id: 'session-b',
          token: 'SES-2026-0002',
          status: SessionStatus.completed,
        ),
      ],
    );

    await tester.pumpWidget(
      _app(
        authStore: await _authStore(),
        sessionsStore: DashboardSessionsStore(api: api),
        metricsStore: DashboardMetricsStore(api: api),
        localeStore: LocaleStore(storage: InMemoryLocaleStorage()),
      ),
    );
    await tester.pumpAndSettle();

    final chart = tester.getRect(find.byType(PieChart));
    final viewport = tester.getRect(find.byType(SingleChildScrollView).first);

    // The chart leads the dashboard panel: at least half of it is visible
    // without scrolling on a phone-sized viewport.
    expect(chart.top, lessThan(viewport.bottom));
    expect(chart.top + chart.height / 2, lessThanOrEqualTo(viewport.bottom));
  });

  testWidgets('keeps the manager agreement chart above the fold', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final api = FakeSessionApi(
      sessions: [
        SessionSummary(
          id: 'session-b',
          token: 'SES-2026-0002',
          status: SessionStatus.completed,
        ),
      ],
      evaluation: const SessionEvaluationResult(
        agreement: SessionAgreement(
          participantsCompared: 3,
          comparedSamples: 19,
          excludedSamples: 1,
          betweenAgreement: 89.47,
          allVsStandard: 78.95,
          judgement: Judgement.marginal,
        ),
      ),
    );

    await tester.pumpWidget(
      _app(
        authStore: await _authStore(user: _managerUser),
        sessionsStore: DashboardSessionsStore(api: api),
        metricsStore: DashboardMetricsStore(api: api),
        localeStore: LocaleStore(storage: InMemoryLocaleStorage()),
      ),
    );
    await tester.pumpAndSettle();

    final chart = tester.getRect(find.byType(BarChart));
    final viewport = tester.getRect(find.byType(SingleChildScrollView).first);

    expect(chart.top, lessThan(viewport.bottom));
    expect(chart.top + chart.height / 2, lessThanOrEqualTo(viewport.bottom));
  });
}
