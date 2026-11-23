import 'package:flutter/foundation.dart';

import '../../constants/app_enums.dart';
import '../model_json.dart';
import '../report/session_results.dart';
import 'session_detail.dart';

/// Parsed progress response of the inspector run flow.
///
/// Mirrors the `data` object returned by
/// `POST /api/v1/sessions/{session}/start-run`,
/// `GET /api/v1/sessions/{session}/current-sample` and
/// `POST /api/v1/sessions/{session}/results`.
@immutable
class InspectionProgress {
  const InspectionProgress({
    this.session,
    this.participant,
    this.currentSample,
    this.result,
    this.resultCreated,
  });

  factory InspectionProgress.fromResponse(Object? body) {
    final root = asJsonMap(body);
    if (root == null) {
      throw const FormatException('Progress response is not a JSON object.');
    }

    final payload = asJsonMap(root['data']) ?? root;
    return InspectionProgress.fromJson(payload);
  }

  factory InspectionProgress.fromJson(Map<String, dynamic> json) {
    final sessionJson = asJsonMap(json['session']);
    final participantJson = asJsonMap(json['participant']);
    final currentSampleJson = asJsonMap(json['current_sample']);
    final resultJson = asJsonMap(json['result']);

    return InspectionProgress(
      session: sessionJson == null
          ? null
          : InspectionProgressSession.fromJson(sessionJson),
      participant: participantJson == null
          ? null
          : InspectionParticipantProgress.fromJson(participantJson),
      currentSample: currentSampleJson == null
          ? null
          : SessionSample.fromJson(currentSampleJson),
      result: resultJson == null ? null : SessionResult.fromJson(resultJson),
      resultCreated: readBool(json, 'result_created'),
    );
  }

  final InspectionProgressSession? session;

  final InspectionParticipantProgress? participant;

  /// The next sample the inspector must answer, or `null` when nothing is left.
  ///
  /// The backend never includes `answer_key` in this object.
  final SessionSample? currentSample;

  /// The stored outcome returned by a submission. `null` on `start-run` and
  /// `current-sample`.
  final SessionResult? result;

  /// `true` for a new stored row (`201`), `false` for an idempotent repeat
  /// (`200`). `null` when the response did not include it.
  final bool? resultCreated;

  /// Whether the inspector has no sample left to answer.
  bool get isFinished => currentSample == null;

  /// Whether the session still accepts answers.
  bool get isSessionInProgress => session?.status == SessionStatus.inProgress;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    putIfNotNull(json, 'session', session?.toJson());
    putIfNotNull(json, 'participant', participant?.toJson());
    putIfNotNull(json, 'current_sample', currentSample?.toJson());
    putIfNotNull(json, 'result', result?.toJson());
    putIfNotNull(json, 'result_created', resultCreated);
    return json;
  }
}

/// Session header returned by the run-flow endpoints.
@immutable
class InspectionProgressSession {
  const InspectionProgressSession({
    this.id,
    this.token,
    this.status,
    this.responseTimeLimitMs,
    this.completedAt,
  });

  factory InspectionProgressSession.fromJson(Map<String, dynamic> json) {
    return InspectionProgressSession(
      id: readString(json, 'id'),
      token: readString(json, 'token'),
      status: SessionStatus.tryParse(json['status']),
      responseTimeLimitMs: readInt(json, 'response_time_limit_ms'),
      completedAt: readDateTime(json, 'completed_at'),
    );
  }

  /// Public session UUID.
  final String? id;

  final String? token;

  /// `null` when the backend returns an unknown status value.
  final SessionStatus? status;

  final int? responseTimeLimitMs;

  final DateTime? completedAt;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    putIfNotNull(json, 'id', id);
    putIfNotNull(json, 'token', token);
    putIfNotNull(json, 'status', status?.apiValue);
    putIfNotNull(json, 'response_time_limit_ms', responseTimeLimitMs);
    putIfNotNull(json, 'completed_at', completedAt?.toIso8601String());
    return json;
  }
}

/// Progress of the signed-in inspector inside one session.
@immutable
class InspectionParticipantProgress {
  const InspectionParticipantProgress({
    this.startedAt,
    this.completedAt,
    this.answeredCount,
    this.samplesCount,
    this.isComplete = false,
  });

  factory InspectionParticipantProgress.fromJson(Map<String, dynamic> json) {
    return InspectionParticipantProgress(
      startedAt: readDateTime(json, 'started_at'),
      completedAt: readDateTime(json, 'completed_at'),
      answeredCount: readInt(json, 'answered_count'),
      samplesCount: readInt(json, 'samples_count'),
      isComplete: readBool(json, 'is_complete') ?? false,
    );
  }

  final DateTime? startedAt;
  final DateTime? completedAt;

  /// Every stored outcome, including timeouts.
  final int? answeredCount;

  /// Total samples the participant must answer.
  final int? samplesCount;

  final bool isComplete;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    putIfNotNull(json, 'started_at', startedAt?.toIso8601String());
    putIfNotNull(json, 'completed_at', completedAt?.toIso8601String());
    putIfNotNull(json, 'answered_count', answeredCount);
    putIfNotNull(json, 'samples_count', samplesCount);
    putIfNotNull(json, 'is_complete', isComplete);
    return json;
  }
}
