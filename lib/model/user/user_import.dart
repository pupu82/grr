import 'package:flutter/foundation.dart';

import '../model_json.dart';

/// Accepted formats of the empty spreadsheet template.
///
/// The values are the backend query parameter values and must be sent unchanged.
enum ImportTemplateFormat {
  xlsx('xlsx'),
  csv('csv');

  const ImportTemplateFormat(this.apiValue);

  final String apiValue;

  /// Parses a backend value, returning `null` for unknown values.
  static ImportTemplateFormat? tryParse(Object? value) {
    if (value is! String) {
      return null;
    }
    final normalized = value.trim().toLowerCase();
    for (final format in ImportTemplateFormat.values) {
      if (format.apiValue == normalized) {
        return format;
      }
    }
    return null;
  }
}

/// Raw bytes of an empty import template returned by the backend.
///
/// The endpoint returns a file body, not JSON. [fileName] is read from the
/// `Content-Disposition` header; the fallback is a generic local name because
/// the contract does not fix the template's server file name.
@immutable
class UserImportTemplateDownload {
  const UserImportTemplateDownload({
    required this.fileName,
    required this.format,
    required this.bytes,
  });

  final String fileName;
  final ImportTemplateFormat format;
  final Uint8List bytes;

  @override
  String toString() =>
      'UserImportTemplateDownload(fileName: $fileName, '
      'format: ${format.apiValue}, bytes: ${bytes.length})';
}

/// Action proposed for one row of a spreadsheet preview.
///
/// The values are contract identifiers and must never be translated before
/// being read from or compared with the backend.
enum UserImportPreviewAction {
  create('create'),
  update('update'),
  skip('skip');

  const UserImportPreviewAction(this.apiValue);

  /// Exact value received from the backend.
  final String apiValue;

  /// Parses a backend value, returning `null` for unknown values.
  static UserImportPreviewAction? tryParse(Object? value) {
    if (value is! String) {
      return null;
    }
    final normalized = value.trim().toLowerCase();
    for (final action in UserImportPreviewAction.values) {
      if (action.apiValue == normalized) {
        return action;
      }
    }
    return null;
  }
}

/// Action actually applied to one row when a preview is confirmed.
enum UserImportConfirmAction {
  created('created'),
  updated('updated'),
  reset('reset'),
  skipped('skipped');

  const UserImportConfirmAction(this.apiValue);

  /// Exact value received from the backend.
  final String apiValue;

  /// Parses a backend value, returning `null` for unknown values.
  static UserImportConfirmAction? tryParse(Object? value) {
    if (value is! String) {
      return null;
    }
    final normalized = value.trim().toLowerCase();
    for (final action in UserImportConfirmAction.values) {
      if (action.apiValue == normalized) {
        return action;
      }
    }
    return null;
  }
}

/// Machine-readable reasons why a spreadsheet row cannot be applied.
///
/// Localized labels live in the UI layer; these values are unchanged API data.
enum UserImportIssueCode {
  employeeCodeRequired('employee_code_required'),
  employeeCodeTooLong('employee_code_too_long'),
  nameRequired('name_required'),
  nameTooLong('name_too_long'),
  resetPasswordInvalid('reset_password_invalid'),
  teamNotFound('team_not_found'),
  teamNameAmbiguous('team_name_ambiguous'),
  lineNotFound('line_not_found'),
  duplicateInFile('duplicate_in_file'),
  employeeCodeDeleted('employee_code_deleted');

  const UserImportIssueCode(this.apiValue);

  /// Exact value received from the backend.
  final String apiValue;

  /// Parses a backend value, returning `null` for unknown values.
  static UserImportIssueCode? tryParse(Object? value) {
    if (value is! String) {
      return null;
    }
    final normalized = value.trim().toLowerCase();
    for (final code in UserImportIssueCode.values) {
      if (code.apiValue == normalized) {
        return code;
      }
    }
    return null;
  }
}

List<UserImportIssueCode> _parseIssueCodes(Object? value) {
  if (value is! List) {
    return const <UserImportIssueCode>[];
  }
  return value
      .map(UserImportIssueCode.tryParse)
      .whereType<UserImportIssueCode>()
      .toList(growable: false);
}

/// Row counts of a preview. The backend always supplies these integers.
@immutable
class UserImportPreviewCounts {
  const UserImportPreviewCounts({
    required this.create,
    required this.update,
    required this.skip,
  });

  factory UserImportPreviewCounts.fromJson(Map<String, dynamic> json) {
    return UserImportPreviewCounts(
      create: readInt(json, 'create') ?? 0,
      update: readInt(json, 'update') ?? 0,
      skip: readInt(json, 'skip') ?? 0,
    );
  }

  final int create;
  final int update;
  final int skip;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'create': create,
    'update': update,
    'skip': skip,
  };

  @override
  bool operator ==(Object other) {
    return other is UserImportPreviewCounts &&
        other.create == create &&
        other.update == update &&
        other.skip == skip;
  }

  @override
  int get hashCode => Object.hash(create, update, skip);
}

/// One parsed spreadsheet row awaiting confirmation.
@immutable
class UserImportPreviewRow {
  const UserImportPreviewRow({
    required this.row,
    required this.employeeCode,
    required this.name,
    required this.resetPassword,
    required this.action,
    required this.issues,
    this.teamName,
    this.teamId,
    this.lineCode,
    this.lineId,
    this.userId,
  });

  factory UserImportPreviewRow.fromJson(Map<String, dynamic> json) {
    return UserImportPreviewRow(
      row: requireInt(json, 'row'),
      employeeCode: readString(json, 'employee_code') ?? '',
      name: readString(json, 'name') ?? '',
      resetPassword: readBool(json, 'reset_password') ?? false,
      action: UserImportPreviewAction.tryParse(json['action']),
      issues: _parseIssueCodes(json['issues']),
      teamName: readString(json, 'team_name'),
      teamId: readInt(json, 'team_id'),
      lineCode: readString(json, 'line_code'),
      lineId: readInt(json, 'line_id'),
      userId: readString(json, 'user_id'),
    );
  }

  /// One-based spreadsheet row number.
  final int row;
  final String employeeCode;
  final String name;
  final String? teamName;
  final bool resetPassword;

  /// `null` when the backend returns an action this client does not know.
  final UserImportPreviewAction? action;

  /// Known issue codes. Unknown codes are ignored instead of crashing the app.
  final List<UserImportIssueCode> issues;

  /// Internal team key, present only when a team was matched.
  final int? teamId;

  /// Line code from the spreadsheet, present when the row supplies one.
  final String? lineCode;

  /// Internal line key, present only when a line was matched.
  final int? lineId;

  /// Public user id when an existing account was matched.
  final String? userId;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'row': row,
      'employee_code': employeeCode,
      'name': name,
      'reset_password': resetPassword,
      'issues': issues.map((issue) => issue.apiValue).toList(growable: false),
    };
    putIfNotNull(json, 'action', action?.apiValue);
    putIfNotNull(json, 'team_name', teamName);
    putIfNotNull(json, 'team_id', teamId);
    putIfNotNull(json, 'line_code', lineCode);
    putIfNotNull(json, 'line_id', lineId);
    putIfNotNull(json, 'user_id', userId);
    return json;
  }

  @override
  bool operator ==(Object other) {
    return other is UserImportPreviewRow &&
        other.row == row &&
        other.employeeCode == employeeCode &&
        other.name == name &&
        other.teamName == teamName &&
        other.resetPassword == resetPassword &&
        other.action == action &&
        listEquals(other.issues, issues) &&
        other.teamId == teamId &&
        other.lineCode == lineCode &&
        other.lineId == lineId &&
        other.userId == userId;
  }

  @override
  int get hashCode => Object.hash(
    row,
    employeeCode,
    name,
    teamName,
    resetPassword,
    action,
    Object.hashAll(issues),
    teamId,
    lineCode,
    lineId,
    userId,
  );
}

/// Server-side preview created by `POST /users/import/preview`.
///
/// The preview creates no account and is short-lived; it is never persisted by
/// the client.
@immutable
class UserImportPreview {
  const UserImportPreview({
    required this.id,
    required this.filename,
    required this.counts,
    required this.rows,
    this.expiresAt,
  });

  factory UserImportPreview.fromJson(Map<String, dynamic> json) {
    final counts = asJsonMap(json['counts']);
    return UserImportPreview(
      id: requireString(json, 'id'),
      filename: requireString(json, 'filename'),
      counts: counts == null
          ? const UserImportPreviewCounts(create: 0, update: 0, skip: 0)
          : UserImportPreviewCounts.fromJson(counts),
      expiresAt: readDateTime(json, 'expires_at'),
      rows: asJsonMapList(json['rows'])
          .map(UserImportPreviewRow.fromJson)
          .toList(growable: false),
    );
  }

  /// Public uuid of the preview, used as the confirm path parameter.
  final String id;
  final String filename;
  final UserImportPreviewCounts counts;
  final DateTime? expiresAt;
  final List<UserImportPreviewRow> rows;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'id': id,
      'filename': filename,
      'counts': counts.toJson(),
      'rows': rows.map((row) => row.toJson()).toList(growable: false),
    };
    putIfNotNull(json, 'expires_at', expiresAt?.toIso8601String());
    return json;
  }
}

/// Minimal user object returned inside a confirmation result.
@immutable
class UserImportResultUser {
  const UserImportResultUser({
    required this.uuid,
    required this.employeeCode,
    required this.name,
  });

  factory UserImportResultUser.fromJson(Map<String, dynamic> json) {
    final employeeCode = requireString(json, 'employee_code');
    return UserImportResultUser(
      uuid: requireString(json, 'id'),
      employeeCode: employeeCode,
      name: readString(json, 'name') ?? employeeCode,
    );
  }

  /// Public uuid of the affected account.
  final String uuid;
  final String employeeCode;
  final String name;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': uuid,
    'employee_code': employeeCode,
    'name': name,
  };

  @override
  bool operator ==(Object other) {
    return other is UserImportResultUser &&
        other.uuid == uuid &&
        other.employeeCode == employeeCode &&
        other.name == name;
  }

  @override
  int get hashCode => Object.hash(uuid, employeeCode, name);
}

/// Row counts of a confirmation response.
@immutable
class UserImportConfirmCounts {
  const UserImportConfirmCounts({
    required this.created,
    required this.updated,
    required this.reset,
    required this.skipped,
  });

  factory UserImportConfirmCounts.fromJson(Map<String, dynamic> json) {
    return UserImportConfirmCounts(
      created: readInt(json, 'created') ?? 0,
      updated: readInt(json, 'updated') ?? 0,
      reset: readInt(json, 'reset') ?? 0,
      skipped: readInt(json, 'skipped') ?? 0,
    );
  }

  final int created;
  final int updated;
  final int reset;
  final int skipped;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'created': created,
    'updated': updated,
    'reset': reset,
    'skipped': skipped,
  };

  @override
  bool operator ==(Object other) {
    return other is UserImportConfirmCounts &&
        other.created == created &&
        other.updated == updated &&
        other.reset == reset &&
        other.skipped == skipped;
  }

  @override
  int get hashCode => Object.hash(created, updated, reset, skipped);
}

/// Outcome of one applied spreadsheet row.
@immutable
class UserImportConfirmResult {
  const UserImportConfirmResult({
    required this.row,
    required this.employeeCode,
    required this.action,
    required this.issues,
    this.user,
    this.temporaryPassword,
  });

  factory UserImportConfirmResult.fromJson(Map<String, dynamic> json) {
    final user = asJsonMap(json['user']);
    return UserImportConfirmResult(
      row: requireInt(json, 'row'),
      employeeCode: readString(json, 'employee_code') ?? '',
      action: UserImportConfirmAction.tryParse(json['action']),
      issues: _parseIssueCodes(json['issues']),
      user: user == null ? null : UserImportResultUser.fromJson(user),
      temporaryPassword: readString(json, 'temporary_password'),
    );
  }

  final int row;
  final String employeeCode;

  /// `null` when the backend returns an action this client does not know.
  final UserImportConfirmAction? action;
  final List<UserImportIssueCode> issues;
  final UserImportResultUser? user;

  /// Non-null only for `created` and `reset` rows, and only in this response.
  ///
  /// Never persist, log or send this value back to the backend.
  final String? temporaryPassword;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'row': row,
      'employee_code': employeeCode,
      'issues': issues.map((issue) => issue.apiValue).toList(growable: false),
    };
    putIfNotNull(json, 'action', action?.apiValue);
    putIfNotNull(json, 'user', user?.toJson());
    // Serialization is provided for tests and model round-trips only. The
    // password must never be stored or transmitted again.
    putIfNotNull(json, 'temporary_password', temporaryPassword);
    return json;
  }

  /// Keeps the one-time password out of any log or diagnostic output.
  @override
  String toString() {
    return 'UserImportConfirmResult(row: $row, employeeCode: $employeeCode, '
        'action: $action, hasTemporaryPassword: ${temporaryPassword != null})';
  }
}

/// Result of `POST /users/import/{batch}/confirm`.
@immutable
class UserImportConfirmation {
  const UserImportConfirmation({
    required this.importBatchId,
    required this.counts,
    required this.results,
  });

  factory UserImportConfirmation.fromJson(Map<String, dynamic> json) {
    final counts = asJsonMap(json['counts']);
    return UserImportConfirmation(
      importBatchId: requireString(json, 'import_batch_id'),
      counts: counts == null
          ? const UserImportConfirmCounts(
              created: 0,
              updated: 0,
              reset: 0,
              skipped: 0,
            )
          : UserImportConfirmCounts.fromJson(counts),
      results: asJsonMapList(json['results'])
          .map(UserImportConfirmResult.fromJson)
          .toList(growable: false),
    );
  }

  final String importBatchId;
  final UserImportConfirmCounts counts;
  final List<UserImportConfirmResult> results;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'import_batch_id': importBatchId,
    'counts': counts.toJson(),
    'results': results.map((result) => result.toJson()).toList(growable: false),
  };

  /// The contained results redact their own one-time passwords.
  @override
  String toString() {
    return 'UserImportConfirmation(importBatchId: $importBatchId, '
        'results: ${results.length})';
  }
}
