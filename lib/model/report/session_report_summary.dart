import 'package:flutter/foundation.dart';

import '../../constants/app_enums.dart';
import '../model_json.dart';

/// Read-only session header shared by the report endpoints.
///
/// Mirrors the `session` object of
/// `GET /api/v1/sessions/{session}/evaluation` and
/// `GET /api/v1/sessions/{session}/results`. It is a summary, not a full
/// [SessionDetail].
@immutable
class SessionReportSummary {
  const SessionReportSummary({
    this.id,
    this.token,
    this.status,
    this.sessionDate,
    this.partTypeId,
    this.partTypeIds = const <int>[],
    this.responseTimeLimitMs,
    this.startedAt,
    this.completedAt,
    this.samplesCount,
    this.participantsCount,
  });

  factory SessionReportSummary.fromJson(Map<String, dynamic> json) {
    return SessionReportSummary(
      id: readString(json, 'id'),
      token: readString(json, 'token'),
      status: SessionStatus.tryParse(json['status']),
      sessionDate: readDateTime(json, 'session_date'),
      partTypeId: readInt(json, 'part_type_id'),
      partTypeIds: readIntList(json, 'part_type_ids'),
      responseTimeLimitMs: readInt(json, 'response_time_limit_ms'),
      startedAt: readDateTime(json, 'started_at'),
      completedAt: readDateTime(json, 'completed_at'),
      samplesCount: readInt(json, 'samples_count'),
      participantsCount: readInt(json, 'participants_count'),
    );
  }

  /// Public session UUID, serialized by the backend as `id`.
  final String? id;

  /// Short, human-readable session token, for example `SES-2026-0001`.
  final String? token;

  /// `null` when the backend returns an unknown status value.
  final SessionStatus? status;

  /// Date-only value, for example `2026-11-12`.
  final DateTime? sessionDate;

  /// Primary part type and every part type included in the session.
  final int? partTypeId;
  final List<int> partTypeIds;

  final int? responseTimeLimitMs;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final int? samplesCount;
  final int? participantsCount;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    putIfNotNull(json, 'id', id);
    putIfNotNull(json, 'token', token);
    putIfNotNull(json, 'status', status?.apiValue);
    putIfNotNull(json, 'session_date', sessionDate?.toIso8601String());
    putIfNotNull(json, 'part_type_id', partTypeId);
    if (partTypeIds.isNotEmpty) {
      json['part_type_ids'] = partTypeIds;
    }
    putIfNotNull(json, 'response_time_limit_ms', responseTimeLimitMs);
    putIfNotNull(json, 'started_at', startedAt?.toIso8601String());
    putIfNotNull(json, 'completed_at', completedAt?.toIso8601String());
    putIfNotNull(json, 'samples_count', samplesCount);
    putIfNotNull(json, 'participants_count', participantsCount);
    return json;
  }
}
