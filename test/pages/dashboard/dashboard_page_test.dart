import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:aaa/components/common/brand_top_bar.dart';
import 'package:aaa/components/common/language_dropdown.dart';
import 'package:aaa/components/common/theme_toggle.dart';
import 'package:aaa/components/dashboard/dashboard_skeleton.dart';
import 'package:aaa/constants/app_enums.dart';
import 'package:aaa/generated/localization/app_localizations.dart';
import 'package:aaa/model/auth/auth_session.dart';
import 'package:aaa/model/master_data/plant.dart';
import 'package:aaa/model/master_data/team.dart';
import 'package:aaa/model/pagination.dart';
import 'package:aaa/model/report/session_agreement.dart';
import 'package:aaa/model/report/session_evaluation_result.dart';
import 'package:aaa/model/report/session_summary.dart';
import 'package:aaa/model/user/user.dart';
import 'package:aaa/pages/dashboard/dashboard_page.dart';
import 'package:aaa/store/auth/auth_store.dart';
import 'package:aaa/store/locale/locale_store.dart';
import 'package:aaa/store/master_data/master_data_store.dart';
import 'package:aaa/store/sessions/dashboard_metrics_store.dart';
import 'package:aaa/store/sessions/dashboard_sessions_store.dart';
import 'package:aaa/store/theme/theme_store.dart';
import 'package:aaa/theme/app_theme.dart';
import 'package:provider/provider.dart';

import '../../helpers/auth_fakes.dart';
import '../../helpers/locale_fakes.dart';
import '../../helpers/master_data_fakes.dart';
import '../../helpers/session_fakes.dart';
import '../../helpers/theme_fakes.dart';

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
    api: FakeAuthApi()..currentUserResult = user,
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
  ThemeStore? themeStore,
}) {
  final resolvedThemeStore =
      themeStore ?? ThemeStore(storage: InMemoryThemeStorage());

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
      ChangeNotifierProvider<ThemeStore>.value(value: resolvedThemeStore),
    ],
    child: Consumer<ThemeStore>(
      builder: (context, themeStore, _) => MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: themeStore.mode,
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const DashboardPage(),
      ),
    ),
  );
}

void _useLargeSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 2200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Keeps the dashboard session request pending so the skeleton can be checked.
class _PendingSessionsApi extends FakeSessionApi {
  _PendingSessionsApi() : super(sessions: const <SessionSummary>[]);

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

/// Keeps the manager evaluation pending after the session list has loaded.
class _PendingEvaluationApi extends FakeSessionApi {
  _PendingEvaluationApi()
    : super(
        sessions: [
          SessionSummary(
            id: 'uuid-completed',
            token: 'SES-COMPLETED',
            status: SessionStatus.completed,
            sessionDate: DateTime(2026, 11, 12),
            samplesCount: 20,
            participantsCount: 3,
          ),
        ],
      );

  final Completer<SessionEvaluationResult> evaluationCompleter =
      Completer<SessionEvaluationResult>();

  @override
  Future<SessionEvaluationResult> fetchEvaluation(String sessionId) =>
      evaluationCompleter.future;
}

void main() {
  testWidgets('shows a dashboard skeleton until sessions load', (tester) async {
    _useLargeSurface(tester);
    final api = _PendingSessionsApi();

    await tester.pumpWidget(
      _app(
        authStore: await _authStore(),
        sessionsStore: DashboardSessionsStore(api: api),
        metricsStore: DashboardMetricsStore(api: api),
        localeStore: LocaleStore(storage: InMemoryLocaleStorage()),
      ),
    );
    await tester.pump();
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

  testWidgets('shows an evaluation skeleton for the manager', (tester) async {
    _useLargeSurface(tester);
    final api = _PendingEvaluationApi();

    await tester.pumpWidget(
      _app(
        authStore: await _authStore(user: _managerUser),
        sessionsStore: DashboardSessionsStore(api: api),
        metricsStore: DashboardMetricsStore(api: api),
        localeStore: LocaleStore(storage: InMemoryLocaleStorage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DashboardSkeleton), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Memuat evaluasi')), findsOneWidget);
    expect(find.text('Memuat evaluasi…'), findsNothing);
  });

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

  testWidgets('manager navigation includes a read-only master-data tab', (
    tester,
  ) async {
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

    // Managers may read master data per the API contract, so the tab is present
    // but MasterDataPage is opened in read-only mode.
    expect(find.byType(GButton), findsNWidgets(3));
    expect(find.text('Dasbor'), findsOneWidget);
    expect(find.text('Sesi'), findsOneWidget);
    expect(find.text('Master Data'), findsOneWidget);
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
      find.text(
        'Kelola plant, lini produksi, tipe part, tim, dan sampel inspeksi.',
      ),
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

    expect(find.text('Master data'), findsOneWidget);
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

  testWidgets('scrolls the hero together with the dashboard panel', (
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

    final hero = find.text('Halo, Rina', skipOffstage: false);
    expect(tester.getRect(hero).top, greaterThan(0));
    expect(find.byType(PieChart), findsOneWidget);

    final navTop = tester.getRect(find.byType(GNav)).top;
    await tester.dragFrom(Offset(180, navTop - 24), const Offset(0, -500));
    await tester.pumpAndSettle();

    // The branded header is part of the same scroll view as the panel content.
    expect(tester.getRect(hero).bottom, lessThanOrEqualTo(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('scrolls the manager hero while keeping the agreement chart', (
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

    final hero = find.text('Halo, Budi', skipOffstage: false);
    expect(tester.getRect(hero).top, greaterThan(0));
    expect(find.byType(BarChart), findsOneWidget);

    final navTop = tester.getRect(find.byType(GNav)).top;
    await tester.dragFrom(Offset(180, navTop - 24), const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(tester.getRect(hero).bottom, lessThanOrEqualTo(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('replaces the dashboard language selector with a theme toggle', (
    tester,
  ) async {
    _useLargeSurface(tester);

    final themeStorage = InMemoryThemeStorage();
    final themeStore = ThemeStore(storage: themeStorage);
    await themeStore.restore();

    final api = FakeSessionApi();
    await tester.pumpWidget(
      _app(
        authStore: await _authStore(),
        sessionsStore: DashboardSessionsStore(api: api),
        metricsStore: DashboardMetricsStore(api: api),
        localeStore: LocaleStore(storage: InMemoryLocaleStorage()),
        themeStore: themeStore,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LanguageDropdown), findsNothing);
    final toggle = find.byType(ThemeToggle);
    expect(toggle, findsOneWidget);
    expect(
      find.descendant(
        of: toggle,
        matching: find.byIcon(Icons.light_mode_rounded),
      ),
      findsOneWidget,
    );
    expect(
      Theme.of(tester.element(find.byType(DashboardPage))).brightness,
      Brightness.light,
    );

    await tester.tap(toggle);
    await tester.pumpAndSettle();

    expect(themeStore.mode, ThemeMode.dark);
    expect(themeStorage.storedThemeMode, 'dark');
    expect(
      Theme.of(tester.element(find.byType(DashboardPage))).brightness,
      Brightness.dark,
    );
    expect(
      find.descendant(
        of: toggle,
        matching: find.byIcon(Icons.dark_mode_rounded),
      ),
      findsOneWidget,
    );
    expect(find.byType(LanguageDropdown), findsNothing);
  });

  testWidgets('hides the brand identity from the dashboard top bar', (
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

    final topBar = find.byType(BrandTopBar);
    expect(topBar, findsOneWidget);
    expect(
      find.descendant(
        of: topBar,
        matching: find.image(
          const AssetImage('assets/images/logo/TKG/TKG_WHITE.png'),
        ),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: topBar,
        matching: find.text('PT TKG TAEKWANG INDONESIA'),
      ),
      findsNothing,
    );
    expect(
      find.descendant(of: topBar, matching: find.text('Digital AAA System')),
      findsNothing,
    );
    expect(
      find.descendant(of: topBar, matching: find.byIcon(Icons.menu_rounded)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: topBar, matching: find.byType(ThemeToggle)),
      findsOneWidget,
    );
  });

  testWidgets('system theme icon follows the Android brightness', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    _useLargeSurface(tester);

    final themeStorage = InMemoryThemeStorage();
    final themeStore = ThemeStore(storage: themeStorage);
    await themeStore.restore();

    final api = FakeSessionApi();
    await tester.pumpWidget(
      _app(
        authStore: await _authStore(),
        sessionsStore: DashboardSessionsStore(api: api),
        metricsStore: DashboardMetricsStore(api: api),
        localeStore: LocaleStore(storage: InMemoryLocaleStorage()),
        themeStore: themeStore,
      ),
    );
    await tester.pumpAndSettle();

    final toggle = find.byType(ThemeToggle);
    expect(themeStore.mode, ThemeMode.system);
    expect(
      Theme.of(tester.element(find.byType(DashboardPage))).brightness,
      Brightness.dark,
    );
    expect(
      find.descendant(
        of: toggle,
        matching: find.byIcon(Icons.dark_mode_rounded),
      ),
      findsOneWidget,
    );

    await tester.tap(toggle);
    await tester.pumpAndSettle();

    expect(themeStore.mode, ThemeMode.light);
    expect(themeStorage.storedThemeMode, 'light');
    expect(
      find.descendant(
        of: toggle,
        matching: find.byIcon(Icons.light_mode_rounded),
      ),
      findsOneWidget,
    );
  });
}
