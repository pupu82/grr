import 'package:flutter/foundation.dart';

import '../../constants/app_enums.dart';
import '../master_data/part_type.dart';
import '../master_data/plant.dart';
import '../master_data/team.dart';
import '../model_json.dart';
import '../user/user.dart';

/// One sample within a session, used by the inspector run flow and results.
///
/// Mirrors `SessionSample` in the backend.
@immutable
class SessionSample {
  const SessionSample({
    required this.id,
    required this.sampleId,
    required this.code,
    required this.position,
    this.answerKey,
  });

  factory SessionSample.fromJson(Map<String, dynamic> json) {
    return SessionSample(
      id: requireInt(json, 'id'),
      sampleId: requireInt(json, 'sample_id'),
      code: requireString(json, 'code'),
      position: requireInt(json, 'position'),
      answerKey: Verdict.tryParse(json['answer_key']),
    );
  }

  /// Internal sample id, only meaningful inside this session.
  final int id;

  /// Master-data sample id.
  final int sampleId;

  final String code;

  /// Strict 1-based position; the inspector must answer in this order.
  final int position;

  /// The backend answer key, omitted for inspector responses.
  final Verdict? answerKey;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'id': id,
      'sample_id': sampleId,
      'code': code,
      'position': position,
    };
    putIfNotNull(json, 'answer_key', answerKey?.apiValue);
    return json;
  }
}

/// One participant of a session.
///
/// Mirrors the `participants` object in `GET /sessions/{session}` and
/// `POST /sessions/{session}/close` responses.
@immutable
class SessionParticipant {
  const SessionParticipant({
    required this.id,
    required this.user,
    this.startedAt,
    this.completedAt,
    this.resultsCount,
    this.isComplete = false,
  });

  factory SessionParticipant.fromJson(Map<String, dynamic> json) {
    final userJson = asJsonMap(json['user']);
    final user = userJson == null
        ? null
        : User(
            uuid: userJson['id']?.toString() ?? '',
            employeeCode: userJson['employee_code']?.toString() ?? '',
            name: userJson['name']?.toString() ?? '',
          );

    return SessionParticipant(
      id: requireInt(json, 'id'),
      user: user,
      startedAt: readDateTime(json, 'started_at'),
      completedAt: readDateTime(json, 'completed_at'),
      resultsCount: readInt(json, 'results_count'),
      isComplete: readBool(json, 'is_complete') ?? false,
    );
  }

  final int id;

  /// The public user object (uuid, employee_code, name).
  final User? user;

  final DateTime? startedAt;
  final DateTime? completedAt;

  /// Number of stored results for this participant.
  final int? resultsCount;

  final bool isComplete;
}

/// A fully loaded session from `GET /sessions/{session}` or
/// `POST /sessions`.
///
/// Mirrors the `Session` resource including the nested `session_samples` and
/// `participants` arrays.
@immutable
class SessionDetail {
  const SessionDetail({
    required this.id,
    this.token,
    this.plant,
    this.team,
    this.partType,
    this.sessionDate,
    this.status,
    this.responseTimeLimitMs,
    this.startedAt,
    this.completedAt,
    this.samplesCount,
    this.participantsCount,
    this.sessionSamples = const <SessionSample>[],
    this.participants = const <SessionParticipant>[],
    this.createdAt,
  });

  factory SessionDetail.fromJson(Map<String, dynamic> json) {
    final samples = asJsonMapList(json['session_samples'])
        .map(SessionSample.fromJson)
        .toList(growable: false);
    final participants = asJsonMapList(json['participants'])
        .map(SessionParticipant.fromJson)
        .toList(growable: false);

    return SessionDetail(
      id: requireString(json, 'id'),
      token: readString(json, 'token'),
      plant: _readOptional<Plant>(json, 'plant'),
      team: _readOptional<Team>(json, 'team'),
      partType: _readOptional<PartType>(json, 'part_type'),
      sessionDate: readDateTime(json, 'session_date'),
      status: SessionStatus.tryParse(json['status']),
      responseTimeLimitMs: readInt(json, 'response_time_limit_ms'),
      startedAt: readDateTime(json, 'started_at'),
      completedAt: readDateTime(json, 'completed_at'),
      samplesCount: readInt(json, 'samples_count') ?? samples.length,
      participantsCount:
          readInt(json, 'participants_count') ?? participants.length,
      sessionSamples: samples,
      participants: participants,
      createdAt: readDateTime(json, 'created_at'),
    );
  }

  static T? _readOptional<T extends Object>(
    Map<String, dynamic> json,
    String key,
  ) {
    if (T == Plant) {
      final value = asJsonMap(json[key]);
      return value == null ? null : Plant.fromJson(value) as T;
    }
    if (T == Team) {
      final value = asJsonMap(json[key]);
      return value == null ? null : Team.fromJson(value) as T;
    }
    if (T == PartType) {
      final value = asJsonMap(json[key]);
      return value == null ? null : PartType.fromJson(value) as T;
    }
    return null;
  }

  /// Public session UUID.
  final String id;

  final String? token;

  final Plant? plant;
  final Team? team;
  final PartType? partType;

  final DateTime? sessionDate;

  /// `null` when the backend returns an unknown status.
  final SessionStatus? status;

  final int? responseTimeLimitMs;
  final DateTime? startedAt;
  final DateTime? completedAt;

  final int? samplesCount;
  final int? participantsCount;

  final List<SessionSample> sessionSamples;
  final List<SessionParticipant> participants;

  final DateTime? createdAt;
}
