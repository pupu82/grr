import '../constants/app_enums.dart';
import '../generated/localization/app_localizations.dart';

/// Localized presentation of a backend role value.
String localizeRole(AppLocalizations l10n, UserRole? role) {
  return switch (role) {
    UserRole.admin => l10n.roleAdmin,
    UserRole.manager => l10n.roleManager,
    UserRole.inspector => l10n.roleInspector,
    null => l10n.roleUnknown,
  };
}

/// Localized presentation of a backend account status.
String localizeAccountStatus(AppLocalizations l10n, AccountStatus? status) {
  return switch (status) {
    AccountStatus.pending => l10n.statusPending,
    AccountStatus.active => l10n.statusActive,
    AccountStatus.inactive => l10n.statusInactive,
    null => l10n.unknownValue,
  };
}

/// Localized presentation of a backend verdict.
///
/// Only the label is translated; the API value stays `good` or `defect`.
String localizeVerdict(AppLocalizations l10n, Verdict verdict) {
  return switch (verdict) {
    Verdict.good => l10n.verdictGood,
    Verdict.defect => l10n.verdictDefect,
  };
}

/// Localized presentation of a backend session status.
String localizeSessionStatus(AppLocalizations l10n, SessionStatus? status) {
  return switch (status) {
    SessionStatus.draft => l10n.sessionStatusDraft,
    SessionStatus.inProgress => l10n.sessionStatusInProgress,
    SessionStatus.completed => l10n.sessionStatusCompleted,
    null => l10n.sessionStatusUnknown,
  };
}

/// Localized presentation of a stored inspection outcome.
///
/// Only the label is translated; the API value stays `answered` or `timed_out`.
String localizeOutcome(AppLocalizations l10n, SessionOutcome? outcome) {
  return switch (outcome) {
    SessionOutcome.answered => l10n.outcomeAnswered,
    SessionOutcome.timedOut => l10n.outcomeTimedOut,
    null => l10n.outcomeUnknown,
  };
}

/// Localized presentation of a backend activity log action.
///
/// Only the label is translated; the API value stays unchanged in requests and
/// filters. An unknown value is shown as unknown instead of crashing.
String localizeActivityLogAction(
  AppLocalizations l10n,
  ActivityLogAction? action,
) {
  return switch (action) {
    ActivityLogAction.userCreated => l10n.activityLogActionUserCreated,
    ActivityLogAction.userUpdated => l10n.activityLogActionUserUpdated,
    ActivityLogAction.userImported => l10n.activityLogActionUserImported,
    ActivityLogAction.userApproved => l10n.activityLogActionUserApproved,
    ActivityLogAction.userReactivated => l10n.activityLogActionUserReactivated,
    ActivityLogAction.userDeactivated => l10n.activityLogActionUserDeactivated,
    ActivityLogAction.userDeleted => l10n.activityLogActionUserDeleted,
    ActivityLogAction.userPasswordReset =>
      l10n.activityLogActionUserPasswordReset,
    ActivityLogAction.sessionCreated => l10n.activityLogActionSessionCreated,
    ActivityLogAction.sessionUpdated => l10n.activityLogActionSessionUpdated,
    ActivityLogAction.sessionStarted => l10n.activityLogActionSessionStarted,
    ActivityLogAction.sessionClosed => l10n.activityLogActionSessionClosed,
    ActivityLogAction.sessionDeleted => l10n.activityLogActionSessionDeleted,
    null => l10n.unknownValue,
  };
}

/// Localized presentation of an activity log subject type.
String localizeActivityLogSubjectType(
  AppLocalizations l10n,
  ActivityLogSubjectType? type,
) {
  return switch (type) {
    ActivityLogSubjectType.user => l10n.activityLogsSubjectUser,
    ActivityLogSubjectType.session => l10n.activityLogsSubjectSession,
    null => l10n.activityLogsUnknownSubject,
  };
}

/// Localized presentation of a backend judgement value.
///
/// Only the label is translated; the API value stays `acceptable`, `marginal`
/// or `unacceptable`.
String localizeJudgement(AppLocalizations l10n, Judgement? judgement) {
  return switch (judgement) {
    Judgement.acceptable => l10n.judgementAcceptable,
    Judgement.marginal => l10n.judgementMarginal,
    Judgement.unacceptable => l10n.judgementUnacceptable,
    null => l10n.unknownValue,
  };
}
