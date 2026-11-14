import 'package:flutter_test/flutter_test.dart';
import 'package:grr/model/master_data/master_data_requests.dart';
import 'package:grr/model/master_data/plant.dart';
import 'package:grr/model/master_data/sample.dart';
import 'package:grr/model/master_data/sample_key_history.dart';
import 'package:grr/model/master_data/team.dart';
import 'package:grr/store/master_data/master_data_store.dart';
import 'package:grr/utils/app_exception.dart';

import '../helpers/master_data_fakes.dart';

FakeMasterDataApi _api() {
  return FakeMasterDataApi(
    plants: const [
      Plant(id: 1, code: 'PLT-01', name: 'Cikarang'),
      Plant(id: 2, code: 'PLT-02', name: 'Karawang'),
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

  test('forwards the plant filter to the team request', () async {
    final api = _api();
    final store = MasterDataStore(api: api);

    await store.setTeamPlantFilter(2);

    expect(store.teamPlantFilterId, 2);
    expect(api.teamPlantFilters.last, 2);
  });

  test('forwards the part type filter to the sample request', () async {
    final api = _api();
    final store = MasterDataStore(api: api);

    await store.setSamplePartTypeFilter(3);

    expect(store.samplePartTypeFilterId, 3);
    expect(api.samplePartTypeFilters.last, 3);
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
    await store.setTeamPlantFilter(2);

    store.clear();

    expect(store.section, MasterDataSection.plants);
    expect(store.search, isEmpty);
    expect(store.teamPlantFilterId, isNull);
    expect(store.plants, isEmpty);
    expect(store.teams, isEmpty);
    expect(store.status, MasterDataStatus.idle);
  });
}
