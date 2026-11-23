import 'package:flutter_test/flutter_test.dart';
import 'package:grr/constants/app_enums.dart';
import 'package:grr/model/session/session_detail.dart';

Map<String, dynamic> _payload() => <String, dynamic>{
  'id': 'uuid-session',
  'token': 'SES-2026-0001',
  'plant_id': 1,
  'plant': <String, dynamic>{
    'id': 1,
    'code': 'BCP',
    'name': 'BCP',
    'is_active': true,
  },
  'team_id': 3,
  'team': <String, dynamic>{'id': 3, 'name': 'Line 1', 'plant_id': 1},
  'part_type_id': 2,
  'part_type': <String, dynamic>{'id': 2, 'name': 'Upper'},
  'part_type_ids': <int>[2, 7],
  'part_types': <Map<String, dynamic>>[
    <String, dynamic>{'id': 2, 'name': 'Upper'},
    <String, dynamic>{'id': 7, 'name': 'Lower'},
  ],
  'session_date': '2026-11-12',
  'status': 'draft',
  'response_time_limit_ms': 90000,
  'samples_count': 2,
  'participants_count': 1,
  'session_samples': <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 41,
      'sample_id': 5,
      'part_type_id': 2,
      'part_type_name': 'Upper',
      'code': 'SMP-0001',
      'position': 1,
      'answer_key': 'good',
    },
  ],
  'participants': <Map<String, dynamic>>[],
};

void main() {
  group('SessionDetail.fromJson', () {
    test('parses every part type and the immutable primary part type', () {
      final detail = SessionDetail.fromJson(_payload());

      expect(detail.partTypeId, 2);
      expect(detail.partType?.name, 'Upper');
      expect(detail.partTypeIds, <int>[2, 7]);
      expect(detail.partTypes.map((partType) => partType.name), <String>[
        'Upper',
        'Lower',
      ]);
    });

    test('keeps the historical part type snapshot on each session sample', () {
      final detail = SessionDetail.fromJson(_payload());
      final sample = detail.sessionSamples.single;

      expect(sample.partTypeId, 2);
      expect(sample.partTypeName, 'Upper');
      expect(sample.answerKey, Verdict.good);
      expect(sample.toJson()['part_type_name'], 'Upper');
    });

    test('tolerates older payloads without multi-part-type fields', () {
      final payload = _payload();
      payload.remove('part_type_ids');
      payload.remove('part_types');
      (payload['session_samples'] as List).first = <String, dynamic>{
        'id': 41,
        'sample_id': 5,
        'code': 'SMP-0001',
        'position': 1,
      };

      final detail = SessionDetail.fromJson(payload);

      expect(detail.partTypeIds, isEmpty);
      expect(detail.partTypes, isEmpty);
      expect(detail.sessionSamples.single.partTypeId, isNull);
      expect(detail.sessionSamples.single.partTypeName, isNull);
      expect(detail.status, SessionStatus.draft);
    });

    test('skips non-integer values in part_type_ids', () {
      final payload = _payload();
      payload['part_type_ids'] = <Object?>[2, '7', 'bad', null, 9.0];

      final detail = SessionDetail.fromJson(payload);

      expect(detail.partTypeIds, <int>[2, 7, 9]);
    });
  });
}
