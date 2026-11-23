import 'package:flutter_test/flutter_test.dart';
import 'package:grr/model/report/participant_metrics.dart';

void main() {
  group('ParticipantMetrics.fromJson', () {
    test('parses decimal metrics encoded as strings and integer counts', () {
      final metrics = ParticipantMetrics.fromJson(<String, dynamic>{
        'effectiveness': '90.00',
        'miss_rate': '5.50',
        'false_alarm_rate': '4.25',
        'decisions': 19,
        'correct_decisions': 18,
        'defect_decisions': 10,
        'good_decisions': 9,
        'missed_defects': 1,
        'false_alarms': 0,
        'timed_out_samples': 1,
      });

      expect(metrics.effectiveness, 90);
      expect(metrics.missRate, 5.5);
      expect(metrics.falseAlarmRate, 4.25);
      expect(metrics.decisions, 19);
      expect(metrics.correctDecisions, 18);
      expect(metrics.defectDecisions, 10);
      expect(metrics.goodDecisions, 9);
      expect(metrics.missedDefects, 1);
      expect(metrics.falseAlarms, 0);
      expect(metrics.timedOutSamples, 1);
    });

    test('keeps rates with an empty population null instead of zero', () {
      final metrics = ParticipantMetrics.fromJson(<String, dynamic>{
        'effectiveness': '80.00',
        'miss_rate': null,
        'false_alarm_rate': null,
      });

      expect(metrics.effectiveness, 80);
      expect(metrics.missRate, isNull);
      expect(metrics.falseAlarmRate, isNull);
    });

    test('accepts numeric metrics and ignores non-contract fields', () {
      final metrics = ParticipantMetrics.fromJson(<String, dynamic>{
        'effectiveness': 80.5,
        'repeatability': '90.00',
        'judgement': 'acceptable',
        'thresholds': <String, dynamic>{'effectiveness': 90},
        'computed_at': '2026-11-08T07:30:00+00:00',
      });

      expect(metrics.effectiveness, 80.5);
      expect(metrics.toJson(), isNot(contains('repeatability')));
      expect(metrics.toJson(), isNot(contains('judgement')));
      expect(metrics.toJson(), isNot(contains('thresholds')));
    });

    test('round-trips contract fields only', () {
      const metrics = ParticipantMetrics(
        effectiveness: 95,
        missRate: 0,
        falseAlarmRate: 2.5,
        decisions: 12,
        correctDecisions: 10,
        defectDecisions: 6,
        goodDecisions: 6,
        missedDefects: 2,
        falseAlarms: 1,
        timedOutSamples: 0,
      );

      expect(
        ParticipantMetrics.fromJson(metrics.toJson()).toJson(),
        metrics.toJson(),
      );
    });
  });
}
