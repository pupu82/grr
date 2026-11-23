import 'package:flutter/foundation.dart';

import '../model_json.dart';
import '../user/user.dart';
import 'participant_metrics.dart';
import 'session_agreement.dart';
import 'session_report_summary.dart';

/// Parsed evaluation response of a completed session.
///
/// Mirrors `GET /api/v1/sessions/{session}/evaluation`. The endpoint is Admin
/// and Manager only.
@immutable
class SessionEvaluationResult {
  const SessionEvaluationResult({
    this.session,
    this.participants = const <EvaluationParticipant>[],
    this.agreement,
    this.partTypes = const <EvaluationPartType>[],
  });

  factory SessionEvaluationResult.fromResponse(Object? body) {
    final root = asJsonMap(body);
    if (root == null) {
      throw const FormatException('Evaluation response is not a JSON object.');
    }

    final payload = asJsonMap(root['data']) ?? root;
    return SessionEvaluationResult.fromJson(payload);
  }

  factory SessionEvaluationResult.fromJson(Map<String, dynamic> json) {
    final sessionJson = asJsonMap(json['session']);
    final agreementJson = asJsonMap(json['agreement']);
    final participants = asJsonMapList(json['participants'])
        .map(EvaluationParticipant.fromJson)
        .toList(growable: false);
    final partTypes = asJsonMapList(json['part_types'])
        .map(EvaluationPartType.fromJson)
        .toList(growable: false);

    return SessionEvaluationResult(
      session: sessionJson == null
          ? null
          : SessionReportSummary.fromJson(sessionJson),
      participants: participants,
      agreement: agreementJson == null
          ? null
          : SessionAgreement.fromJson(agreementJson),
      partTypes: partTypes,
    );
  }

  final SessionReportSummary? session;

  final List<EvaluationParticipant> participants;

  /// `null` when the backend omits the additive `agreement` object.
  final SessionAgreement? agreement;

  /// Additive per-part-type breakdown. Empty when the backend omits it.
  final List<EvaluationPartType> partTypes;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    putIfNotNull(json, 'session', session?.toJson());
    if (participants.isNotEmpty) {
      json['participants'] = participants
          .map((participant) => participant.toJson())
          .toList(growable: false);
    }
    putIfNotNull(json, 'agreement', agreement?.toJson());
    if (partTypes.isNotEmpty) {
      json['part_types'] = partTypes
          .map((partType) => partType.toJson())
          .toList(growable: false);
    }
    return json;
  }
}

/// A single participant row in the evaluation response.
@immutable
class EvaluationParticipant {
  const EvaluationParticipant({
    this.participantId,
    this.user,
    this.startedAt,
    this.completedAt,
    this.isComplete,
    this.metrics,
  });

  factory EvaluationParticipant.fromJson(Map<String, dynamic> json) {
    final userJson = asJsonMap(json['user']);
    final metricsJson = asJsonMap(json['metrics']);

    return EvaluationParticipant(
      participantId: readInt(json, 'participant_id'),
      user: userJson == null ? null : User.fromJson(userJson),
      startedAt: readDateTime(json, 'started_at'),
      completedAt: readDateTime(json, 'completed_at'),
      isComplete: readBool(json, 'is_complete'),
      metrics: metricsJson == null
          ? null
          : ParticipantMetrics.fromJson(metricsJson),
    );
  }

  final int? participantId;
  final User? user;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final bool? isComplete;
  final ParticipantMetrics? metrics;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    putIfNotNull(json, 'participant_id', participantId);
    putIfNotNull(json, 'user', user?.toJson());
    putIfNotNull(json, 'started_at', startedAt?.toIso8601String());
    putIfNotNull(json, 'completed_at', completedAt?.toIso8601String());
    putIfNotNull(json, 'is_complete', isComplete);
    putIfNotNull(json, 'metrics', metrics?.toJson());
    return json;
  }
}

/// One entry of the additive `part_types` array in the evaluation response.
///
/// It repeats the top-level `participants` and `agreement` shapes, scoped to a
/// single part type of the session. Values are backend-computed and displayed
/// unchanged; the primary entry is supplied first by the backend.
@immutable
class EvaluationPartType {
  const EvaluationPartType({
    this.partTypeId,
    this.partTypeName,
    this.isPrimary,
    this.samplesCount,
    this.participants = const <EvaluationParticipant>[],
    this.agreement,
  });

  factory EvaluationPartType.fromJson(Map<String, dynamic> json) {
    final agreementJson = asJsonMap(json['agreement']);
    return EvaluationPartType(
      partTypeId: readInt(json, 'part_type_id'),
      partTypeName: readString(json, 'part_type_name'),
      isPrimary: readBool(json, 'is_primary'),
      samplesCount: readInt(json, 'samples_count'),
      participants: asJsonMapList(json['participants'])
          .map(EvaluationParticipant.fromJson)
          .toList(growable: false),
      agreement: agreementJson == null
          ? null
          : SessionAgreement.fromJson(agreementJson),
    );
  }

  final int? partTypeId;

  /// Snapshot name from the session samples, not a current master-data name.
  final String? partTypeName;
  final bool? isPrimary;
  final int? samplesCount;
  final List<EvaluationParticipant> participants;
  final SessionAgreement? agreement;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    putIfNotNull(json, 'part_type_id', partTypeId);
    putIfNotNull(json, 'part_type_name', partTypeName);
    putIfNotNull(json, 'is_primary', isPrimary);
    putIfNotNull(json, 'samples_count', samplesCount);
    if (participants.isNotEmpty) {
      json['participants'] = participants
          .map((participant) => participant.toJson())
          .toList(growable: false);
    }
    putIfNotNull(json, 'agreement', agreement?.toJson());
    return json;
  }
}
