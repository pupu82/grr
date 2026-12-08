import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/api/master_data_api.dart';
import 'package:aaa/constants/app_enums.dart';
import 'package:aaa/model/master_data/line.dart';
import 'package:aaa/model/master_data/master_data_requests.dart';
import 'package:aaa/model/master_data/part_type.dart';
import 'package:aaa/model/master_data/plant.dart';
import 'package:aaa/model/master_data/sample.dart';
import 'package:aaa/model/master_data/sample_key_history.dart';
import 'package:aaa/model/master_data/team.dart';
import 'package:aaa/model/pagination.dart';
import 'package:aaa/store/master_data/master_data_store.dart';
import 'package:aaa/utils/app_exception.dart';

import '../helpers/master_data_fakes.dart';

FakeMasterDataApi _api() {
  return _FilterRecordingApi(
    plants: const [
      Plant(id: 1, code: 'PLT-01', name: 'Cikarang'),
      Plant(id: 2, code: 'PLT-02', name: 'Karawang'),
    ],
    lines: const [
      Line(id: 1, plantId: 1, code: 'LN-01', name: 'Assembly 1'),
      Line(id: 2, plantId: 2, code: 'LN-02', name: 'Assembly 2'),
    ],
    partTypes: const [],
    teams: const [
      Team(id: 1, name: 'Line A', plantId: 1),
      Team(id: 2, name: 'Line B', plantId: 2),
    ],
    samples: const [Sample(id: 1, code: 'SMP-01', partTypeId: 3)],
    keyHistories: const [SampleKeyHistory(id: 1, sampleId: 1)],
  );
}

/// Records the typed filters of multi-value requests while reusing the
/// in-memory fake for the returned rows.
class _FilterRecordingApi extends FakeMasterDataApi {
  _FilterRecordingApi({
    super.plants,
    super.lines,
    super.partTypes,
    super.teams,
    super.samples,
    super.keyHistories,
  });

  final List<MasterDataListFilters> plantRequests = <MasterDataListFilters>[];
  final List<MasterDataListFilters> lineRequests = <MasterDataListFilters>[];
  final List<MasterDataListFilters> partTypeRequests =
      <MasterDataListFilters>[];
  final List<MasterDataListFilters> teamRequests = <MasterDataListFilters>[];
  final List<MasterDataListFilters> sampleRequests = <MasterDataListFilters>[];

  @override
  Future<PagedList<Plant>> listPlantsWithFilters(
    MasterDataListFilters filters,
  ) async {
    plantRequests.add(filters);
    return listPlants(
      search: _first(filters.search),
      code: _first(filters.code),
      isActive: _first(filters.isActive),
      page: filters.page,
    );
  }

  @override
  Future<PagedList<Line>> listLinesWithFilters(
    MasterDataListFilters filters,
  ) async {
    lineRequests.add(filters);
    return listLines(
      search: _first(filters.search),
      code: _first(filters.code),
      isActive: _first(filters.isActive),
      plantIds: filters.plantIds,
      page: filters.page,
    );
  }

  @override
  Future<PagedList<PartType>> listPartTypesWithFilters(
    MasterDataListFilters filters,
  ) async {
    partTypeRequests.add(filters);
    return listPartTypes(
      search: _first(filters.search),
      name: _first(filters.name),
      page: filters.page,
    );
  }

  @override
  Future<PagedList<Team>> listTeamsWithFilters(
    MasterDataListFilters filters,
  ) async {
    teamRequests.add(filters);
    return listTeams(
      search: _first(filters.search),
      name: _first(filters.name),
      plantIds: filters.plantIds,
      page: filters.page,
    );
  }

  @override
  Future<PagedList<Sample>> listSamplesWithFilters(
    MasterDataListFilters filters,
  ) async {
    sampleRequests.add(filters);
    return listSamples(
      search: _first(filters.search),
      code: _first(filters.code),
      answerKey: _first(filters.answerKey),
      partTypeIds: filters.partTypeIds,
      page: filters.page,
    );
  }
}

T? _first<T>(List<T>? values) =>
    values == null || values.isEmpty ? null : values.first;

void main() {
  test('loads the selected section only once', () async {
    final api = _api();
    final store = MasterDataStore(api: api);

    await store.ensureLoaded();
    expect(store.status, MasterDataStatus.success);
    expect(store.plants, hasLength(2));

    await store.ensureLoaded();
    expect(api.plantSearches, hasLength(1));
  });

  test('trims the search and reloads the section', () async {
    final api = _api();
    final store = MasterDataStore(api: api);
    await store.ensureLoaded();

    await store.setSearch('  cik  ');

    expect(store.search, 'cik');
    expect(api.plantSearches.last, 'cik');
  });

  test('loads plants before teams when switching sections', () async {
    final api = _api();
    final store = MasterDataStore(api: api);

    await store.selectSection(MasterDataSection.teams);

    expect(store.section, MasterDataSection.teams);
    expect(store.teams, hasLength(2));
    expect(api.plantSearches, isNotEmpty);
    expect(api.teamSearches, isNotEmpty);
  });

  test('loads plants before lines when switching sections', () async {
    final api = _api();
    final store = MasterDataStore(api: api);

    await store.selectSection(MasterDataSection.lines);

    expect(store.section, MasterDataSection.lines);
    expect(store.lines, hasLength(2));
    expect(api.plantSearches, isNotEmpty);
    expect(api.lineSearches, isNotEmpty);
  });

  test('forwards line code, active and plant filters', () async {
    final api = _FilterRecordingApi(
      plants: const [
        Plant(id: 1, code: 'PLT-01', name: 'Cikarang'),
        Plant(id: 2, code: 'PLT-02', name: 'Karawang'),
      ],
      lines: const [
        Line(id: 1, plantId: 1, code: 'LN-01', name: 'Assembly 1'),
        Line(id: 2, plantId: 2, code: 'LN-02', name: 'Assembly 2'),
        Line(
          id: 3,
          plantId: 1,
          code: 'LN-03',
          name: 'Assembly 3',
          isActive: false,
        ),
      ],
    );
    final store = MasterDataStore(api: api);

    await store.setLineCodeFilters(const <String>['LN-03']);
    await store.toggleLineIsActiveFilter(false);
    await store.toggleLinePlantFilter(1);

    expect(store.lineCodeFilters, <String>['LN-03']);
    expect(store.lineCodeFilter, 'LN-03');
    expect(store.lineIsActiveFilters, <bool>[false]);
    expect(store.linePlantFilterIds, <int>{1});
    expect(api.lineRequests.last.code, <String>['LN-03']);
    expect(api.lineRequests.last.isActive, <bool>[false]);
    expect(api.lineRequests.last.plantIds, <int>[1]);
    expect(store.lines.map((line) => line.code), <String>['LN-03']);

    await store.toggleLinePlantFilter(1);
    expect(store.linePlantFilterIds, isEmpty);
    expect(api.lineRequests.last.plantIds, isNull);
  });

  test('creates and updates a line and reloads the list', () async {
    final api = _api();
    final store = MasterDataStore(api: api);
    await store.ensureSectionLoaded(MasterDataSection.lines);
    expect(store.lines, hasLength(2));

    final created = await store.createLine(
      LineRequest.create(plantId: 1, code: 'LN-03', name: 'Assembly 3'),
    );

    expect(created.code, 'LN-03');
    expect(store.lines, hasLength(3));

    final updated = await store.updateLine(
      created.id,
      LineRequest.update(name: 'Assembly 3B', isActive: false),
    );

    expect(updated.name, 'Assembly 3B');
    expect(
      store.lines.firstWhere((line) => line.id == created.id).isActive,
      isFalse,
    );
  });

  test('deletes a line and reloads the list', () async {
    final api = _api();
    final store = MasterDataStore(api: api);
    await store.ensureSectionLoaded(MasterDataSection.lines);

    await store.deleteLine(1);

    expect(store.lines.map((line) => line.id), <int>[2]);
  });

  test('loads every page for a dependent picker', () async {
    final api = FakeMasterDataApi(
      plants: const [
        Plant(id: 1, code: 'PLT-01', name: 'Cikarang'),
        Plant(id: 2, code: 'PLT-02', name: 'Karawang'),
        Plant(id: 3, code: 'PLT-03', name: 'Purwakarta'),
      ],
      pageSize: 2,
    );
    final store = MasterDataStore(api: api);

    await store.ensureSectionLoaded(MasterDataSection.plants);

    expect(store.plants, hasLength(3));
    expect(store.hasMore, isFalse);
    expect(api.plantPages, <int>[1, 2]);
  });

  test('forwards code and active filters to the plant request', () async {
    final api = FakeMasterDataApi(
      plants: const [
        Plant(id: 1, code: 'PLT-01', name: 'Cikarang'),
        Plant(id: 2, code: 'PLT-02', name: 'Karawang', isActive: false),
      ],
    );
    final store = MasterDataStore(api: api);

    await store.setPlantCodeFilter('  PLT-02  ');
    await store.setPlantIsActiveFilter(false);

    expect(store.plantCodeFilter, 'PLT-02');
    expect(store.plantIsActiveFilter, isFalse);
    expect(api.plantCodeFilters.last, 'PLT-02');
    expect(api.plantActiveFilters.last, isFalse);
    expect(store.plants, hasLength(1));
  });

  test('forwards the name filter to the part type request', () async {
    final api = FakeMasterDataApi(
      partTypes: const [
        PartType(id: 1, name: 'Upper'),
        PartType(id: 2, name: 'Bracket'),
      ],
    );
    final store = MasterDataStore(api: api);

    await store.setPartTypeNameFilter('Upper');

    expect(store.partTypeNameFilter, 'Upper');
    expect(api.partTypeNameFilters.last, 'Upper');
    expect(store.partTypes, hasLength(1));
  });

  test('forwards several plant ids to the team request', () async {
    final api = _api();
    final store = MasterDataStore(api: api);

    await store.toggleTeamPlantFilter(1);
    await store.toggleTeamPlantFilter(2);

    expect(store.teamPlantFilterIds, <int>{1, 2});
    expect(api.teamPlantFilters.last, <int>[1, 2]);
    expect(store.teams, hasLength(2));

    await store.toggleTeamPlantFilter(1);
    expect(api.teamPlantFilters.last, <int>[2]);
    expect(store.teams, hasLength(1));

    await store.clearTeamPlantFilter();
    expect(store.teamPlantFilterIds, isEmpty);
    expect(api.teamPlantFilters.last, isNull);
    expect(store.teams, hasLength(2));
  });

  test('forwards sample code and answer key filters', () async {
    final api = FakeMasterDataApi(
      samples: const [
        Sample(id: 1, code: 'SMP-01', partTypeId: 3, answerKey: Verdict.good),
        Sample(id: 2, code: 'SMP-02', partTypeId: 4, answerKey: Verdict.defect),
      ],
    );
    final store = MasterDataStore(api: api);

    await store.setSampleCodeFilter('SMP-02');
    await store.setSampleAnswerKeyFilter(Verdict.defect);

    expect(store.sampleCodeFilter, 'SMP-02');
    expect(store.sampleAnswerKeyFilter, Verdict.defect);
    expect(api.sampleCodeFilters.last, 'SMP-02');
    expect(api.sampleAnswerKeyFilters.last, Verdict.defect);
    expect(store.samples, hasLength(1));
  });

  test('forwards several part type ids to the sample request', () async {
    final api = _FilterRecordingApi(
      samples: const [
        Sample(id: 1, code: 'SMP-01', partTypeId: 3),
        Sample(id: 2, code: 'SMP-02', partTypeId: 4),
      ],
    );
    final store = MasterDataStore(api: api);

    await store.toggleSamplePartTypeFilter(3);
    await store.toggleSamplePartTypeFilter(4);

    expect(store.samplePartTypeFilterIds, <int>{3, 4});
    expect(api.samplePartTypeFilters.last, <int>[3, 4]);
    expect(store.samples, hasLength(2));

    await store.clearSamplePartTypeFilter();
    expect(api.samplePartTypeFilters.last, isNull);
  });

  test(
    'keeps several plant codes and active states in the filter state',
    () async {
      final api = _FilterRecordingApi();
      final store = MasterDataStore(api: api);

      await store.setPlantCodeFilters(const <String>[' PLT-01 ', 'PLT-02']);
      await store.setPlantIsActiveFilters(const <bool>[true, false]);

      expect(store.plantCodeFilters, <String>['PLT-01', 'PLT-02']);
      expect(store.plantIsActiveFilters, <bool>[true, false]);
      // Scalar accessors stay available for existing single-value callers.
      expect(store.plantCodeFilter, 'PLT-01');
      expect(store.plantIsActiveFilter, isTrue);
      expect(api.plantRequests.last.code, <String>['PLT-01', 'PLT-02']);
      expect(api.plantRequests.last.isActive, <bool>[true, false]);

      await store.togglePlantCodeFilter('PLT-01');
      await store.togglePlantIsActiveFilter(true);

      expect(store.plantCodeFilters, <String>['PLT-02']);
      expect(store.plantIsActiveFilters, <bool>[false]);
    },
  );

  test('forwards several part type and team names to the requests', () async {
    final api = _FilterRecordingApi();
    final store = MasterDataStore(api: api);

    await store.setPartTypeNameFilters(const <String>['Upper', 'Bracket']);
    await store.setTeamNameFilters(const <String>['Line A', 'Line B']);

    expect(api.partTypeRequests.last.name, <String>['Upper', 'Bracket']);
    expect(api.teamRequests.last.name, <String>['Line A', 'Line B']);
  });

  test(
    'forwards several sample codes and answer keys to the request',
    () async {
      final api = _FilterRecordingApi();
      final store = MasterDataStore(api: api);

      await store.setSampleCodeFilters(const <String>['SMP-01', 'SMP-02']);
      await store.toggleSampleAnswerKeyFilter(Verdict.good);
      await store.toggleSampleAnswerKeyFilter(Verdict.defect);

      expect(store.sampleCodeFilters, <String>['SMP-01', 'SMP-02']);
      expect(store.sampleAnswerKeyFilters, <Verdict>[
        Verdict.good,
        Verdict.defect,
      ]);
      expect(api.sampleRequests.last.code, <String>['SMP-01', 'SMP-02']);
      expect(api.sampleRequests.last.answerKey, <Verdict>[
        Verdict.good,
        Verdict.defect,
      ]);

      await store.toggleSampleAnswerKeyFilter(Verdict.good);
      expect(store.sampleAnswerKeyFilters, <Verdict>[Verdict.defect]);
    },
  );

  test('single-value filters keep the scalar path', () async {
    final api = _FilterRecordingApi();
    final store = MasterDataStore(api: api);

    await store.setPlantCodeFilter('PLT-01');
    await store.setPlantIsActiveFilter(false);

    expect(api.plantRequests.last.hasArrays, isFalse);
    expect(api.plantRequests.last.code, <String>['PLT-01']);
    expect(api.plantRequests.last.isActive, <bool>[false]);
  });

  test('picker ignores a leftover part type filter and reloads', () async {
    final api = FakeMasterDataApi(
      samples: const [
        Sample(id: 1, code: 'SMP-01', partTypeId: 3),
        Sample(id: 2, code: 'SMP-02', partTypeId: 4),
      ],
    );
    final store = MasterDataStore(api: api);

    // Master Data left a part-type filter behind.
    await store.toggleSamplePartTypeFilter(3);
    expect(store.samples, hasLength(1));

    await store.ensureSectionLoaded(MasterDataSection.samples);

    expect(api.samplePartTypeFilters.last, isNull);
    expect(store.samples, hasLength(2));

    // A second picker open reuses the complete list.
    await store.ensureSectionLoaded(MasterDataSection.samples);
    expect(api.samplePartTypeFilters, hasLength(2));
  });

  test('picker ignores a leftover plant filter', () async {
    final api = _api();
    final store = MasterDataStore(api: api);

    await store.toggleTeamPlantFilter(1);
    expect(store.teams, hasLength(1));

    await store.ensureSectionLoaded(MasterDataSection.teams);

    expect(api.teamPlantFilters.last, isNull);
    expect(store.teams, hasLength(2));
  });

  test('exposes an explicit error state', () async {
    final api = _api();
    final store = MasterDataStore(api: api);
    api.listError = const AppException(kind: AppExceptionKind.network);

    await store.ensureLoaded();

    expect(store.status, MasterDataStatus.error);
    expect(store.error?.kind, AppExceptionKind.network);
    expect(store.plants, isEmpty);
  });

  test('creates a plant and reloads the list', () async {
    final api = _api();
    final store = MasterDataStore(api: api);
    await store.ensureLoaded();

    final plant = await store.createPlant(
      PlantRequest.create(code: 'PLT-03', name: 'Purwakarta'),
    );

    expect(plant.code, 'PLT-03');
    expect(store.plants, hasLength(3));
    expect(api.plantSearches, hasLength(2));
  });

  test('deletes a plant and reloads the list', () async {
    final api = _api();
    final store = MasterDataStore(api: api);
    await store.ensureLoaded();

    await store.deletePlant(1);

    expect(store.plants.map((plant) => plant.id), <int>[2]);
  });

  test('loads and clears the answer-key history', () async {
    final api = _api();
    final store = MasterDataStore(api: api);

    await store.loadKeyHistories(1);

    expect(store.keyHistoryStatus, MasterDataStatus.success);
    expect(store.keyHistorySampleId, 1);
    expect(store.keyHistories, hasLength(1));
    expect(api.keyHistorySampleIds, <int>[1]);

    store.clearKeyHistories();

    expect(store.keyHistoryStatus, MasterDataStatus.idle);
    expect(store.keyHistories, isEmpty);
  });

  test('loads the next page and appends it', () async {
    final api = FakeMasterDataApi(
      plants: const [
        Plant(id: 1, code: 'PLT-01', name: 'Cikarang'),
        Plant(id: 2, code: 'PLT-02', name: 'Karawang'),
        Plant(id: 3, code: 'PLT-03', name: 'Purwakarta'),
      ],
      pageSize: 2,
    );
    final store = MasterDataStore(api: api);

    await store.ensureLoaded();
    expect(store.plants, hasLength(2));
    expect(store.hasMore, isTrue);
    expect(store.totalCount, 3);

    await store.loadMore();

    expect(store.plants, hasLength(3));
    expect(store.plants.last.id, 3);
    expect(store.hasMore, isFalse);
    expect(api.plantPages, <int>[1, 2]);
  });

  test('restarts from the first page after a search', () async {
    final api = FakeMasterDataApi(
      plants: const [
        Plant(id: 1, code: 'PLT-01', name: 'Cikarang'),
        Plant(id: 2, code: 'PLT-02', name: 'Karawang'),
        Plant(id: 3, code: 'PLT-03', name: 'Purwakarta'),
      ],
      pageSize: 2,
    );
    final store = MasterDataStore(api: api);
    await store.ensureLoaded();
    await store.loadMore();
    expect(store.plants, hasLength(3));

    await store.setSearch('cik');

    expect(api.plantPages.last, 1);
    expect(store.plants, hasLength(2));
    expect(store.hasMore, isTrue);
  });

  test('keeps the reached page after a delete', () async {
    final api = FakeMasterDataApi(
      plants: const [
        Plant(id: 1, code: 'PLT-01', name: 'Cikarang'),
        Plant(id: 2, code: 'PLT-02', name: 'Karawang'),
        Plant(id: 3, code: 'PLT-03', name: 'Purwakarta'),
      ],
      pageSize: 2,
    );
    final store = MasterDataStore(api: api);
    await store.ensureLoaded();
    await store.loadMore();

    await store.deletePlant(1);

    // Page 1 now holds both remaining rows, so the reload stops there.
    expect(api.plantPages, <int>[1, 2, 1]);
    expect(store.plants.map((plant) => plant.id), <int>[2, 3]);
    expect(store.totalCount, 2);
  });

  test('keeps loaded rows when the next page fails', () async {
    final api = FakeMasterDataApi(
      plants: const [
        Plant(id: 1, code: 'PLT-01', name: 'Cikarang'),
        Plant(id: 2, code: 'PLT-02', name: 'Karawang'),
        Plant(id: 3, code: 'PLT-03', name: 'Purwakarta'),
      ],
      pageSize: 2,
    );
    final store = MasterDataStore(api: api);
    await store.ensureLoaded();
    api.listError = const AppException(kind: AppExceptionKind.network);

    await expectLater(store.loadMore(), throwsA(isA<AppException>()));

    expect(store.plants, hasLength(2));
    expect(store.hasMore, isTrue);
    expect(store.isLoadingMore, isFalse);
  });

  test('paginates the answer-key history', () async {
    final api = FakeMasterDataApi(
      keyHistories: const [
        SampleKeyHistory(id: 1, sampleId: 1),
        SampleKeyHistory(id: 2, sampleId: 1),
        SampleKeyHistory(id: 3, sampleId: 1),
      ],
      pageSize: 2,
    );
    final store = MasterDataStore(api: api);

    await store.loadKeyHistories(1);
    expect(store.keyHistories, hasLength(2));
    expect(store.keyHistoryHasMore, isTrue);

    await store.loadMoreKeyHistories();

    expect(store.keyHistories, hasLength(3));
    expect(store.keyHistoryHasMore, isFalse);
    expect(api.keyHistoryPages, <int>[1, 2]);
  });

  test('clear resets every list and filter', () async {
    final api = _api();
    final store = MasterDataStore(api: api);
    await store.selectSection(MasterDataSection.teams);
    await store.toggleTeamPlantFilter(2);

    store.clear();

    expect(store.section, MasterDataSection.plants);
    expect(store.search, isEmpty);
    expect(store.teamPlantFilterIds, isEmpty);
    expect(store.plantCodeFilter, isNull);
    expect(store.plantCodeFilters, isEmpty);
    expect(store.plantIsActiveFilters, isEmpty);
    expect(store.lineCodeFilters, isEmpty);
    expect(store.lineIsActiveFilters, isEmpty);
    expect(store.linePlantFilterIds, isEmpty);
    expect(store.sampleCodeFilters, isEmpty);
    expect(store.sampleAnswerKeyFilter, isNull);
    expect(store.sampleAnswerKeyFilters, isEmpty);
    expect(store.plants, isEmpty);
    expect(store.teams, isEmpty);
    expect(store.status, MasterDataStatus.idle);
  });
}
