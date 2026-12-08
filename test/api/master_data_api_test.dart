import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/api/master_data_api.dart';
import 'package:aaa/constants/app_enums.dart';
import 'package:aaa/model/master_data/master_data_requests.dart';
import 'package:aaa/utils/app_exception.dart';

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

Map<String, dynamic> _lineJson({
  int id = 8,
  int plantId = 1,
  String code = 'LN-01',
  bool isActive = true,
}) {
  return <String, dynamic>{
    'id': id,
    'plant_id': plantId,
    'code': code,
    'name': 'Assembly 1',
    'is_active': isActive,
    'plant': _plantJson(id: plantId),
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

  group('MasterDataApi lines', () {
    test('lists lines with the plant and code filters', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{
          'data': <dynamic>[_lineJson(plantId: 2, code: 'LN-02')],
        });
      });

      final lines = await api.listLines(
        search: 'assembly',
        code: 'LN-02',
        plantIds: const <int>[2],
      );

      expect(captured.uri.path, '/api/v1/lines');
      expect(captured.queryParameters, <String, dynamic>{
        'search': 'assembly',
        'code': 'LN-02',
        'plant_id': 2,
      });
      expect(lines.items.single.plantId, 2);
      expect(lines.items.single.plant?.code, 'PLT-01');
    });

    test('sends the active filter as a contract value', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{
          'data': <dynamic>[_lineJson(isActive: false)],
        });
      });

      final lines = await api.listLines(isActive: false);

      expect(captured.queryParameters, <String, dynamic>{'is_active': 0});
      expect(lines.items.single.isActive, isFalse);
    });

    test('creates a line with the contract fields', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{
          'data': _lineJson(),
        }, statusCode: 201);
      });

      final line = await api.createLine(
        LineRequest.create(plantId: 2, code: 'LN-01', name: 'Assembly 1'),
      );

      expect(captured.method, 'POST');
      expect(captured.uri.path, '/api/v1/lines');
      expect(captured.data, <String, dynamic>{
        'plant_id': 2,
        'code': 'LN-01',
        'name': 'Assembly 1',
      });
      expect(line.id, 8);
    });

    test('patches only the supplied line fields', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{'data': _lineJson()});
      });

      await api.updateLine(8, LineRequest.update(isActive: false));

      expect(captured.method, 'PATCH');
      expect(captured.uri.path, '/api/v1/lines/8');
      expect(captured.data, <String, dynamic>{'is_active': false});
    });

    test('deletes a line and accepts an empty 204 body', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return ResponseBody.fromString('', 204);
      });

      await api.deleteLine(8);

      expect(captured.method, 'DELETE');
      expect(captured.uri.path, '/api/v1/lines/8');
    });

    test('encodes several line codes, active states and plant ids', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{'data': <dynamic>[]});
      });

      await api.listLinesWithFilters(
        const MasterDataListFilters(
          code: <String>['LN-01', 'LN-02'],
          isActive: <bool>[true, false],
          plantIds: <int>[1, 2],
        ),
      );

      expect(captured.uri.queryParametersAll['code[]'], <String>[
        'LN-01',
        'LN-02',
      ]);
      expect(captured.uri.queryParametersAll['is_active[]'], <String>[
        '1',
        '0',
      ]);
      expect(captured.uri.queryParametersAll['plant_id[]'], <String>['1', '2']);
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

      final teams = await api.listTeams(
        search: 'line',
        plantIds: const <int>[2],
      );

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

      final samples = await api.listSamples(partTypeIds: const <int>[3]);

      expect(captured.uri.path, '/api/v1/samples');
      expect(captured.queryParameters, <String, dynamic>{'part_type_id': 3});
      expect(samples.items.single.answerKey, Verdict.defect);
    });

    test(
      'sends code and is_active filters for plants as contract values',
      () async {
        late RequestOptions captured;
        final api = _api((options) async {
          captured = options;
          return jsonResponse(<String, dynamic>{
            'data': <dynamic>[_plantJson()],
          });
        });

        await api.listPlants(code: 'BCP', isActive: false);

        expect(captured.queryParameters, <String, dynamic>{
          'code': 'BCP',
          'is_active': 0,
        });
      },
    );

    test('sends the part type name filter', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{'data': <dynamic>[]});
      });

      await api.listPartTypes(name: 'Upper');

      expect(captured.queryParameters, <String, dynamic>{'name': 'Upper'});
    });

    test('encodes several plant ids as bracketed query values', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{'data': <dynamic>[]});
      });

      await api.listTeams(plantIds: const <int>[1, 2]);

      expect(captured.queryParameters['plant_id'], <int>[1, 2]);
      expect(captured.uri.queryParametersAll['plant_id[]'], <String>['1', '2']);
    });

    test('sends sample code, answer key and several part type ids', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{'data': <dynamic>[]});
      });

      await api.listSamples(
        code: 'SMP-01',
        answerKey: Verdict.defect,
        partTypeIds: const <int>[3, 4],
      );

      expect(captured.queryParameters['code'], 'SMP-01');
      expect(captured.queryParameters['answer_key'], 'defect');
      expect(captured.uri.queryParametersAll['part_type_id[]'], <String>[
        '3',
        '4',
      ]);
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

  group('MasterDataApi multi-value filter syntax', () {
    test('encodes one or several search terms', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{'data': <dynamic>[]});
      });

      await api.listPlantsWithFilters(
        const MasterDataListFilters(search: <String>['cik']),
      );
      expect(captured.queryParameters, <String, dynamic>{'search': 'cik'});

      await api.listPlantsWithFilters(
        const MasterDataListFilters(search: <String>['cik', 'bandung']),
      );
      expect(captured.queryParameters['search'], <String>['cik', 'bandung']);
      expect(captured.uri.queryParametersAll['search[]'], <String>[
        'cik',
        'bandung',
      ]);
    });

    test('encodes one or several plant codes and active states', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{'data': <dynamic>[]});
      });

      await api.listPlantsWithFilters(
        const MasterDataListFilters(
          code: <String>['BCP'],
          isActive: <bool>[true],
        ),
      );
      expect(captured.queryParameters, <String, dynamic>{
        'code': 'BCP',
        'is_active': 1,
      });

      await api.listPlantsWithFilters(
        MasterDataListFilters(
          code: const <String>['BCP', 'UCP'],
          isActive: const <bool>[true, false],
        ),
      );
      expect(captured.queryParameters['code'], <String>['BCP', 'UCP']);
      expect(captured.queryParameters['is_active'], <int>[1, 0]);
      expect(captured.uri.queryParametersAll['code[]'], <String>['BCP', 'UCP']);
      expect(captured.uri.queryParametersAll['is_active[]'], <String>[
        '1',
        '0',
      ]);
    });

    test('encodes one or several part type and team names', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{'data': <dynamic>[]});
      });

      await api.listPartTypesWithFilters(
        const MasterDataListFilters(name: <String>['Upper']),
      );
      expect(captured.queryParameters, <String, dynamic>{'name': 'Upper'});

      await api.listPartTypesWithFilters(
        const MasterDataListFilters(name: <String>['Upper', 'Bracket']),
      );
      expect(captured.uri.queryParametersAll['name[]'], <String>[
        'Upper',
        'Bracket',
      ]);

      await api.listTeamsWithFilters(
        const MasterDataListFilters(name: <String>['Line A']),
      );
      expect(captured.queryParameters, <String, dynamic>{'name': 'Line A'});

      await api.listTeamsWithFilters(
        const MasterDataListFilters(name: <String>['Line A', 'Line B']),
      );
      expect(captured.uri.queryParametersAll['name[]'], <String>[
        'Line A',
        'Line B',
      ]);
    });

    test('encodes one or several sample codes and answer keys', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{'data': <dynamic>[]});
      });

      await api.listSamplesWithFilters(
        const MasterDataListFilters(
          code: <String>['SMP-01'],
          answerKey: <Verdict>[Verdict.good],
        ),
      );
      expect(captured.queryParameters, <String, dynamic>{
        'code': 'SMP-01',
        'answer_key': 'good',
      });

      await api.listSamplesWithFilters(
        const MasterDataListFilters(
          code: <String>['SMP-01', 'SMP-02'],
          answerKey: <Verdict>[Verdict.good, Verdict.defect],
        ),
      );
      expect(captured.uri.queryParametersAll['code[]'], <String>[
        'SMP-01',
        'SMP-02',
      ]);
      expect(captured.uri.queryParametersAll['answer_key[]'], <String>[
        'good',
        'defect',
      ]);
    });

    test('combines filters with page but never sends per_page', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{'data': <dynamic>[]});
      });

      await api.listSamplesWithFilters(
        const MasterDataListFilters(
          search: <String>['bracket', 'upper'],
          code: <String>['SMP-01', 'SMP-02'],
          answerKey: <Verdict>[Verdict.defect],
          partTypeIds: <int>[3, 4],
          page: 3,
        ),
      );

      expect(captured.queryParameters['page'], 3);
      expect(captured.queryParameters.containsKey('per_page'), isFalse);
      expect(captured.uri.queryParametersAll.containsKey('per_page'), isFalse);
      expect(captured.uri.queryParametersAll['search[]'], <String>[
        'bracket',
        'upper',
      ]);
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
