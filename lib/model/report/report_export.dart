import 'package:flutter/foundation.dart';

import '../model_json.dart';

/// File formats accepted by `POST /api/v1/sessions/{session}/exports`.
///
/// The values are backend identifiers and must never be translated. Unknown
/// values parse to `null` so a newer backend cannot crash an older client.
enum ReportExportFormat {
  xlsx('xlsx'),
  csv('csv');

  const ReportExportFormat(this.apiValue);

  /// Exact value expected by the backend.
  final String apiValue;

  /// Parses a backend format, returning `null` for unknown values.
  static ReportExportFormat? tryParse(Object? value) {
    if (value is! String) {
      return null;
    }
    final normalized = value.trim().toLowerCase();
    for (final format in ReportExportFormat.values) {
      if (format.apiValue == normalized) {
        return format;
      }
    }
    return null;
  }
}

/// Lifecycle of a queued report export.
///
/// Laravel owns the transition `pending` -> `processing` -> `completed` or
/// `failed`. Flutter only displays the value it receives.
enum ReportExportStatus {
  pending('pending'),
  processing('processing'),
  completed('completed'),
  failed('failed');

  const ReportExportStatus(this.apiValue);

  /// Exact value expected by the backend.
  final String apiValue;

  /// Whether no further status change is expected from the backend.
  bool get isTerminal =>
      this == ReportExportStatus.completed || this == ReportExportStatus.failed;

  /// Parses a backend status, returning `null` for unknown values.
  static ReportExportStatus? tryParse(Object? value) {
    if (value is! String) {
      return null;
    }
    final normalized = value.trim().toLowerCase();
    for (final status in ReportExportStatus.values) {
      if (status.apiValue == normalized) {
        return status;
      }
    }
    return null;
  }
}

/// One queued evaluation export returned by the Laravel API.
///
/// Mirrors the `report_export` object in `docs/api-contract.md`. No metric is
/// calculated here: the file contents and all values belong to the backend.
@immutable
class ReportExport {
  const ReportExport({
    required this.id,
    required this.sessionId,
    required this.format,
    required this.status,
    required this.fileName,
    required this.createdAt,
    this.downloadUrl,
    this.error,
    this.completedAt,
  });

  /// Parses the single-model response envelope (`{"data": {...}}`).
  factory ReportExport.fromResponse(Object? body) {
    final root = asJsonMap(body);
    if (root == null) {
      throw const FormatException('Report export response is not an object.');
    }
    return ReportExport.fromJson(asJsonMap(root['data']) ?? root);
  }

  factory ReportExport.fromJson(Map<String, dynamic> json) {
    return ReportExport(
      id: requireString(json, 'id'),
      sessionId: requireString(json, 'session_id'),
      format: ReportExportFormat.tryParse(json['format']),
      status: ReportExportStatus.tryParse(json['status']),
      fileName: requireString(json, 'file_name'),
      createdAt: requireDateTime(json, 'created_at'),
      downloadUrl: readString(json, 'download_url'),
      error: readString(json, 'error'),
      completedAt: readDateTime(json, 'completed_at'),
    );
  }

  /// Public export UUID, also used as the polling route parameter.
  final String id;

  /// Public UUID of the session the export belongs to.
  final String sessionId;

  /// `null` when the backend returns an unknown format.
  final ReportExportFormat? format;

  /// `null` when the backend returns an unknown status.
  final ReportExportStatus? status;

  /// Server-generated name, for example `aaa-evaluation-ses-2026-0001.csv`.
  final String fileName;

  /// Present only on `completed` exports, but parsed whatever the backend sends.
  final String? downloadUrl;

  /// Backend diagnostic for a `failed` export. Never shown verbatim to users.
  final String? error;

  final DateTime createdAt;
  final DateTime? completedAt;

  /// Whether the UI may offer to open the generated file.
  ///
  /// The contract exposes `download_url` only for completed exports; the extra
  /// status check protects against an out-of-order or unexpected payload.
  bool get canOpen =>
      status == ReportExportStatus.completed &&
      downloadUrl != null &&
      downloadUrl!.trim().isNotEmpty;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'id': id,
      'session_id': sessionId,
      'file_name': fileName,
      'created_at': createdAt.toIso8601String(),
    };
    putIfNotNull(json, 'format', format?.apiValue);
    putIfNotNull(json, 'status', status?.apiValue);
    putIfNotNull(json, 'download_url', downloadUrl);
    putIfNotNull(json, 'error', error);
    putIfNotNull(json, 'completed_at', completedAt?.toIso8601String());
    return json;
  }
}
