import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/constants/app_enums.dart';
import 'package:aaa/model/report/session_evaluation_result.dart';

Map<String, dynamic> _participant(int id) => <String, dynamic>{
  'participant_id': id,
  'user': <String, dynamic>{
    'id': '0f1c7c1e-0000-0000-0000-00000000000$id',
    'employee_code': 'EMP-100$id',
    'name': 'Inspector $id',
  },
  'started_at': '2026-11-12T08:00:00+00:00',
  'completed_at': '2026-11-12T08:40:00+00:00',
  'is_complete': true,
  'metrics': <String, dynamic>{
    'effectiveness': '95.00',
    'miss_rate': null,
    'false_alarm_rate': '0.00',
    'decisions': 10,
    'correct_decisions': 9,
    'defect_decisions': 5,
    'good_decisions': 5,
    'missed_defects': 0,
    'false_alarms': 1,
    'timed_out_samples': 0,
  },
};

Map<String, dynamic> _agreement() => <String, dynamic>{
  'participants_compared': 2,
  'compared_samples': 10,
  'excluded_samples': 0,
  'between_agreement': '90.00',
  'all_vs_standard': '80.00',
  'judgement': 'marginal',
};

Map<String, dynamic> _payload() => <String, dynamic>{
  'data': <String, dynamic>{
    'session': <String, dynamic>{
      'id': 'uuid-session',
      'token': 'SES-2026-0001',
      'status': 'completed',
      'session_date': '2026-11-12',
      'part_type_id': 2,
      'part_type_ids': <int>[2, 7],
      'samples_count': 20,
      'participants_count': 2,
    },
    'participants': <Map<String, dynamic>>[_participant(1), _participant(2)],
    'agreement': _agreement(),
    'part_types': <Map<String, dynamic>>[
      <String, dynamic>{
        'part_type_id': 2,
        'part_type_name': 'Upper',
        'is_primary': true,
        'samples_count': 12,
        'participants': <Map<String, dynamic>>[_participant(1)],
        'agreement': _agreement(),
      },
      <String, dynamic>{
        'part_type_id': 7,
        'part_type_name': 'Lower',
        'is_primary': false,
        'samples_count': 8,
        'participants': <Map<String, dynamic>>[_participant(2)],
        'agreement': <String, dynamic>{
          'participants_compared': 2,
          'compared_samples': 8,
          'excluded_samples': 0,
          'between_agreement': null,
          'all_vs_standard': null,
          'judgement': null,
        },
      },
    ],
  },
};

void main() {
  group('SessionEvaluationResult', () {
    test('parses the additive per-part-type breakdown', () {
      final result = SessionEvaluationResult.fromResponse(_payload());

      expect(result.session?.partTypeId, 2);
      expect(result.session?.partTypeIds, <int>[2, 7]);
      expect(result.partTypes, hasLength(2));

      final primary = result.partTypes.first;
      expect(primary.partTypeId, 2);
      expect(primary.partTypeName, 'Upper');
      expect(primary.isPrimary, isTrue);
      expect(primary.samplesCount, 12);
      expect(primary.participants.single.user?.employeeCode, 'EMP-1001');
      expect(primary.agreement?.betweenAgreement, 90);
      expect(primary.agreement?.judgement, Judgement.marginal);

      final additional = result.partTypes.last;
      expect(additional.partTypeId, 7);
      expect(additional.partTypeName, 'Lower');
      expect(additional.isPrimary, isFalse);
      expect(additional.samplesCount, 8);
      expect(additional.agreement?.betweenAgreement, isNull);
      expect(additional.agreement?.allVsStandard, isNull);
      expect(additional.agreement?.judgement, isNull);
    });

    test('keeps the session totals separate from the per-part-type rows', () {
      final result = SessionEvaluationResult.fromResponse(_payload());

      expect(result.participants, hasLength(2));
      expect(result.agreement?.comparedSamples, 10);
      expect(result.partTypes.first.participants, hasLength(1));
    });

    test('tolerates a payload without part_types or agreement', () {
      final payload = _payload()['data'] as Map<String, dynamic>;
      payload.remove('part_types');
      payload.remove('agreement');

      final result = SessionEvaluationResult.fromResponse(<String, dynamic>{
        'data': payload,
      });

      expect(result.partTypes, isEmpty);
      expect(result.agreement, isNull);
      expect(result.participants, hasLength(2));
    });

    test('round-trips contract fields only', () {
      final result = SessionEvaluationResult.fromResponse(_payload());
      final roundTrip = SessionEvaluationResult.fromJson(result.toJson());

      expect(roundTrip.partTypes.length, result.partTypes.length);
      expect(
        roundTrip.partTypes.first.toJson(),
        result.partTypes.first.toJson(),
      );
      expect(roundTrip.session?.partTypeIds, <int>[2, 7]);
    });
  });
}
