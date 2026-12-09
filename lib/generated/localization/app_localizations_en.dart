// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Attribute Agreement Analysis';

  @override
  String get brandSubtitle => 'Attribute Agreement Analysis inspection system';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionOk => 'Got it';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle => 'Use your employee code and password.';

  @override
  String get employeeCodeLabel => 'TT ID';

  @override
  String get employeeCodePlaceholder => 'Example: TT12345678';

  @override
  String get employeeCodeRequired => 'TT ID is required.';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordPlaceholder => 'Enter your password';

  @override
  String get passwordRequired => 'Password is required.';

  @override
  String get signInAction => 'Sign in';

  @override
  String get noAccountPrompt => 'Don\'t have an account?';

  @override
  String get registerAction => 'Register';

  @override
  String get viewComponentsAction => 'View UI components';

  @override
  String get settingsAction => 'Settings';

  @override
  String get registerPageTitle => 'Create account';

  @override
  String get registerHeadline => 'Create an inspector account';

  @override
  String get registerSubtitle =>
      'Registration always creates a pending inspector account.';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get fullNamePlaceholder => 'Name as recorded by the company';

  @override
  String get fullNameRequired => 'Full name is required.';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get confirmPasswordPlaceholder => 'Repeat your password';

  @override
  String get passwordMismatch => 'Password confirmation does not match.';

  @override
  String get changePasswordTitle => 'Change password';

  @override
  String get changePasswordSubtitle =>
      'Enter the current password, then set a new one.';

  @override
  String get changePasswordForcedTitle => 'Password change required';

  @override
  String get changePasswordForcedMessage =>
      'This account still uses a temporary password. Set a new password to continue.';

  @override
  String get currentPasswordLabel => 'Current password';

  @override
  String get currentPasswordPlaceholder => 'Enter the current password';

  @override
  String get currentPasswordRequired => 'Current password is required.';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get newPasswordPlaceholder => 'Enter a new password';

  @override
  String get passwordMinLength => 'Password must be at least 8 characters.';

  @override
  String get passwordSameAsCurrent =>
      'The new password must differ from the current password.';

  @override
  String get changePasswordAction => 'Change password';

  @override
  String get passwordChangedTitle => 'Password changed';

  @override
  String get passwordChangedMessage => 'Your password has been changed.';

  @override
  String get submitRegistrationAction => 'Submit registration';

  @override
  String get registrationSuccessTitle => 'Request received';

  @override
  String get registrationSuccessMessage =>
      'Thank you. If the submitted details are eligible, an administrator will review them. Please contact your administrator for further information.';

  @override
  String get dashboardWelcome => 'Welcome';

  @override
  String get dashboardLogout => 'Sign out';

  @override
  String get dashboardSummaryTitle => 'Inspection summary';

  @override
  String get dashboardSummaryBody =>
      'Evaluation metrics, inspection sessions, and reports will appear here when available for this account.';

  @override
  String get unknownUser => 'User';

  @override
  String get unknownValue => '-';

  @override
  String get roleUnknown => 'Unrecognized role';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleManager => 'Manager';

  @override
  String get roleInspector => 'Inspector';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusActive => 'Active';

  @override
  String get statusInactive => 'Inactive';

  @override
  String get verdictGood => 'Good';

  @override
  String get verdictDefect => 'Defect';

  @override
  String get settingsPageTitle => 'Settings';

  @override
  String get settingsLanguageSection => 'Language';

  @override
  String get settingsLanguageDescription =>
      'Choose the application interface language.';

  @override
  String get settingsThemeSection => 'Appearance';

  @override
  String get settingsThemeDescription =>
      'Choose the application interface theme.';

  @override
  String get themeModeSystem => 'Follow system';

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String get themeToggleToLight => 'Switch to light theme';

  @override
  String get themeToggleToDark => 'Switch to dark theme';

  @override
  String get settingsSecuritySection => 'Security';

  @override
  String get settingsChangePasswordDescription =>
      'Confirm the current password, then set a new one.';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get languageEnglish => 'English (US)';

  @override
  String get languageKorean => '한국어';

  @override
  String get componentsPageTitle => 'UI components';

  @override
  String get componentsButtonsTitle => 'Buttons';

  @override
  String get componentsButtonsDescription =>
      'Base usage, variants, loading state, and disabled state.';

  @override
  String get componentsPrimaryAction => 'Primary action';

  @override
  String get componentsTonalVariant => 'Tonal variant';

  @override
  String get componentsOutlineVariant => 'Outline variant';

  @override
  String get componentsTextVariant => 'Text variant';

  @override
  String get componentsLoadingIdle => 'Try the loading state';

  @override
  String get componentsLoadingBusy => 'Processing…';

  @override
  String get componentsDisabledAction => 'Disabled without handler';

  @override
  String get componentsInputsTitle => 'Text inputs';

  @override
  String get componentsInputsDescription =>
      'Label, helper, error, password, and disabled states.';

  @override
  String get componentsHelperText => 'Demo only; no data is submitted.';

  @override
  String get componentsErrorFieldLabel => 'Input with error';

  @override
  String get componentsErrorFieldPlaceholder => 'Try typing something';

  @override
  String get componentsErrorFieldMessage =>
      'Example validation message for this field.';

  @override
  String get componentsPasswordFieldLabel => 'Password';

  @override
  String get componentsDisabledFieldLabel => 'Disabled input';

  @override
  String get componentsDisabledFieldValue => 'Disabled';

  @override
  String get componentsInteractionTitle => 'Desktop and mobile interaction';

  @override
  String get componentsInteractionDescription =>
      'Collapsible area to verify tap, click, and keyboard behavior.';

  @override
  String get componentsShowDetails => 'Show details';

  @override
  String get componentsHideDetails => 'Hide details';

  @override
  String get componentsInteractionBody =>
      'This content comes from real state, not a static animation. Use Tab to move focus and Enter to activate buttons.';

  @override
  String get errorNetwork => 'Cannot connect. Check your connection.';

  @override
  String get errorTimeout => 'The request took too long. Please try again.';

  @override
  String get errorUnauthorized =>
      'Your session has ended. Please sign in again.';

  @override
  String get errorForbidden => 'You do not have access to this action.';

  @override
  String get errorValidation =>
      'The submitted data is not valid. Please review your input.';

  @override
  String get errorNotFound => 'The requested data was not found.';

  @override
  String get errorConflict => 'The request conflicts with the current data.';

  @override
  String get errorServer => 'Something went wrong. Please try again later.';

  @override
  String get errorInvalidResponse =>
      'The result received was not recognized. Contact an administrator if the problem continues.';

  @override
  String get errorCancelled => 'The request was cancelled.';

  @override
  String get errorUnknown => 'An unexpected error occurred. Please try again.';

  @override
  String get errorSessionRestoreFailed =>
      'The stored session could not be read. Please sign in again.';

  @override
  String get errorSessionStorageFailed =>
      'The session could not be saved on this device. Please try again.';

  @override
  String get errorSessionClearFailed =>
      'The local session could not be fully cleared. Close the app and sign in again.';

  @override
  String get errorUnauthenticated =>
      'Your session has ended. Please sign in again.';

  @override
  String get errorInvalidCredentials => 'TT ID or password is incorrect.';

  @override
  String get errorAccountPending =>
      'Your account is still waiting for administrator approval.';

  @override
  String get errorAccountInactive =>
      'Your account is inactive. Contact your administrator.';

  @override
  String get errorPasswordChangeRequired =>
      'You must change your password before continuing.';

  @override
  String get errorMethodNotAllowed => 'This request is not supported.';

  @override
  String get errorTooManyRequests =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String errorTooManyRequestsRetry(int seconds) {
    return 'Too many attempts. Wait $seconds seconds and try again.';
  }

  @override
  String get errorHttpError =>
      'An unexpected error occurred. Please try again.';

  @override
  String get companyName => 'PT TKG TAEKWANG INDONESIA';

  @override
  String get digitalAaaSystem => 'Digital AAA System';

  @override
  String get qualityControlPlatform => 'QUALITY CONTROL PLATFORM';

  @override
  String get heroTitle => 'Measurement you can trust.';

  @override
  String get heroSubtitle =>
      'Consistent, accurate, and audit-ready measurement system evaluation.';

  @override
  String get welcomeTitle => 'Welcome';

  @override
  String get welcomeSubtitle => 'Sign in using your TT ID.';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get forgotPasswordMessage =>
      'Please contact your company\'s system administrator to reset your account password.';

  @override
  String get securityBadge => 'Encrypted & protected internal access';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get registerHeroSubtitle =>
      'Join the company quality inspection system.';

  @override
  String get evaluationPageTitle => 'Session evaluation';

  @override
  String get evaluationAgreementTitle => 'Session agreement';

  @override
  String get evaluationBetweenAgreement => 'Agreement between participants';

  @override
  String get evaluationAllVsStandard => 'Agreement with standard';

  @override
  String get evaluationComparedSamples => 'Compared samples';

  @override
  String get evaluationExcludedSamples => 'Excluded samples';

  @override
  String get evaluationParticipantsCompared => 'Participants compared';

  @override
  String get evaluationNotAvailable => 'Not available';

  @override
  String get evaluationAgreementUnavailableHint =>
      'Agreement requires at least two participants who completed the session and at least one comparable sample.';

  @override
  String get evaluationSessionToken => 'Session token';

  @override
  String get evaluationSessionDate => 'Session date';

  @override
  String get evaluationSessionStatus => 'Session status';

  @override
  String get evaluationSamplesCount => 'Samples';

  @override
  String get evaluationParticipantsCount => 'Participants';

  @override
  String get evaluationParticipantsTitle => 'Participant evaluation metrics';

  @override
  String get evaluationParticipantName => 'Participant';

  @override
  String get evaluationEffectiveness => 'Effectiveness';

  @override
  String get evaluationMissRate => 'Miss rate';

  @override
  String get evaluationFalseAlarmRate => 'False alarm rate';

  @override
  String get evaluationStatusHint => 'Status';

  @override
  String get evaluationPartTypesTitle => 'Part type evaluation';

  @override
  String get evaluationPartTypePrimary => 'Primary';

  @override
  String get statusIncomplete => 'Incomplete';

  @override
  String get sessionStatusDraft => 'Draft';

  @override
  String get sessionStatusInProgress => 'In progress';

  @override
  String get sessionStatusCompleted => 'Completed';

  @override
  String get sessionStatusUnknown => 'Unrecognized status';

  @override
  String get dashboardActiveSessions => 'Active sessions';

  @override
  String get dashboardInspectionProgress => 'Inspection progress';

  @override
  String get dashboardLastEffectiveness => 'Last effectiveness';

  @override
  String get dashboardQuickStart => 'Quick start session';

  @override
  String get dashboardSystemEffectiveness =>
      'System effectiveness (All vs Standard)';

  @override
  String get dashboardJudgementDistribution => 'Judgement distribution';

  @override
  String get dashboardAgreementTrend => 'Agreement trend';

  @override
  String get dashboardAuditAttention => 'Attention required';

  @override
  String get dashboardSystemHealth => 'System health';

  @override
  String get dashboardPendingUsers => 'Pending users';

  @override
  String get dashboardForceClose => 'Force-close';

  @override
  String get judgementAcceptable => 'Acceptable';

  @override
  String get judgementMarginal => 'Marginal';

  @override
  String get judgementUnacceptable => 'Unacceptable';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionLoadMore => 'Load more';

  @override
  String get forceCloseConfirmMessage =>
      'Are you sure you want to force-close this session? Unfinished participants will keep their stored answers but will not be evaluated.';

  @override
  String get dashboardCompletedSessions => 'Completed sessions';

  @override
  String get dashboardTotalSessions => 'Total sessions';

  @override
  String dashboardSamplesCount(int count) {
    return '$count samples';
  }

  @override
  String dashboardParticipantsCount(int count) {
    return '$count participants';
  }

  @override
  String get dashboardNoActiveSessionsTitle => 'No active sessions';

  @override
  String get dashboardNoActiveSessionsMessage =>
      'There is no inspection session in progress right now.';

  @override
  String get dashboardNoCompletedSessionsTitle => 'No completed sessions';

  @override
  String get dashboardNoCompletedSessionsMessage =>
      'Finished sessions will be listed here.';

  @override
  String get dashboardNoSessionsTitle => 'No sessions yet';

  @override
  String get dashboardNoSessionsMessage =>
      'Inspection sessions assigned to you will appear here.';

  @override
  String get dashboardRefresh => 'Refresh';

  @override
  String get dashboardLoadFailed => 'Could not load sessions';

  @override
  String get dashboardLoadingSessions => 'Loading sessions…';

  @override
  String get dashboardLoadingSessionsHint =>
      'Fetching the latest inspection sessions.';

  @override
  String get dashboardLoadingEvaluation => 'Loading evaluation…';

  @override
  String get dashboardLoadingEvaluationHint =>
      'Preparing the latest session agreement.';

  @override
  String get dashboardLatestEvaluation => 'Latest evaluation';

  @override
  String get dashboardLatestEvaluationHint =>
      'Values for the most recently completed session.';

  @override
  String get dashboardOpenEvaluation => 'Open evaluation';

  @override
  String get dashboardForceCloseSuccess => 'Session closed.';

  @override
  String get featureComingSoon => 'This feature is not available yet.';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navSessions => 'Sessions';

  @override
  String get navSettings => 'Settings';

  @override
  String get dashboardEyebrow => 'OPERATIONAL OVERVIEW';

  @override
  String dashboardGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get dashboardHeroSubtitle =>
      'Track inspection sessions and measurement system agreement in one place.';

  @override
  String get dashboardMoreActions => 'More actions';

  @override
  String get sessionsTabEyebrow => 'INSPECTION SESSIONS';

  @override
  String get sessionsTabTitle => 'Inspection sessions';

  @override
  String get sessionsTabSubtitle =>
      'Browse sessions according to your role and status.';

  @override
  String get sessionsFilterAll => 'All';

  @override
  String get sessionsFilterTeam => 'Team';

  @override
  String get sessionsFilterPartType => 'Part type';

  @override
  String get sessionsAllTeams => 'All teams';

  @override
  String get sessionsAllPartTypes => 'All part types';

  @override
  String get sessionsEmptyFilterTitle => 'No sessions with this status';

  @override
  String get sessionsEmptyFilterMessage =>
      'Choose another status or show every session.';

  @override
  String get settingsHeroEyebrow => 'PREFERENCES';

  @override
  String get settingsHeroSubtitle =>
      'Choose the application interface language.';

  @override
  String get chartAgreementStandardAxis => 'Standard';

  @override
  String get chartAgreementBetweenAxis => 'Between';

  @override
  String get dashboardSessionComposition => 'Session composition';

  @override
  String get dashboardSessionCompositionHint =>
      'Counted from the current session list.';

  @override
  String get dashboardSessionTotal => 'TOTAL';

  @override
  String get navMasterData => 'Master Data';

  @override
  String get dashboardOpenMenu => 'Open menu';

  @override
  String get sidebarMasterData => 'Master data';

  @override
  String get sidebarGeneral => 'General';

  @override
  String get masterDataEyebrow => 'MASTER DATA';

  @override
  String get masterDataTitle => 'Master data';

  @override
  String get masterDataSubtitle =>
      'Manage plants, lines, part types, teams and inspection samples.';

  @override
  String get masterDataPlants => 'Plants';

  @override
  String get masterDataLines => 'Lines';

  @override
  String get masterDataPartTypes => 'Part types';

  @override
  String get masterDataTeams => 'Teams';

  @override
  String get masterDataSamples => 'Samples';

  @override
  String get masterDataAddPlant => 'Add plant';

  @override
  String get masterDataAddPartType => 'Add part type';

  @override
  String get masterDataAddTeam => 'Add team';

  @override
  String get masterDataAddSample => 'Add sample';

  @override
  String get masterDataEditPlant => 'Edit plant';

  @override
  String get masterDataEditPartType => 'Edit part type';

  @override
  String get masterDataEditTeam => 'Edit team';

  @override
  String get masterDataEditSample => 'Edit sample';

  @override
  String get masterDataAddLine => 'Add line';

  @override
  String get masterDataEditLine => 'Edit line';

  @override
  String get masterDataMoreActions => 'More actions';

  @override
  String get masterDataEditAction => 'Edit';

  @override
  String get masterDataHistoryAction => 'Answer key history';

  @override
  String get masterDataDeleteAction => 'Delete';

  @override
  String get masterDataSaveAction => 'Save';

  @override
  String get masterDataSelectAction => 'Select';

  @override
  String get masterDataCloseAction => 'Close';

  @override
  String get masterDataClearSearch => 'Clear search';

  @override
  String get masterDataCodeLabel => 'Code';

  @override
  String get masterDataCodePlaceholder => 'Example: PLT-01';

  @override
  String get masterDataNameLabel => 'Name';

  @override
  String get masterDataNamePlaceholder => 'Master data name';

  @override
  String get masterDataActiveLabel => 'Active';

  @override
  String get masterDataActiveHint =>
      'Inactive records stay stored but are not offered for new data.';

  @override
  String get masterDataPlantLabel => 'Plant';

  @override
  String get masterDataPartTypeLabel => 'Part type';

  @override
  String get masterDataAnswerKeyLabel => 'Answer key';

  @override
  String get masterDataPlantFilterLabel => 'Plant filter';

  @override
  String get masterDataPartTypeFilterLabel => 'Part type filter';

  @override
  String get masterDataAllPlants => 'All plants';

  @override
  String get masterDataAllPartTypes => 'All part types';

  @override
  String get masterDataFilterLabel => 'Filter';

  @override
  String get masterDataFilterAll => 'All';

  @override
  String masterDataActiveFilterCount(int count) {
    return '$count active filters';
  }

  @override
  String get masterDataClearFilter => 'Clear filter';

  @override
  String get masterDataPlantCodeFilterHint => 'Plant code';

  @override
  String get masterDataLineCodeFilterHint => 'Line code';

  @override
  String get masterDataPartTypeNameFilterHint => 'Part type name';

  @override
  String get masterDataTeamNameFilterHint => 'Team name';

  @override
  String get masterDataSampleCodeFilterHint => 'Sample code';

  @override
  String get masterDataSelectPlant => 'Select plant';

  @override
  String get masterDataSelectPartType => 'Select part type';

  @override
  String get masterDataCodeRequired => 'Code is required.';

  @override
  String masterDataCodeTooLong(int max) {
    return 'Code must be $max characters or fewer.';
  }

  @override
  String get masterDataNameRequired => 'Name is required.';

  @override
  String masterDataNameTooLong(int max) {
    return 'Name must be $max characters or fewer.';
  }

  @override
  String get masterDataPlantRequired => 'Select a plant.';

  @override
  String get masterDataPartTypeRequired => 'Select a part type.';

  @override
  String get masterDataAnswerKeyRequired => 'Select an answer key.';

  @override
  String get masterDataNoPlantsAvailable => 'No plants yet. Add a plant first.';

  @override
  String get masterDataNoPartTypesAvailable =>
      'No part types yet. Add a part type first.';

  @override
  String get masterDataLoading => 'Loading master data…';

  @override
  String get masterDataLoadingHint => 'Fetching the latest data.';

  @override
  String get masterDataLoadFailed => 'Failed to load master data';

  @override
  String get masterDataEmptyTitle => 'No records yet';

  @override
  String get masterDataEmptyPlants =>
      'Add a plant to start managing master data.';

  @override
  String get masterDataEmptyPartTypes => 'Add a part type to group samples.';

  @override
  String get masterDataEmptyTeams => 'Add a team and link it to a plant.';

  @override
  String get masterDataEmptySamples =>
      'Add a sample together with its answer key.';

  @override
  String get masterDataEmptyLines =>
      'Add a production line and link it to a plant.';

  @override
  String get masterDataSearchHint => 'Search master data';

  @override
  String masterDataRecordCount(int count) {
    return '$count records';
  }

  @override
  String get masterDataLoadMore => 'Load more';

  @override
  String masterDataSamplesCount(int count) {
    return '$count samples';
  }

  @override
  String masterDataTeamPlant(String plant) {
    return 'Plant: $plant';
  }

  @override
  String masterDataSamplePartType(String partType) {
    return 'Part type: $partType';
  }

  @override
  String get masterDataSaved => 'Master data saved.';

  @override
  String get masterDataDeleted => 'Master data deleted.';

  @override
  String get masterDataDeleteTitle => 'Delete master data?';

  @override
  String masterDataDeleteMessage(String name) {
    return '\"$name\" will be deleted. This action cannot be undone.';
  }

  @override
  String get masterDataKeyHistoryTitle => 'Answer key history';

  @override
  String get masterDataLoadingHistory => 'Loading history…';

  @override
  String get masterDataLoadingHistoryHint => 'Fetching answer-key changes.';

  @override
  String get masterDataKeyHistoryEmptyTitle => 'No history yet';

  @override
  String get masterDataKeyHistoryEmpty =>
      'Answer-key changes for this sample will appear here.';

  @override
  String masterDataKeyHistoryChangedBy(String name) {
    return 'Changed by $name';
  }

  @override
  String get actionCopy => 'Copy';

  @override
  String get actionClose => 'Close';

  @override
  String get actionSave => 'Save';

  @override
  String get actionSelect => 'Select';

  @override
  String get sidebarAdministration => 'Administration';

  @override
  String get sidebarUsers => 'Users';

  @override
  String get sidebarActivityLogs => 'Activity log';

  @override
  String get activityLogsTitle => 'Activity log';

  @override
  String get activityLogsSubtitle => 'Read-only administrative record.';

  @override
  String activityLogsRecordCount(int count) {
    return '$count entries';
  }

  @override
  String get activityLogsLoading => 'Loading activity log';

  @override
  String get activityLogsLoadingHint => 'Preparing the latest entries.';

  @override
  String get activityLogsLoadFailed => 'Activity log could not be loaded';

  @override
  String get activityLogsEmptyTitle => 'No activity yet';

  @override
  String get activityLogsEmptyMessage =>
      'No entries match the current filters.';

  @override
  String get activityLogsLoadMore => 'Load more';

  @override
  String get activityLogsFilter => 'Filter';

  @override
  String get activityLogsAllActions => 'All actions';

  @override
  String get activityLogsFilterAction => 'Action';

  @override
  String get activityLogsFilterActor => 'Actor ID';

  @override
  String get activityLogsFilterActorHint =>
      'User UUID, comma-separated for several';

  @override
  String get activityLogsFilterSubjectType => 'Subject type';

  @override
  String get activityLogsAllSubjectTypes => 'All types';

  @override
  String get activityLogsFilterSubject => 'Subject ID';

  @override
  String get activityLogsFilterSubjectHint =>
      'User or session UUID, comma-separated';

  @override
  String get activityLogsFilterDateFrom => 'From date';

  @override
  String get activityLogsFilterDateTo => 'To date';

  @override
  String get activityLogsDateHint => 'YYYY-MM-DD';

  @override
  String get activityLogsClearFilters => 'Clear filters';

  @override
  String get activityLogsApplyFilters => 'Apply filters';

  @override
  String get activityLogsActionLabel => 'Action';

  @override
  String get activityLogsActorLabel => 'Actor';

  @override
  String get activityLogsSubjectLabel => 'Subject';

  @override
  String get activityLogsTimeLabel => 'Time';

  @override
  String get activityLogsSystemActor => 'System';

  @override
  String get activityLogsUnknownSubject => 'Unknown subject';

  @override
  String get activityLogsSubjectUser => 'User';

  @override
  String get activityLogsSubjectSession => 'Session';

  @override
  String get activityLogActionUserCreated => 'User created';

  @override
  String get activityLogActionUserUpdated => 'User updated';

  @override
  String get activityLogActionUserImported => 'User imported';

  @override
  String get activityLogActionUserApproved => 'User approved';

  @override
  String get activityLogActionUserReactivated => 'User reactivated';

  @override
  String get activityLogActionUserDeactivated => 'User deactivated';

  @override
  String get activityLogActionUserDeleted => 'User deleted';

  @override
  String get activityLogActionUserPasswordReset => 'User password reset';

  @override
  String get activityLogActionSessionCreated => 'Session created';

  @override
  String get activityLogActionSessionUpdated => 'Session updated';

  @override
  String get activityLogActionSessionStarted => 'Session started';

  @override
  String get activityLogActionSessionClosed => 'Session closed';

  @override
  String get activityLogActionSessionDeleted => 'Session deleted';

  @override
  String get usersTitle => 'Users';

  @override
  String get usersSubtitle => 'Manage accounts, roles, statuses and teams.';

  @override
  String get usersAddAction => 'Add user';

  @override
  String get usersCreateTitle => 'Create user';

  @override
  String get usersEditTitle => 'Edit user';

  @override
  String get usersEmployeeCodeLabel => 'Employee code';

  @override
  String get usersEmployeeCodePlaceholder => 'Example: EMP-0001';

  @override
  String get usersEmployeeCodeRequired => 'Employee code is required.';

  @override
  String usersEmployeeCodeTooLong(int max) {
    return 'Employee code must be $max characters or fewer.';
  }

  @override
  String get usersNameLabel => 'Name';

  @override
  String get usersNamePlaceholder => 'User name';

  @override
  String get usersNameRequired => 'Name is required.';

  @override
  String usersNameTooLong(int max) {
    return 'Name must be $max characters or fewer.';
  }

  @override
  String get usersRoleLabel => 'Role';

  @override
  String get usersRoleRequired => 'A role is required.';

  @override
  String get usersTeamLabel => 'Team';

  @override
  String get usersTeamRequired => 'A team is required.';

  @override
  String get usersNoTeam => 'No team';

  @override
  String get usersNoTeamsAvailable =>
      'No teams yet. Add a team in Master Data first.';

  @override
  String get usersSelectTeamTitle => 'Select team';

  @override
  String get usersSearchHint => 'Search by name or employee code';

  @override
  String get usersAllStatuses => 'All statuses';

  @override
  String get usersAllRoles => 'All roles';

  @override
  String get usersAllTeams => 'All teams';

  @override
  String get usersFilterStatus => 'Status';

  @override
  String get usersFilterRole => 'Role';

  @override
  String get usersFilterTeam => 'Team';

  @override
  String get usersLoading => 'Loading users...';

  @override
  String get usersLoadingHint => 'Fetching users.';

  @override
  String get usersLoadFailed => 'Failed to load users.';

  @override
  String get usersEmptyTitle => 'No users yet.';

  @override
  String get usersEmptyMessage => 'Add a user to start managing accounts.';

  @override
  String usersRecordCount(int count) {
    return '$count users';
  }

  @override
  String get usersLoadMore => 'Load more';

  @override
  String get usersMoreActions => 'More actions';

  @override
  String get usersEditAction => 'Edit';

  @override
  String get usersApproveAction => 'Approve';

  @override
  String get usersApproveTitle => 'Approve user';

  @override
  String usersApproveMessage(String name) {
    return 'Pick a team for \"$name\" before approving the account.';
  }

  @override
  String get usersResetPasswordAction => 'Reset password';

  @override
  String get usersResetPasswordTitle => 'Reset password?';

  @override
  String usersResetPasswordMessage(String name) {
    return 'A new temporary password will be created for \"$name\". This session will be ended.';
  }

  @override
  String get usersTemporaryPasswordTitle => 'Temporary password';

  @override
  String usersTemporaryPasswordMessage(String name) {
    return '\"$name\", provide this temporary password now. The password is shown only once.';
  }

  @override
  String get usersPasswordCopied => 'Password copied.';

  @override
  String get usersApproved => 'User approved.';

  @override
  String get usersUpdated => 'User saved.';

  @override
  String get usersReactivated => 'User reactivated.';

  @override
  String get usersDeactivated => 'User deactivated.';

  @override
  String get usersDeleted => 'User deleted.';

  @override
  String get usersDeactivateTitle => 'Deactivate user?';

  @override
  String usersDeactivateMessage(String name) {
    return '\"$name\" will not be able to sign in until reactivated.';
  }

  @override
  String get usersDeleteTitle => 'Delete user?';

  @override
  String usersDeleteMessage(String name) {
    return '\"$name\" will be deleted. This action cannot be undone.';
  }

  @override
  String get usersMustChangePassword => 'Password change required';

  @override
  String get usersSelfBadge => 'You';

  @override
  String usersTeamValue(String team) {
    return 'Team: $team';
  }

  @override
  String usersLineValue(String line) {
    return 'Line: $line';
  }

  @override
  String get usersCreated => 'User created.';

  @override
  String get usersReactivateTitle => 'Reactivate user';

  @override
  String usersReactivateMessage(String name) {
    return 'Pick a team for \"$name\" because this account has no team.';
  }

  @override
  String get usersDeactivateAction => 'Deactivate';

  @override
  String get usersDeleteAction => 'Delete';

  @override
  String get usersReactivateAction => 'Reactivate';

  @override
  String get sessionsCreateTitle => 'Create Inspection Session';

  @override
  String get sessionsDateLabel => 'Inspection Date';

  @override
  String get sessionsDateRequired => 'Inspection date is required.';

  @override
  String get sessionsTeamLabel => 'Team';

  @override
  String get sessionsSelectTeam => 'Select team';

  @override
  String get sessionsTeamRequired => 'A team is required.';

  @override
  String get sessionsPartTypeLabel => 'Part type';

  @override
  String get sessionsDetailPartTypes => 'Part types';

  @override
  String get sessionsPartTypeRequired => 'Select at least one part type.';

  @override
  String get sessionsPartTypeHint =>
      'Select one or more part types. Samples from every selected type are available in the same session.';

  @override
  String get sessionsSampleRequired => 'At least one sample must be selected.';

  @override
  String get sessionsPrimarySampleRequired =>
      'Keep at least one sample from the session\'s original part type.';

  @override
  String get sessionsNoActiveInspectors => 'No active inspectors in this team.';

  @override
  String get sessionsParticipantRequired => 'Select at least one inspector.';

  @override
  String sessionsResponseTimeLabel(int seconds) {
    return 'Response Time Limit (${seconds}s)';
  }

  @override
  String sessionsSampleCount(int count) {
    return '$count samples available';
  }

  @override
  String get sessionsSampleOrderHint =>
      'Inspection order follows the order in which samples are selected.';

  @override
  String get sessionsSampleSearchLabel => 'Sample Search';

  @override
  String get sessionsSampleSearchHint => 'Enter sample code';

  @override
  String get sessionsInspectorSearchLabel => 'Search inspectors';

  @override
  String get sessionsInspectorSearchHint => 'Enter name or TT ID';

  @override
  String sessionsParticipantsLabel(int count) {
    return '$count inspectors selected';
  }

  @override
  String get sessionsNoSamples =>
      'No samples available. Add samples in Master Data first.';

  @override
  String get sessionsCreating => 'Creating session...';

  @override
  String get sessionsNoReferenceData =>
      'Reference data (teams, part types, inspectors) not ready. Fill in Master Data first.';

  @override
  String get sessionsCreateAction => 'Create new session';

  @override
  String get sessionsCreateDescription =>
      'Ready to create an inspection session. Fill in Master Data first (teams, part types, samples, and inspectors).';

  @override
  String get sessionsEditTitle => 'Edit draft session';

  @override
  String get sessionsImmutableHint =>
      'Team cannot be changed. The session\'s original part type stays included; other part types can be added or removed through samples.';

  @override
  String get sessionsDetailEditAction => 'Edit session';

  @override
  String get sessionsDetailEditSuccess => 'Draft session updated.';

  @override
  String get sessionsDetailTitle => 'Session details';

  @override
  String get sessionsDetailDate => 'Date';

  @override
  String get sessionsDetailTimeLimit => 'Time limit';

  @override
  String sessionsDetailSeconds(int seconds) {
    return '$seconds seconds';
  }

  @override
  String sessionsDetailSamples(int count) {
    return '$count samples';
  }

  @override
  String sessionsDetailParticipants(int count) {
    return '$count participants';
  }

  @override
  String get sessionsDetailAnswerKey => 'Answer key';

  @override
  String get sessionsDetailComplete => 'Complete';

  @override
  String get sessionsDetailInProgress => 'In progress';

  @override
  String get sessionsDetailNoSamples => 'No samples yet.';

  @override
  String get sessionsDetailNoParticipants => 'No participants yet.';

  @override
  String get sessionsDetailNotFound => 'Session not found.';

  @override
  String get sessionsDetailStartAction => 'Start session';

  @override
  String get sessionsDetailStartTitle => 'Start this session?';

  @override
  String get sessionsDetailStartMessage =>
      'Once started, the samples, participants and time limit can no longer be changed.';

  @override
  String get sessionsDetailStartSuccess => 'Session started.';

  @override
  String get sessionsDetailDeleteAction => 'Delete session';

  @override
  String get sessionsDetailDeleteTitle => 'Delete this session?';

  @override
  String get sessionsDetailDeleteMessage =>
      'The draft session will be permanently deleted.';

  @override
  String get outcomeAnswered => 'Answered';

  @override
  String get outcomeTimedOut => 'Timed out';

  @override
  String get outcomeUnknown => 'Unrecognized outcome';

  @override
  String get resultsPageTitle => 'Inspection results';

  @override
  String get resultsOpenAction => 'View results';

  @override
  String get resultsEmpty =>
      'No stored results yet. A draft or not-yet-started session has no results.';

  @override
  String get resultsNoResults => 'This participant has no stored results.';

  @override
  String resultsStoredCount(int count) {
    return '$count stored results';
  }

  @override
  String resultsTimedOutCount(int count) {
    return '$count timed out';
  }

  @override
  String get resultsVerdict => 'Verdict';

  @override
  String get resultsResponseTime => 'Response time';

  @override
  String get resultsAnsweredAt => 'Answered at';

  @override
  String resultsResponseTimeValue(String seconds) {
    return '$seconds s';
  }

  @override
  String get inspectionRunTitle => 'Inspection';

  @override
  String get inspectionRunPreparing => 'Preparing inspection...';

  @override
  String get inspectionRunLoadFailed => 'Inspection could not be loaded';

  @override
  String inspectionRunProgress(int answered, int total) {
    return '$answered of $total samples answered';
  }

  @override
  String inspectionRunSamplePosition(int position, int total) {
    return 'Sample $position of $total';
  }

  @override
  String inspectionRunSamplePositionOnly(int position) {
    return 'Sample $position';
  }

  @override
  String inspectionRunElapsed(String seconds) {
    return 'Response time $seconds s';
  }

  @override
  String inspectionRunRemaining(String seconds) {
    return 'Time left $seconds s';
  }

  @override
  String get inspectionRunAnswerPrompt =>
      'Decide the inspection result for this sample.';

  @override
  String get inspectionRunTimeLimitNote =>
      'When the time limit is reached, the sample is automatically recorded as timed out.';

  @override
  String get inspectionRunSaving => 'Saving answer...';

  @override
  String get inspectionRunSubmitFailed =>
      'The answer was not stored. Resend the same answer or reload the sample.';

  @override
  String get inspectionRunRetrySubmit => 'Resend';

  @override
  String get inspectionRunReload => 'Reload sample';

  @override
  String get inspectionRunFinishedTitle => 'Inspection complete';

  @override
  String get inspectionRunFinishedMessage =>
      'Every sample has been answered and stored.';

  @override
  String get inspectionRunClosedTitle => 'No more samples';

  @override
  String get inspectionRunClosedMessage =>
      'The session is finished or closed. New samples cannot be answered.';

  @override
  String get inspectionRunOpenResults => 'View my results';

  @override
  String get inspectionRunStartAction => 'Start inspection';

  @override
  String get sessionsDetailDeleteSuccess => 'Session deleted.';

  @override
  String get usersImportAction => 'Import users';

  @override
  String get usersImportTitle => 'Import users';

  @override
  String get usersImportSubtitle =>
      'Choose a CSV or XLSX file to review changes before applying them.';

  @override
  String get usersImportTemplateTitle => 'Download template';

  @override
  String get usersImportTemplateSubtitle =>
      'Download an empty template, then fill it with user data.';

  @override
  String get usersImportTemplateFormatXlsx => 'Excel (.xlsx)';

  @override
  String get usersImportTemplateFormatCsv => 'CSV (.csv)';

  @override
  String get usersImportTemplateDownload => 'Download template';

  @override
  String get usersImportTemplateLoading => 'Downloading template...';

  @override
  String usersImportTemplateOpened(String fileName) {
    return 'Template opened: $fileName';
  }

  @override
  String get usersImportPickFile => 'Choose file';

  @override
  String usersImportSelectedFile(String fileName) {
    return 'File: $fileName';
  }

  @override
  String get usersImportPreviewAction => 'Review';

  @override
  String get usersImportPreviewLoading => 'Preparing review...';

  @override
  String get usersImportPreviewTitle => 'Import review';

  @override
  String usersImportExpiresAt(String time) {
    return 'Valid until $time';
  }

  @override
  String usersImportCounts(int create, int update, int skip) {
    return 'Create $create, update $update, skip $skip';
  }

  @override
  String usersImportRow(int row) {
    return 'Row $row';
  }

  @override
  String get usersImportActionCreate => 'Create';

  @override
  String get usersImportActionUpdate => 'Update';

  @override
  String get usersImportActionSkip => 'Skip';

  @override
  String get usersImportActionCreated => 'Created';

  @override
  String get usersImportActionUpdated => 'Updated';

  @override
  String get usersImportActionReset => 'Password reset';

  @override
  String get usersImportActionSkipped => 'Skipped';

  @override
  String get usersImportConfirm => 'Apply import';

  @override
  String get usersImportConfirming => 'Applying import...';

  @override
  String get usersImportConfirmTitle => 'Import results';

  @override
  String usersImportConfirmCounts(
    int created,
    int updated,
    int reset,
    int skipped,
  ) {
    return 'Created $created, updated $updated, reset $reset, skipped $skipped';
  }

  @override
  String usersImportTemporaryPassword(String password) {
    return 'Temporary password: $password';
  }

  @override
  String get usersImportCopyPassword => 'Copy password';

  @override
  String get usersImportPasswordNotice =>
      'The temporary password is shown once. Copy it now.';

  @override
  String get usersImportClose => 'Close';

  @override
  String get usersImportInvalidFile => 'Choose a CSV or XLSX file.';

  @override
  String get usersImportSuccess => 'Import applied.';

  @override
  String get usersImportIssueEmployeeCodeRequired =>
      'Employee code is required.';

  @override
  String get usersImportIssueEmployeeCodeTooLong =>
      'Employee code is too long.';

  @override
  String get usersImportIssueNameRequired => 'Name is required.';

  @override
  String get usersImportIssueNameTooLong => 'Name is too long.';

  @override
  String get usersImportIssueResetPasswordInvalid =>
      'The reset password value is invalid.';

  @override
  String get usersImportIssueTeamNotFound => 'Team not found.';

  @override
  String get usersImportIssueTeamNameAmbiguous =>
      'The team name is not unique.';

  @override
  String get usersImportIssueLineNotFound =>
      'The production line is not found.';

  @override
  String get usersImportIssueDuplicateInFile =>
      'Duplicate employee code in the file.';

  @override
  String get usersImportIssueEmployeeCodeDeleted =>
      'This employee code cannot be reused.';

  @override
  String get reportExportAction => 'Export evaluation';

  @override
  String get reportExportTitle => 'Export evaluation';

  @override
  String get reportExportFormatLabel => 'Format';

  @override
  String get reportExportFormatXlsx => 'XLSX';

  @override
  String get reportExportFormatCsv => 'CSV';

  @override
  String get reportExportQueue => 'Create file';

  @override
  String get reportExportQueueing => 'Creating file...';

  @override
  String get reportExportQueued => 'The file is being created.';

  @override
  String get reportExportStatusPending => 'Pending';

  @override
  String get reportExportStatusProcessing => 'Processing';

  @override
  String get reportExportStatusCompleted => 'Completed';

  @override
  String get reportExportStatusFailed => 'Failed';

  @override
  String reportExportFileName(String fileName) {
    return 'File name: $fileName';
  }

  @override
  String get reportExportOpen => 'Open file';

  @override
  String get reportExportRefresh => 'Refresh status';

  @override
  String get reportExportUnavailable => 'The file is not available yet.';

  @override
  String get reportExportFailed => 'Export failed. Try again.';

  @override
  String get reportExportUnknownStatus => 'Unknown status';

  @override
  String get reportExportPollingStopped =>
      'Status checks stopped after the polling limit. Use \"Refresh status\" to try again.';

  @override
  String get agreementJudgement => 'Judgement';
}
