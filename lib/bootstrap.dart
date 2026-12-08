import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'api/activity_log_api.dart';
import 'api/auth_api.dart';
import 'api/master_data_api.dart';
import 'api/report_api.dart';
import 'api/session_api.dart';
import 'api/user_api.dart';
import 'api/user_import_api.dart';
import 'constants/app_constants.dart';
import 'generated/localization/app_localizations.dart';
import 'router/app_router.dart';
import 'router/app_routes.dart';
import 'store/activity_log/activity_logs_store.dart';
import 'store/auth/auth_store.dart';
import 'store/locale/locale_store.dart';
import 'store/master_data/master_data_store.dart';
import 'store/reports/report_export_store.dart';
import 'store/theme/theme_store.dart';
import 'store/sessions/dashboard_metrics_store.dart';
import 'store/sessions/dashboard_sessions_store.dart';
import 'store/sessions/inspection_run_store.dart';
import 'store/sessions/session_detail_store.dart';
import 'store/sessions/session_evaluation_store.dart';
import 'store/sessions/session_results_store.dart';
import 'store/users/user_import_store.dart';
import 'store/users/users_store.dart';
import 'theme/app_theme.dart';
import 'utils/app_config.dart';
import 'utils/import_template_file_service.dart';
import 'utils/request.dart';
import 'utils/storage.dart';

/// Creates application-wide infrastructure and starts the UI.
///
/// All singletons (Dio client, storage, stores, router) are created here so
/// pages never build their own dependencies.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final config = AppConfig.fromEnvironment();
  final sessionStorage = SecureSessionStorage();
  final localeStorage = SecureLocaleStorage();
  final themeStorage = SecureThemeStorage();

  late final AuthStore authStore;
  late final MasterDataStore masterDataStore;
  late final UsersStore usersStore;
  late final UserImportStore userImportStore;
  late final ActivityLogsStore activityLogsStore;
  late final SessionDetailStore sessionDetailStore;
  late final SessionResultsStore sessionResultsStore;
  late final InspectionRunStore inspectionRunStore;
  late final SessionEvaluationStore sessionEvaluationStore;
  late final DashboardSessionsStore dashboardSessionsStore;
  late final DashboardMetricsStore dashboardMetricsStore;
  late final ReportExportStore reportExportStore;
  final requestClient = ApiRequestClient(
    config: config,
    readAuthToken: () => authStore.token,
    onPasswordChangeRequired: () => authStore.requirePasswordChange(),
    onUnauthorized: () {
      // Clear every user-scoped store so an expired token cannot leave another
      // account's data visible after the forced return to login.
      masterDataStore.clear();
      usersStore.clear();
      userImportStore.clear();
      reportExportStore.clear();
      activityLogsStore.clear();
      dashboardSessionsStore.clear();
      dashboardMetricsStore.clear();
      sessionDetailStore.clear();
      sessionEvaluationStore.clear();
      sessionResultsStore.clear();
      inspectionRunStore.clear();
      unawaited(authStore.handleUnauthorized());
    },
  );
  authStore = AuthStore(
    api: AuthApi(requestClient.dio),
    storage: sessionStorage,
  );
  final localeStore = LocaleStore(storage: localeStorage);
  final themeStore = ThemeStore(storage: themeStorage);
  final sessionApi = SessionApi(requestClient.dio);
  sessionEvaluationStore = SessionEvaluationStore(api: sessionApi);
  sessionResultsStore = SessionResultsStore(api: sessionApi);
  inspectionRunStore = InspectionRunStore(api: sessionApi);
  dashboardSessionsStore = DashboardSessionsStore(api: sessionApi);
  dashboardMetricsStore = DashboardMetricsStore(api: sessionApi);
  masterDataStore = MasterDataStore(api: MasterDataApi(requestClient.dio));
  usersStore = UsersStore(api: UserApi(requestClient.dio));
  final fileService = PlatformImportTemplateFileService();
  userImportStore = UserImportStore(
    api: UserImportApi(requestClient.dio),
    fileService: fileService,
  );
  reportExportStore = ReportExportStore(
    api: ReportApi(requestClient.dio),
    fileService: fileService,
  );
  activityLogsStore = ActivityLogsStore(api: ActivityLogApi(requestClient.dio));
  sessionDetailStore = SessionDetailStore(api: sessionApi);

  await Future.wait<void>([
    authStore.restoreSession(),
    localeStore.restore(),
    themeStore.restore(),
  ]);

  runApp(
    AaaApp(
      authStore: authStore,
      localeStore: localeStore,
      themeStore: themeStore,
      sessionEvaluationStore: sessionEvaluationStore,
      sessionResultsStore: sessionResultsStore,
      inspectionRunStore: inspectionRunStore,
      dashboardSessionsStore: dashboardSessionsStore,
      dashboardMetricsStore: dashboardMetricsStore,
      masterDataStore: masterDataStore,
      usersStore: usersStore,
      userImportStore: userImportStore,
      reportExportStore: reportExportStore,
      activityLogsStore: activityLogsStore,
      sessionDetailStore: sessionDetailStore,
      router: AppRouter(
        isPasswordChangeRequired: () => authStore.mustChangePassword,
      ),
    ),
  );
}

/// Root widget. Keeps the theme and localization wiring centralized.
class AaaApp extends StatelessWidget {
  const AaaApp({
    super.key,
    required this.authStore,
    required this.localeStore,
    required this.themeStore,
    required this.sessionEvaluationStore,
    required this.sessionResultsStore,
    required this.inspectionRunStore,
    required this.dashboardSessionsStore,
    required this.dashboardMetricsStore,
    required this.masterDataStore,
    required this.usersStore,
    required this.userImportStore,
    required this.reportExportStore,
    required this.activityLogsStore,
    required this.sessionDetailStore,
    required this.router,
  });

  final AuthStore authStore;
  final LocaleStore localeStore;
  final ThemeStore themeStore;
  final SessionEvaluationStore sessionEvaluationStore;
  final SessionResultsStore sessionResultsStore;
  final InspectionRunStore inspectionRunStore;
  final DashboardSessionsStore dashboardSessionsStore;
  final DashboardMetricsStore dashboardMetricsStore;
  final MasterDataStore masterDataStore;
  final UsersStore usersStore;
  final UserImportStore userImportStore;
  final ReportExportStore reportExportStore;
  final ActivityLogsStore activityLogsStore;
  final SessionDetailStore sessionDetailStore;
  final AppRouter router;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthStore>.value(value: authStore),
        ChangeNotifierProvider<LocaleStore>.value(value: localeStore),
        ChangeNotifierProvider<ThemeStore>.value(value: themeStore),
        ChangeNotifierProvider<SessionEvaluationStore>.value(
          value: sessionEvaluationStore,
        ),
        ChangeNotifierProvider<SessionResultsStore>.value(
          value: sessionResultsStore,
        ),
        ChangeNotifierProvider<InspectionRunStore>.value(
          value: inspectionRunStore,
        ),
        ChangeNotifierProvider<DashboardSessionsStore>.value(
          value: dashboardSessionsStore,
        ),
        ChangeNotifierProvider<DashboardMetricsStore>.value(
          value: dashboardMetricsStore,
        ),
        ChangeNotifierProvider<MasterDataStore>.value(value: masterDataStore),
        ChangeNotifierProvider<UsersStore>.value(value: usersStore),
        ChangeNotifierProvider<UserImportStore>.value(value: userImportStore),
        ChangeNotifierProvider<ReportExportStore>.value(
          value: reportExportStore,
        ),
        ChangeNotifierProvider<ActivityLogsStore>.value(
          value: activityLogsStore,
        ),
        ChangeNotifierProvider<SessionDetailStore>.value(
          value: sessionDetailStore,
        ),
      ],
      child: _AppView(router: router),
    );
  }
}

class _AppView extends StatelessWidget {
  const _AppView({required this.router});

  final AppRouter router;

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleStore>().locale;
    final themeMode = context.watch<ThemeStore>().mode;

    return MaterialApp(
      title: AppConstants.appName,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      initialRoute: AppRoutes.root,
      onGenerateRoute: router.onGenerateRoute,
      onUnknownRoute: router.onUnknownRoute,
    );
  }
}
