import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grr/api/master_data_api.dart';
import 'package:grr/constants/app_enums.dart';
import 'package:grr/model/master_data/master_data_requests.dart';
import 'package:grr/utils/app_exception.dart';

import '../helpers/stub_http_adapter.dart';

MasterDataApi _api(StubHandler handler) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/v1'))
    ..httpClientAdapter = StubHttpAdapter(handler);
  return MasterDataApi(dio);
}

Map<String, dynamic> _plantJson({int id = 1, String code = 'PLT-01'}) {
  return <String, dynamic>{
    'id': id,
    'code': code,
    'name': 'Cikarang',
    'is_active': true,
    'created_at': '2026-11-12T08:00:00+00:00',
  };
}

void main() {
  group('MasterDataApi plants', () {
    test('lists plants with the search filter', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{
          'data': <dynamic>[_plantJson()],
          'links': <String, dynamic>{},
          'meta': <String, dynamic>{'current_page': 1},
        });
      });

      final plants = await api.listPlants(search: 'cik');

      expect(captured.method, 'GET');
      expect(captured.uri.path, '/api/v1/plants');
      expect(captured.queryParameters, <String, dynamic>{'search': 'cik'});
      expect(plants.items, hasLength(1));
      expect(plants.items.single.id, 1);
      expect(plants.items.single.code, 'PLT-01');
      expect(plants.items.single.name, 'Cikarang');
      expect(plants.items.single.isActive, isTrue);
    });

    test('requests the page and parses the pagination meta', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{
          'data': <dynamic>[_plantJson()],
          'links': <String, dynamic>{
            'next': 'https://api.test/api/v1/plants?page=3',
          },
          'meta': <String, dynamic>{
            'current_page': 2,
            'last_page': 3,
            'per_page': 50,
            'total': 120,
          },
        });
      });

      final plants = await api.listPlants(page: 2);

      expect(captured.queryParameters, <String, dynamic>{'page': 2});
      expect(plants.items, hasLength(1));
      expect(plants.meta.currentPage, 2);
      expect(plants.meta.lastPage, 3);
      expect(plants.meta.perPage, 50);
      expect(plants.meta.total, 120);
      expect(plants.hasMore, isTrue);
    });

    test('treats a response without meta as a single page', () async {
      final api = _api((options) async {
        return jsonResponse(<String, dynamic>{
          'data': <dynamic>[_plantJson()],
        });
      });

      final plants = await api.listPlants();

      expect(plants.meta.currentPage, 1);
      expect(plants.meta.lastPage, 1);
      expect(plants.meta.total, 1);
      expect(plants.hasMore, isFalse);
    });

    test('creates a plant and parses the single envelope', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{
          'data': _plantJson(),
        }, statusCode: 201);
      });

      final plant = await api.createPlant(
        PlantRequest.create(code: 'PLT-01', name: 'Cikarang'),
      );

      expect(captured.method, 'POST');
      expect(captured.uri.path, '/api/v1/plants');
      expect(captured.data, <String, dynamic>{
        'code': 'PLT-01',
        'name': 'Cikarang',
      });
      expect(plant.id, 1);
    });

    test('patches only the supplied plant fields', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{'data': _plantJson()});
      });

      await api.updatePlant(1, PlantRequest.update(isActive: false));

      expect(captured.method, 'PATCH');
      expect(captured.uri.path, '/api/v1/plants/1');
      expect(captured.data, <String, dynamic>{'is_active': false});
    });

    test('deletes a plant and accepts an empty 204 body', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return ResponseBody.fromString('', 204);
      });

      await api.deletePlant(1);

      expect(captured.method, 'DELETE');
      expect(captured.uri.path, '/api/v1/plants/1');
    });
  });

  group('MasterDataApi relations and filters', () {
    test('sends the plant filter for teams', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{
          'data': <dynamic>[
            <String, dynamic>{
              'id': 4,
              'name': 'Line A',
              'plant_id': 2,
              'plant': _plantJson(id: 2, code: 'PLT-02'),
            },
          ],
        });
      });

      final teams = await api.listTeams(search: 'line', plantId: 2);

      expect(captured.uri.path, '/api/v1/teams');
      expect(captured.queryParameters, <String, dynamic>{
        'search': 'line',
        'plant_id': 2,
      });
      expect(teams.items.single.plantId, 2);
      expect(teams.items.single.plant?.code, 'PLT-02');
    });

    test('sends the part type filter for samples', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{
          'data': <dynamic>[
            <String, dynamic>{
              'id': 7,
              'code': 'SMP-01',
              'part_type_id': 3,
              'answer_key': 'defect',
            },
          ],
        });
      });

      final samples = await api.listSamples(partTypeId: 3);

      expect(captured.uri.path, '/api/v1/samples');
      expect(captured.queryParameters, <String, dynamic>{'part_type_id': 3});
      expect(samples.items.single.answerKey, Verdict.defect);
    });

    test('lists the answer-key history of a sample', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{
          'data': <dynamic>[
            <String, dynamic>{
              'id': 9,
              'sample_id': 7,
              'old_key': 'good',
              'new_key': 'defect',
              'changed_by': 'uuid-admin',
              'changed_by_name': 'Rina',
              'changed_at': '2026-11-12T08:00:00+00:00',
            },
          ],
        });
      });

      final histories = await api.listSampleKeyHistories(7);

      expect(captured.uri.path, '/api/v1/samples/7/key-histories');
      expect(histories.items.single.oldKey, Verdict.good);
      expect(histories.items.single.newKey, Verdict.defect);
      expect(histories.items.single.changedByName, 'Rina');
    });
  });

  group('MasterDataApi responses', () {
    test('rejects a list without a data array', () async {
      final api = _api((options) async {
        return jsonResponse(<String, dynamic>{'data': 'not-a-list'});
      });

      await expectLater(
        api.listPlants(),
        throwsA(
          isA<AppException>().having(
            (error) => error.kind,
            'kind',
            AppExceptionKind.invalidResponse,
          ),
        ),
      );
    });

    test('maps a forbidden response to the backend code', () async {
      final api = _api((options) async {
        return jsonResponse(<String, dynamic>{
          'code': 'forbidden',
          'message': 'This action is unauthorized.',
        }, statusCode: 403);
      });

      await expectLater(
        api.listPlants(),
        throwsA(
          isA<AppException>()
              .having((error) => error.kind, 'kind', AppExceptionKind.forbidden)
              .having((error) => error.code, 'code', ErrorCode.forbidden),
        ),
      );
    });
  });
}
