import 'package:flutter/foundation.dart';

import '../../constants/app_enums.dart';

/// Body of `POST /sessions`.
///
/// All fields are required except `response_time_limit_ms`, which the backend
/// defaults to 90000 ms when omitted. [partTypeId] is the immutable primary
/// part type; [sampleIds] are master-data sample ids in inspection order and
/// may include other part types, provided at least one sample belongs to the
/// primary part type. Participants must be active inspectors of [teamId].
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

/// Body of `PATCH /sessions/{session}`.
///
/// Only fields supplied by the caller are sent. `team_id` and `part_type_id`
/// are immutable and deliberately absent. At least one field is required by
/// the contract.
@immutable
class UpdateSessionRequest {
  const UpdateSessionRequest({
    this.sessionDate,
    this.responseTimeLimitMs,
    this.sampleIds,
    this.participantIds,
  }) : assert(
         sessionDate != null ||
             responseTimeLimitMs != null ||
             sampleIds != null ||
             participantIds != null,
         'PATCH /sessions/{session} requires at least one field.',
       );

  /// `YYYY-MM-DD`.
  final String? sessionDate;

  /// 5000-600000. Omitted when `null`.
  final int? responseTimeLimitMs;

  /// Master-data sample ids in the new inspection order. Omitted when `null`.
  final List<int>? sampleIds;

  /// Public inspector UUIDs. Omitted when `null`.
  final List<String>? participantIds;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (sessionDate != null) 'session_date': sessionDate,
      if (responseTimeLimitMs != null)
        'response_time_limit_ms': responseTimeLimitMs,
      if (sampleIds != null) 'sample_ids': sampleIds,
      if (participantIds != null) 'participant_ids': participantIds,
    };
  }
}

/// Body of `POST /sessions/{session}/results`.
///
/// One outcome for the current sample. A `timed_out` outcome carries no
/// verdict, and its `response_time_ms` is the session limit the client reached.
@immutable
class SubmitResultRequest {
  const SubmitResultRequest({
    required this.sessionSampleId,
    required this.outcome,
    this.verdict,
    required this.responseTimeMs,
    required this.answeredAt,
  }) : assert(
         (outcome == SessionOutcome.answered) == (verdict != null),
         'An answered outcome requires a verdict; a timed-out outcome must '
         'not carry one.',
       );

  /// Session sample id, only meaningful inside this session.
  final int sessionSampleId;

  final SessionOutcome outcome;

  /// Required for `answered`, omitted for `timed_out`.
  final Verdict? verdict;

  /// Elapsed stopwatch time measured on the device, in whole milliseconds.
  final int responseTimeMs;

  /// Device time of the answer, stored by the backend for audit.
  final DateTime answeredAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'session_sample_id': sessionSampleId,
      'outcome': outcome.apiValue,
      if (outcome == SessionOutcome.answered) 'verdict': ?verdict?.apiValue,
      'response_time_ms': responseTimeMs,
      'answered_at': answeredAt.toUtc().toIso8601String(),
    };
  }
}
