/// Application-wide constant values that are shared across features.
abstract final class AppConstants {
  /// Human readable application name.
  static const String appName = 'Attribute Agreement Analysis';

  /// `--dart-define` key used to override the API base URL per environment.
  static const String apiBaseUrlDefine = 'API_BASE_URL';

  /// `--dart-define` key used to force network logging on or off.
  static const String networkLogsDefine = 'ENABLE_NETWORK_LOGS';

  /// Default base URL. `10.0.2.2` is the Android emulator loopback to the host
  /// machine, where the Laravel development server usually runs.
  static const String defaultApiBaseUrl = 'http://10.0.2.2:8000/api/v1';

  /// Key used to persist the authenticated session in secure storage.
  static const String sessionStorageKey = 'aaa.auth.session';

  /// Key used to persist the user's language preference in secure storage.
  static const String localeStorageKey = 'aaa.app.locale';

  /// Key used to persist the user's theme preference in secure storage.
  static const String themeStorageKey = 'aaa.app.theme';

  /// Language code used when the user has not chosen a language yet.
  static const String defaultLanguageCode = 'id';

  /// Language codes supported by the application.
  static const List<String> supportedLanguageCodes = <String>['id', 'en', 'ko'];

  /// Connection timeout for outgoing requests.
  static const Duration connectTimeout = Duration(seconds: 15);

  /// Receive timeout for outgoing requests.
  static const Duration receiveTimeout = Duration(seconds: 20);

  /// Send timeout for outgoing requests.
  static const Duration sendTimeout = Duration(seconds: 20);
}

/// Backend endpoint paths, relative to the configured API base URL.
///
/// The paths match `docs/api-contract.md`. Keep every path here so a contract
/// change only requires a single edit.
abstract final class ApiEndpoints {
  /// Exchanges employee credentials for a Sanctum token.
  static const String login = '/login';

  /// Self-registration. Always creates a pending inspector account.
  static const String register = '/register';

  /// Returns the authenticated user. Allowed during a required password change.
  static const String currentUser = '/user';

  /// Revokes the current Sanctum token. Allowed during a required password
  /// change.
  static const String logout = '/logout';

  /// Changes the password and clears the mandatory change.
  static const String changePassword = '/password';

  /// User management collection. Admin only.
  static const String users = '/users';

  /// One user, addressed by the public UUID.
  static String user(String userId) => '/users/${Uri.encodeComponent(userId)}';

  /// Activates a pending account and assigns a team. Admin only.
  static String userApprove(String userId) =>
      '/users/${Uri.encodeComponent(userId)}/approve';

  /// Replaces a forgotten password and revokes the target's tokens.
  static String userResetPassword(String userId) =>
      '/users/${Uri.encodeComponent(userId)}/reset-password';

  /// Returns an inactive account to active.
  static String userReactivate(String userId) =>
      '/users/${Uri.encodeComponent(userId)}/reactivate';

  /// Sets an account to inactive and revokes its tokens.
  static String userDeactivate(String userId) =>
      '/users/${Uri.encodeComponent(userId)}/deactivate';

  /// Downloads an empty spreadsheet template. Admin only.
  static const String usersImportTemplate = '/users/import/template';

  /// Parses a spreadsheet into a server-side preview. Admin only.
  static const String usersImportPreview = '/users/import/preview';

  /// Applies a previously created preview. Admin only.
  static String usersImportConfirm(String batchId) =>
      '/users/import/${Uri.encodeComponent(batchId)}/confirm';

  /// Administrative activity log. Admin only, read-only, newest first.
  static const String activityLogs = '/activity-logs';

  /// Computes the attribute agreement metrics of a completed session.
  ///
  /// Admin and Manager only. The session parameter is the public UUID.
  static String sessionEvaluation(String sessionId) =>
      '/sessions/${Uri.encodeComponent(sessionId)}/evaluation';

  /// Lists all sessions for Admin/Manager, or the current user's sessions for Inspector.
  ///
  /// Supports optional filters: `status`, `team_id`, `part_type_id`.
  static String sessions() => '/sessions';

  /// One session, addressed by the public UUID.
  static String session(String sessionId) =>
      '/sessions/${Uri.encodeComponent(sessionId)}';

  /// Starts a draft session. Admin only.
  static String sessionStart(String sessionId) =>
      '/sessions/${Uri.encodeComponent(sessionId)}/start';

  /// Starts this inspector's run and returns the first sample.
  static String sessionStartRun(String sessionId) =>
      '/sessions/${Uri.encodeComponent(sessionId)}/start-run';

  /// The next sample the signed-in inspector must answer, or `null`.
  static String sessionCurrentSample(String sessionId) =>
      '/sessions/${Uri.encodeComponent(sessionId)}/current-sample';

  /// Force-closes an in-progress session. Admin only.
  static String sessionClose(String sessionId) =>
      '/sessions/${Uri.encodeComponent(sessionId)}/close';

  /// Stored outcomes grouped by participant.
  ///
  /// Admin and Manager read every participant; an Inspector only receives their
  /// own participant row.
  static String sessionResults(String sessionId) =>
      '/sessions/${Uri.encodeComponent(sessionId)}/results';

  /// Queues an evaluation export. Admin and Manager only.
  static String sessionExports(String sessionId) =>
      '/sessions/${Uri.encodeComponent(sessionId)}/exports';

  /// Polls a queued export. Admin and Manager only.
  static String export(String exportId) =>
      '/exports/${Uri.encodeComponent(exportId)}';

  /// Downloads a completed export. Admin and Manager only.
  static String exportDownload(String exportId) =>
      '/exports/${Uri.encodeComponent(exportId)}/download';

  /// Plant master data collection. Read: Admin/Manager. Write: Admin.
  static const String plants = '/plants';

  /// One plant, addressed by its integer identifier.
  static String plant(int id) => '/plants/$id';

  /// Production line master data collection. Read: Admin/Manager. Write: Admin.
  static const String lines = '/lines';

  /// One production line, addressed by its integer identifier.
  static String line(int id) => '/lines/$id';

  /// Part type master data collection. Read: Admin/Manager. Write: Admin.
  static const String partTypes = '/part-types';

  /// One part type, addressed by its integer identifier.
  static String partType(int id) => '/part-types/$id';

  /// Team master data collection. Read: Admin/Manager. Write: Admin.
  static const String teams = '/teams';

  /// One team, addressed by its integer identifier.
  static String team(int id) => '/teams/$id';

  /// Sample master data collection. Read: Admin/Manager. Write: Admin.
  static const String samples = '/samples';

  /// One sample, addressed by its integer identifier.
  static String sample(int id) => '/samples/$id';

  /// Answer-key change history of one sample.
  static String sampleKeyHistories(int sampleId) =>
      '/samples/$sampleId/key-histories';
}
