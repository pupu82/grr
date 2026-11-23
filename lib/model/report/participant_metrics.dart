import 'package:flutter/foundation.dart';

import '../model_json.dart';

/// Metrics computed on demand by the backend for one evaluation participant.
///
/// This mirrors the `metrics` object of `participants[]` in the evaluation
/// response. Laravel owns every formula, threshold and judgement; the client
/// only parses and displays the values it receives. Decimal values arrive as
/// strings with two decimals, and `null` means the rate has no population to
/// divide by — never zero.
@immutable
class ParticipantMetrics {
  const ParticipantMetrics({
    this.effectiveness,
    this.missRate,
    this.falseAlarmRate,
    this.decisions,
    this.correctDecisions,
    this.defectDecisions,
    this.goodDecisions,
    this.missedDefects,
    this.falseAlarms,
    this.timedOutSamples,
  });

  factory ParticipantMetrics.fromJson(Map<String, dynamic> json) {
    return ParticipantMetrics(
      effectiveness: readDecimal(json, 'effectiveness'),
      missRate: readDecimal(json, 'miss_rate'),
      falseAlarmRate: readDecimal(json, 'false_alarm_rate'),
      decisions: readInt(json, 'decisions'),
      correctDecisions: readInt(json, 'correct_decisions'),
      defectDecisions: readInt(json, 'defect_decisions'),
      goodDecisions: readInt(json, 'good_decisions'),
      missedDefects: readInt(json, 'missed_defects'),
      falseAlarms: readInt(json, 'false_alarms'),
      timedOutSamples: readInt(json, 'timed_out_samples'),
    );
  }

  final double? effectiveness;
  final double? missRate;
  final double? falseAlarmRate;
  final int? decisions;
  final int? correctDecisions;
  final int? defectDecisions;
  final int? goodDecisions;
  final int? missedDefects;
  final int? falseAlarms;
  final int? timedOutSamples;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    putIfNotNull(json, 'effectiveness', effectiveness);
    putIfNotNull(json, 'miss_rate', missRate);
    putIfNotNull(json, 'false_alarm_rate', falseAlarmRate);
    putIfNotNull(json, 'decisions', decisions);
    putIfNotNull(json, 'correct_decisions', correctDecisions);
    putIfNotNull(json, 'defect_decisions', defectDecisions);
    putIfNotNull(json, 'good_decisions', goodDecisions);
    putIfNotNull(json, 'missed_defects', missedDefects);
    putIfNotNull(json, 'false_alarms', falseAlarms);
    putIfNotNull(json, 'timed_out_samples', timedOutSamples);
    return json;
  }
}
