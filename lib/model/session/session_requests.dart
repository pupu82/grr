import 'package:flutter/foundation.dart';

/// Body of `POST /sessions`.
///
/// All fields are required except `response_time_limit_ms`, which the backend
/// defaults to 90000 ms when omitted. The sample and participant ids must
/// belong to the same team and part type.
@immutable
class CreateSessionRequest {
  const CreateSessionRequest({
    required this.teamId,
    required this.partTypeId,
    required this.sessionDate,
    required this.sampleIds,
    required this.participantIds,
    this.responseTimeLimitMs,
  });

  final int teamId;
  final int partTypeId;

  /// `YYYY-MM-DD`.
  final String sessionDate;

  /// Master-data sample ids, in the strict inspection order.
  final List<int> sampleIds;

  /// Public inspector UUIDs, active and belonging to the same team.
  final List<String> participantIds;

  /// Optional, 5000-600000. Omitted when `null`.
  final int? responseTimeLimitMs;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'team_id': teamId,
      'part_type_id': partTypeId,
      'session_date': sessionDate,
      'sample_ids': sampleIds,
      'participant_ids': participantIds,
      if (responseTimeLimitMs != null)
        'response_time_limit_ms': responseTimeLimitMs,
    };
  }
}
