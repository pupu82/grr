import 'package:flutter/foundation.dart';

import '../../constants/app_enums.dart';
import '../model_json.dart';
import '../session/session_detail.dart';
import '../user/user.dart';
import 'session_report_summary.dart';

/// Parsed response of `GET /api/v1/sessions/{session}/results`.
///
/// Admin and Manager read every participant; an inspector only receives their
/// own participant row. The model never evaluates or re-orders the outcomes;
/// the backend already returns them ordered by sample `position`.
@immutable
class SessionResults {
  const SessionResults({
    this.session,
    this.samples = const <SessionSample>[],
    this.participants = const <SessionResultsParticipant>[],
  });

  factory SessionResults.fromResponse(Object? body) {
    final root = asJsonMap(body);
    if (root == null) {
      throw const FormatException('Results response is not a JSON object.');
    }

    final payload = asJsonMap(root['data']) ?? root;
    return SessionResults.fromJson(payload);
  }

  factory SessionResults.fromJson(Map<String, dynamic> json) {
    final sessionJson = asJsonMap(json['session']);

    return SessionResults(
      session: sessionJson == null
          ? null
          : SessionReportSummary.fromJson(sessionJson),
      samples: asJsonMapList(json['samples'])
          .map(SessionSample.fromJson)
          .toList(growable: false),
      participants: asJsonMapList(json['participants'])
          .map(SessionResultsParticipant.fromJson)
          .toList(growable: false),
    );
  }

  final SessionReportSummary? session;

  /// Session samples, including the answer key when the backend exposes it.
  final List<SessionSample> samples;

  final List<SessionResultsParticipant> participants;

  /// Whether no participant has a stored outcome yet.
  bool get hasResults =>
      participants.any((participant) => participant.results.isNotEmpty);

  /// Looks up the session sample a stored outcome belongs to.
  SessionSample? sampleFor(SessionResult result) {
    final sampleId = result.sessionSampleId;
    if (sampleId == null) {
      return null;
    }
    for (final sample in samples) {
      if (sample.id == sampleId) {
        return sample;
      }
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    putIfNotNull(json, 'session', session?.toJson());
    if (samples.isNotEmpty) {
      json['samples'] = samples
          .map((sample) => sample.toJson())
          .toList(growable: false);
    }
    if (participants.isNotEmpty) {
      json['participants'] = participants
          .map((participant) => participant.toJson())
          .toList(growable: false);
    }
    return json;
  }
}

/// One participant row of the results response.
@immutable
class SessionResultsParticipant {
  const SessionResultsParticipant({
    required this.id,
    this.user,
    this.startedAt,
    this.completedAt,
    this.resultsCount,
    this.timedOutCount,
    this.isComplete = false,
    this.results = const <SessionResult>[],
  });

  factory SessionResultsParticipant.fromJson(Map<String, dynamic> json) {
    final userJson = asJsonMap(json['user']);
    final user = userJson == null
        ? null
        : User(
            uuid: userJson['id']?.toString() ?? '',
            employeeCode: userJson['employee_code']?.toString() ?? '',
            name: userJson['name']?.toString() ?? '',
          );

    return SessionResultsParticipant(
      id: requireInt(json, 'id'),
      user: user,
      startedAt: readDateTime(json, 'started_at'),
      completedAt: readDateTime(json, 'completed_at'),
      resultsCount: readInt(json, 'results_count'),
      timedOutCount: readInt(json, 'timed_out_count'),
      isComplete: readBool(json, 'is_complete') ?? false,
      results: asJsonMapList(json['results'])
          .map(SessionResult.fromJson)
          .toList(growable: false),
    );
  }

  final int id;

  /// The public user object (uuid, employee_code, name).
  final User? user;

  final DateTime? startedAt;
  final DateTime? completedAt;

  /// Every stored outcome, including timeouts.
  final int? resultsCount;

  /// Timeouts among the stored outcomes. Only present on this endpoint.
  final int? timedOutCount;

  final bool isComplete;

  final List<SessionResult> results;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{'id': id};
    putIfNotNull(json, 'user', user?.toJson());
    putIfNotNull(json, 'started_at', startedAt?.toIso8601String());
    putIfNotNull(json, 'completed_at', completedAt?.toIso8601String());
    putIfNotNull(json, 'results_count', resultsCount);
    putIfNotNull(json, 'timed_out_count', timedOutCount);
    putIfNotNull(json, 'is_complete', isComplete);
    if (results.isNotEmpty) {
      json['results'] = results
          .map((result) => result.toJson())
          .toList(growable: false);
    }
    return json;
  }
}

/// One stored outcome of a participant.
@immutable
class SessionResult {
  const SessionResult({
    this.id,
    this.sessionSampleId,
    this.position,
    this.outcome,
    this.verdict,
    this.responseTimeMs,
    this.answeredAt,
    this.createdAt,
  });

  factory SessionResult.fromJson(Map<String, dynamic> json) {
    return SessionResult(
      id: readInt(json, 'id'),
      sessionSampleId: readInt(json, 'session_sample_id'),
      position: readInt(json, 'position'),
      outcome: SessionOutcome.tryParse(json['outcome']),
      verdict: Verdict.tryParse(json['verdict']),
      responseTimeMs: readInt(json, 'response_time_ms'),
      answeredAt: readDateTime(json, 'answered_at'),
      createdAt: readDateTime(json, 'created_at'),
    );
  }

  final int? id;
  final int? sessionSampleId;
  final int? position;

  /// `null` when the backend returns an unknown outcome value.
  final SessionOutcome? outcome;

  /// `null` for a timeout or an unknown verdict.
  final Verdict? verdict;

  final int? responseTimeMs;

  /// Device time of the answer, stored by the backend for audit.
  final DateTime? answeredAt;

  final DateTime? createdAt;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    putIfNotNull(json, 'id', id);
    putIfNotNull(json, 'session_sample_id', sessionSampleId);
    putIfNotNull(json, 'position', position);
    putIfNotNull(json, 'outcome', outcome?.apiValue);
    putIfNotNull(json, 'verdict', verdict?.apiValue);
    putIfNotNull(json, 'response_time_ms', responseTimeMs);
    putIfNotNull(json, 'answered_at', answeredAt?.toIso8601String());
    putIfNotNull(json, 'created_at', createdAt?.toIso8601String());
    return json;
  }
}
