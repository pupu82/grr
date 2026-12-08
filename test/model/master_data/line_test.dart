import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/model/master_data/line.dart';

void main() {
  group('Line.fromJson', () {
    test('parses the plant relation and active state', () {
      final line = Line.fromJson(<String, dynamic>{
        'id': 8,
        'plant_id': 1,
        'code': 'LN-01',
        'name': 'Assembly 1',
        'is_active': false,
        'plant': <String, dynamic>{
          'id': 1,
          'code': 'PLT-01',
          'name': 'Plant One',
          'is_active': true,
        },
        'created_at': '2026-11-12T08:00:00+00:00',
      });

      expect(line.id, 8);
      expect(line.plantId, 1);
      expect(line.code, 'LN-01');
      expect(line.name, 'Assembly 1');
      expect(line.isActive, isFalse);
      expect(line.plant?.code, 'PLT-01');
      expect(line.createdAt, isNotNull);
    });

    test('keeps the plant null when the relation is not loaded', () {
      final line = Line.fromJson(<String, dynamic>{
        'id': 8,
        'plant_id': 1,
        'code': 'LN-01',
        'name': 'Assembly 1',
      });

      expect(line.plant, isNull);
      expect(line.isActive, isTrue);
    });

    test('serializes the backend field names', () {
      const line = Line(
        id: 8,
        plantId: 1,
        code: 'LN-01',
        name: 'Assembly 1',
        isActive: false,
      );

      expect(line.toJson(), <String, dynamic>{
        'id': 8,
        'plant_id': 1,
        'code': 'LN-01',
        'name': 'Assembly 1',
        'is_active': false,
      });
    });
  });
}
