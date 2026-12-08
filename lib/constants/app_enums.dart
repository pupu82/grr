/// Roles supported by the Attribute Agreement Analysis backend.
///
/// Flutter only uses these values for presentation. Laravel remains the
/// authorization authority. Localized labels live in
/// `lib/utils/localized_labels.dart` so enums stay free of UI text.
enum UserRole {
  admin('admin'),
  manager('manager'),
  inspector('inspector');

  const UserRole(this.apiValue);

  /// Value expected by the backend contract.
  final String apiValue;

  /// Parses a backend role value, returning `null` for unknown values so an
  /// unexpected role never silently becomes a privileged one.
  static UserRole? tryParse(Object? value) {
    if (value is! String) {
      return null;
    }
    final normalized = value.trim().toLowerCase();
    for (final role in UserRole.values) {
      if (role.apiValue == normalized) {
        return role;
      }
    }
    return null;
  }
}

/// Account lifecycle status returned by the backend.
enum AccountStatus {
  pending('pending'),
  active('active'),
  inactive('inactive');

  const AccountStatus(this.apiValue);

  /// Value expected by the backend contract.
  final String apiValue;

  /// Parses a backend status value, returning `null` for unknown values.
  static AccountStatus? tryParse(Object? value) {
    if (value is! String) {
      return null;
    }
    final normalized = value.trim().toLowerCase();
    for (final status in AccountStatus.values) {
      if (status.apiValue == normalized) {
        return status;
      }
    }
    return null;
  }
}

/// How a user account was created.
///
/// Mirrors `App\Enums\RegistrationSource` in the Laravel application.
enum RegistrationSource {
  self('self'),
  admin('admin');

  const RegistrationSource(this.apiValue);

  /// Value expected by the backend contract.
  final String apiValue;

  /// Parses a backend value, returning `null` for unknown values.
  static RegistrationSource? tryParse(Object? value) {
    if (value is! String) {
      return null;
    }
    final normalized = value.trim().toLowerCase();
    for (final source in RegistrationSource.values) {
      if (source.apiValue == normalized) {
        return source;
      }
    }
    return null;
  }
}

/// Inspection session lifecycle.
///
/// Mirrors `App\Enums\SessionStatus` in the Laravel application. Session
/// endpoints are not part of the public contract yet, so this is used for data
/// modeling only.
enum SessionStatus {
  draft('draft'),
  inProgress('in_progress'),
  completed('completed');

  const SessionStatus(this.apiValue);

  /// Value expected by the backend contract.
  final String apiValue;

  /// Parses a backend value, returning `null` for unknown values.
  static SessionStatus? tryParse(Object? value) {
    if (value is! String) {
      return null;
    }
    final normalized = value.trim().toLowerCase();
    for (final status in SessionStatus.values) {
      if (status.apiValue == normalized) {
        return status;
      }
    }
    return null;
  }
}

/// Session-level Attribute Agreement Analysis judgement returned by the backend.
///
/// Mirrors `agreement.judgement` in the evaluation response. The client only
/// displays the backend value; thresholds and per-participant judgement are not
/// returned by the contract and must never be derived locally.
enum Judgement {
  acceptable('acceptable'),
  marginal('marginal'),
  unacceptable('unacceptable');

  const Judgement(this.apiValue);

  /// Value expected by the backend contract.
  final String apiValue;

  /// Parses a backend value, returning `null` for unknown values.
  static Judgement? tryParse(Object? value) {
    if (value is! String) {
      return null;
    }
    final normalized = value.trim().toLowerCase();
    for (final judgement in Judgement.values) {
      if (judgement.apiValue == normalized) {
        return judgement;
      }
    }
    return null;
  }
}

/// Attribute inspection verdicts.
///
/// The contract defines the values as lowercase `good` and `defect`. They must
/// never be translated or replaced in API communication.
enum Verdict {
  good('good'),
  defect('defect');

  const Verdict(this.apiValue);

  /// Exact value sent to and received from the backend.
  final String apiValue;

  /// Parses a backend verdict value, returning `null` for unknown values.
  static Verdict? tryParse(Object? value) {
    if (value is! String) {
      return null;
    }
    final normalized = value.trim().toLowerCase();
    for (final verdict in Verdict.values) {
      if (verdict.apiValue == normalized) {
        return verdict;
      }
    }
    return null;
  }
}

/// Stored inspection outcome for one session sample.
///
/// Mirrors `App\Enums\Outcome`. A `timedOut` row has no verdict: it is missing
/// data and never counts as `good` or `defect`.
enum SessionOutcome {
  answered('answered'),
  timedOut('timed_out');

  const SessionOutcome(this.apiValue);

  /// Exact value sent to and received from the backend.
  final String apiValue;

  /// Parses a backend outcome value, returning `null` for unknown values.
  static SessionOutcome? tryParse(Object? value) {
    if (value is! String) {
      return null;
    }
    final normalized = value.trim().toLowerCase();
    for (final outcome in SessionOutcome.values) {
      if (outcome.apiValue == normalized) {
        return outcome;
      }
    }
    return null;
  }
}

/// Administrative activity recorded by Laravel.
///
/// Values are contract identifiers. They are never translated and only the
/// presentation layer maps them to localized labels.
enum ActivityLogAction {
  userCreated('user.created'),
  userUpdated('user.updated'),
  userImported('user.imported'),
  userApproved('user.approved'),
  userReactivated('user.reactivated'),
  userDeactivated('user.deactivated'),
  userDeleted('user.deleted'),
  userPasswordReset('user.password_reset'),
  sessionCreated('session.created'),
  sessionUpdated('session.updated'),
  sessionStarted('session.started'),
  sessionClosed('session.closed'),
  sessionDeleted('session.deleted');

  const ActivityLogAction(this.apiValue);

  /// Exact value sent to and received from the backend.
  final String apiValue;

  /// Parses a backend action, returning `null` for unknown values.
  static ActivityLogAction? tryParse(Object? value) {
    if (value is! String) {
      return null;
    }
    final normalized = value.trim().toLowerCase();
    for (final action in ActivityLogAction.values) {
      if (action.apiValue == normalized) {
        return action;
      }
    }
    return null;
  }
}

/// Resource type addressed by an activity log entry's `subject_id`.
enum ActivityLogSubjectType {
  user('user'),
  session('session');

  const ActivityLogSubjectType(this.apiValue);

  /// Exact value expected by the backend filter.
  final String apiValue;

  /// Parses a backend subject type, returning `null` for unknown values.
  static ActivityLogSubjectType? tryParse(Object? value) {
    if (value is! String) {
      return null;
    }
    final normalized = value.trim().toLowerCase();
    for (final type in ActivityLogSubjectType.values) {
      if (type.apiValue == normalized) {
        return type;
      }
    }
    return null;
  }
}

/// Stable, machine-readable error codes from the API contract.
///
/// Clients branch on these codes, never on the human-readable `message`.
enum ErrorCode {
  unauthenticated('unauthenticated'),
  invalidCredentials('invalid_credentials'),
  accountPending('account_pending'),
  accountInactive('account_inactive'),
  passwordChangeRequired('password_change_required'),
  forbidden('forbidden'),
  notFound('not_found'),
  methodNotAllowed('method_not_allowed'),
  validationFailed('validation_failed'),
  tooManyRequests('too_many_requests'),
  httpError('http_error');

  const ErrorCode(this.apiValue);

  /// Value expected by the backend contract.
  final String apiValue;

  /// Parses a backend error code, returning `null` for unknown values.
  static ErrorCode? tryParse(Object? value) {
    if (value is! String) {
      return null;
    }
    final normalized = value.trim().toLowerCase();
    for (final code in ErrorCode.values) {
      if (code.apiValue == normalized) {
        return code;
      }
    }
    return null;
  }
}

/// Client-side authentication lifecycle.
enum AuthStatus {
  /// The persisted session has not been read yet.
  unknown,
  authenticated,
  unauthenticated,
}
