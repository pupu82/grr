import 'package:flutter_test/flutter_test.dart';
import 'package:grr/constants/app_enums.dart';
import 'package:grr/model/master_data/master_data_requests.dart';

void main() {
  test('PlantRequest create keeps the contract fields', () {
    final json = PlantRequest.create(
      code: 'PLT-01',
      name: 'Cikarang',
      isActive: false,
    ).toJson();

    expect(json, <String, dynamic>{
      'code': 'PLT-01',
      'name': 'Cikarang',
      'is_active': false,
    });
  });

  test('PlantRequest update omits absent fields', () {
    expect(PlantRequest.update(name: 'Cikarang').toJson(), <String, dynamic>{
      'name': 'Cikarang',
    });
  });

  test('PartTypeRequest serializes the name', () {
    expect(PartTypeRequest.create(name: 'Bracket').toJson(), <String, dynamic>{
      'name': 'Bracket',
    });
  });

  test('TeamRequest serializes the plant relation', () {
    expect(
      TeamRequest.create(plantId: 2, name: 'Line A').toJson(),
      <String, dynamic>{'plant_id': 2, 'name': 'Line A'},
    );
  });

  test('SampleRequest sends the backend verdict value', () {
    final json = SampleRequest.create(
      code: 'SMP-01',
      partTypeId: 3,
      answerKey: Verdict.defect,
    ).toJson();

    expect(json, <String, dynamic>{
      'code': 'SMP-01',
      'part_type_id': 3,
      'answer_key': 'defect',
    });
  });

  test('SampleRequest update omits absent fields', () {
    expect(
      SampleRequest.update(answerKey: Verdict.good).toJson(),
      <String, dynamic>{'answer_key': 'good'},
    );
  });
}
