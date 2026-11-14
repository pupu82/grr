import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../api/master_data_api.dart';
import '../../model/master_data/master_data_requests.dart';
import '../../model/master_data/part_type.dart';
import '../../model/master_data/plant.dart';
import '../../model/master_data/sample.dart';
import '../../model/master_data/sample_key_history.dart';
import '../../model/master_data/team.dart';
import '../../model/pagination.dart';
import '../../utils/app_exception.dart';

/// Master-data resources managed by the admin screen.
enum MasterDataSection { plants, partTypes, teams, samples }

/// Explicit lifecycle of a master-data list or request.
enum MasterDataStatus { idle, loading, success, error }

/// Coordinates the master-data requests and exposes typed state.
///
/// The store never validates business rules or decides access; Laravel remains
/// the authority. It keeps one status, error and list per resource so switching
/// sections does not discard data that was already loaded.
class MasterDataStore extends ChangeNotifier {
  // The API field stays private so pages cannot bypass the store.
  // ignore: prefer_initializing_formals
  MasterDataStore({required MasterDataApi api}) : _api = api;

  final MasterDataApi _api;

  /// Safety cap for picker requests that load every page.
  static const int _maxPageRequests = 100;

  MasterDataSection _section = MasterDataSection.plants;
  String _search = '';
  int? _teamPlantFilterId;
  int? _samplePartTypeFilterId;

  final Map<MasterDataSection, MasterDataStatus> _status =
      <MasterDataSection, MasterDataStatus>{
        for (final section in MasterDataSection.values)
          section: MasterDataStatus.idle,
      };
  final Map<MasterDataSection, AppException?> _errors =
      <MasterDataSection, AppException?>{
        for (final section in MasterDataSection.values) section: null,
      };
  final Map<MasterDataSection, int> _requestIds = <MasterDataSection, int>{
    for (final section in MasterDataSection.values) section: 0,
  };
  final Map<MasterDataSection, PageMeta?> _pages =
      <MasterDataSection, PageMeta?>{
        for (final section in MasterDataSection.values) section: null,
      };
  final Set<MasterDataSection> _loadingMore = <MasterDataSection>{};

  List<Plant> _plants = const <Plant>[];
  List<PartType> _partTypes = const <PartType>[];
  List<Team> _teams = const <Team>[];
  List<Sample> _samples = const <Sample>[];

  bool _isSaving = false;
  final Set<String> _deleting = <String>{};

  MasterDataStatus _keyHistoryStatus = MasterDataStatus.idle;
  List<SampleKeyHistory> _keyHistories = const <SampleKeyHistory>[];
  AppException? _keyHistoryError;
  int? _keyHistorySampleId;
  int _keyHistoryRequestId = 0;
  PageMeta? _keyHistoryPage;
  bool _isLoadingMoreKeyHistories = false;

  MasterDataSection get section => _section;

  /// Search currently applied to the selected section.
  String get search => _search;

  /// Plant filter applied to the team list, or `null` for every plant.
  int? get teamPlantFilterId => _teamPlantFilterId;

  /// Part type filter applied to the sample list, or `null` for every type.
  int? get samplePartTypeFilterId => _samplePartTypeFilterId;

  MasterDataStatus get status => _status[_section]!;

  AppException? get error => _errors[_section];

  List<Plant> get plants => _plants;

  List<PartType> get partTypes => _partTypes;

  List<Team> get teams => _teams;

  List<Sample> get samples => _samples;

  /// Page information of the selected section, or `null` before it loads.
  PageMeta? get pageMeta => _pages[_section];

  /// Whether the selected section has a page after the loaded one.
  bool get hasMore => pageMeta?.hasMore ?? false;

  /// Whether the next page of the selected section is being requested.
  bool get isLoadingMore => _loadingMore.contains(_section);

  /// Backend total of the selected section, not the number of loaded rows.
  int get totalCount => pageMeta?.total ?? _loadedCount;

  /// Whether the answer-key history has a page after the loaded one.
  bool get keyHistoryHasMore => _keyHistoryPage?.hasMore ?? false;

  /// Whether the next page of the answer-key history is being requested.
  bool get isLoadingMoreKeyHistories => _isLoadingMoreKeyHistories;

  int get _loadedCount {
    return switch (_section) {
      MasterDataSection.plants => _plants.length,
      MasterDataSection.partTypes => _partTypes.length,
      MasterDataSection.teams => _teams.length,
      MasterDataSection.samples => _samples.length,
    };
  }

  /// Whether a create or update request is in flight.
  bool get isSaving => _isSaving;

  /// Whether a delete request for [id] in [section] is in flight.
  bool isDeleting(MasterDataSection section, int id) {
    return _deleting.contains(_deleteKey(section, id));
  }

  MasterDataStatus get keyHistoryStatus => _keyHistoryStatus;

  List<SampleKeyHistory> get keyHistories => _keyHistories;

  AppException? get keyHistoryError => _keyHistoryError;

  int? get keyHistorySampleId => _keyHistorySampleId;

  /// Loads the selected section unless it is already loading or loaded.
  Future<void> ensureLoaded() {
    if (_status[_section] == MasterDataStatus.loading ||
        _status[_section] == MasterDataStatus.success) {
      return Future<void>.value();
    }
    return _loadSection(_section);
  }

  /// Loads [section] for a dependent picker, without applying the search.
  ///
  /// Pickers must offer every option, so the remaining pages are loaded too.
  Future<void> ensureSectionLoaded(MasterDataSection section) {
    if (_status[section] == MasterDataStatus.loading) {
      return Future<void>.value();
    }
    if (_status[section] == MasterDataStatus.success &&
        !(_pages[section]?.hasMore ?? false)) {
      return Future<void>.value();
    }
    return _loadSection(section, useSearch: false, loadAll: true);
  }

  /// Selects a resource, resets the search and loads it when needed.
  Future<void> selectSection(MasterDataSection section) {
    if (_section == section) {
      return ensureLoaded();
    }

    _section = section;
    _search = '';
    notifyListeners();

    unawaited(_ensureDependencies(section));
    return ensureLoaded();
  }

  /// Applies a search term to the selected section.
  Future<void> setSearch(String value) {
    final trimmed = value.trim();
    if (_search == trimmed) {
      return Future<void>.value();
    }
    _search = trimmed;
    return _loadSection(_section);
  }

  /// Applies a plant filter to the team list.
  Future<void> setTeamPlantFilter(int? plantId) {
    if (_teamPlantFilterId == plantId) {
      return Future<void>.value();
    }
    _teamPlantFilterId = plantId;
    return _loadSection(MasterDataSection.teams);
  }

  /// Applies a part type filter to the sample list.
  Future<void> setSamplePartTypeFilter(int? partTypeId) {
    if (_samplePartTypeFilterId == partTypeId) {
      return Future<void>.value();
    }
    _samplePartTypeFilterId = partTypeId;
    return _loadSection(MasterDataSection.samples);
  }

  /// Refreshes the selected section with the current search and filter.
  Future<void> refresh() => _loadSection(_section);

  /// Loads the next page of the selected section and appends it.
  ///
  /// A failure keeps the already loaded rows and is rethrown so the page can
  /// show it, instead of replacing the list with an error state.
  Future<void> loadMore() async {
    final section = _section;
    final meta = _pages[section];
    if (_status[section] != MasterDataStatus.success ||
        meta == null ||
        !meta.hasMore ||
        _loadingMore.contains(section)) {
      return;
    }

    final requestId = (_requestIds[section] ?? 0) + 1;
    _requestIds[section] = requestId;
    _loadingMore.add(section);
    notifyListeners();

    final search = _search.isNotEmpty ? _search : null;
    final page = meta.currentPage + 1;

    try {
      switch (section) {
        case MasterDataSection.plants:
          final result = await _api.listPlants(search: search, page: page);
          if (requestId != _requestIds[section]) {
            return;
          }
          _plants = List<Plant>.unmodifiable(<Plant>[
            ..._plants,
            ...result.items,
          ]);
          _pages[section] = result.meta;
        case MasterDataSection.partTypes:
          final result = await _api.listPartTypes(search: search, page: page);
          if (requestId != _requestIds[section]) {
            return;
          }
          _partTypes = List<PartType>.unmodifiable(<PartType>[
            ..._partTypes,
            ...result.items,
          ]);
          _pages[section] = result.meta;
        case MasterDataSection.teams:
          final result = await _api.listTeams(
            search: search,
            plantId: _teamPlantFilterId,
            page: page,
          );
          if (requestId != _requestIds[section]) {
            return;
          }
          _teams = List<Team>.unmodifiable(<Team>[..._teams, ...result.items]);
          _pages[section] = result.meta;
        case MasterDataSection.samples:
          final result = await _api.listSamples(
            search: search,
            partTypeId: _samplePartTypeFilterId,
            page: page,
          );
          if (requestId != _requestIds[section]) {
            return;
          }
          _samples = List<Sample>.unmodifiable(<Sample>[
            ..._samples,
            ...result.items,
          ]);
          _pages[section] = result.meta;
      }
    } finally {
      _loadingMore.remove(section);
      if (requestId == _requestIds[section]) {
        notifyListeners();
      }
    }
  }

  Future<Plant> createPlant(PlantRequest request) async {
    _beginSave();
    try {
      final plant = await _api.createPlant(request);
      await _reloadSection(MasterDataSection.plants);
      return plant;
    } finally {
      _endSave();
    }
  }

  Future<Plant> updatePlant(int id, PlantRequest request) async {
    _beginSave();
    try {
      final plant = await _api.updatePlant(id, request);
      await _reloadSection(MasterDataSection.plants);
      return plant;
    } finally {
      _endSave();
    }
  }

  Future<void> deletePlant(int id) {
    return _deleteItem(MasterDataSection.plants, id, _api.deletePlant);
  }

  Future<PartType> createPartType(PartTypeRequest request) async {
    _beginSave();
    try {
      final partType = await _api.createPartType(request);
      await _reloadSection(MasterDataSection.partTypes);
      return partType;
    } finally {
      _endSave();
    }
  }

  Future<PartType> updatePartType(int id, PartTypeRequest request) async {
    _beginSave();
    try {
      final partType = await _api.updatePartType(id, request);
      await _reloadSection(MasterDataSection.partTypes);
      return partType;
    } finally {
      _endSave();
    }
  }

  Future<void> deletePartType(int id) {
    return _deleteItem(MasterDataSection.partTypes, id, _api.deletePartType);
  }

  Future<Team> createTeam(TeamRequest request) async {
    _beginSave();
    try {
      final team = await _api.createTeam(request);
      await _reloadSection(MasterDataSection.teams);
      return team;
    } finally {
      _endSave();
    }
  }

  Future<Team> updateTeam(int id, TeamRequest request) async {
    _beginSave();
    try {
      final team = await _api.updateTeam(id, request);
      await _reloadSection(MasterDataSection.teams);
      return team;
    } finally {
      _endSave();
    }
  }

  Future<void> deleteTeam(int id) {
    return _deleteItem(MasterDataSection.teams, id, _api.deleteTeam);
  }

  Future<Sample> createSample(SampleRequest request) async {
    _beginSave();
    try {
      final sample = await _api.createSample(request);
      await _reloadSection(MasterDataSection.samples);
      return sample;
    } finally {
      _endSave();
    }
  }

  Future<Sample> updateSample(int id, SampleRequest request) async {
    _beginSave();
    try {
      final sample = await _api.updateSample(id, request);
      await _reloadSection(MasterDataSection.samples);
      return sample;
    } finally {
      _endSave();
    }
  }

  Future<void> deleteSample(int id) {
    return _deleteItem(MasterDataSection.samples, id, _api.deleteSample);
  }

  /// Loads the answer-key history of [sampleId], starting at [pages] pages.
  Future<void> loadKeyHistories(int sampleId, {int pages = 1}) async {
    final requestId = ++_keyHistoryRequestId;
    _keyHistorySampleId = sampleId;
    _keyHistoryStatus = MasterDataStatus.loading;
    _keyHistoryError = null;
    _keyHistories = const <SampleKeyHistory>[];
    _keyHistoryPage = null;
    _isLoadingMoreKeyHistories = false;
    notifyListeners();

    try {
      final result = await _collectKeyHistoryPages(sampleId, requestId, pages);
      if (requestId != _keyHistoryRequestId) {
        return;
      }
      _keyHistories = result.items;
      _keyHistoryPage = result.meta;
      _keyHistoryStatus = MasterDataStatus.success;
    } on AppException catch (error) {
      if (requestId != _keyHistoryRequestId) {
        return;
      }
      _keyHistoryError = error;
      _keyHistoryStatus = MasterDataStatus.error;
    } finally {
      if (requestId == _keyHistoryRequestId) {
        notifyListeners();
      }
    }
  }

  /// Loads the next page of the answer-key history and appends it.
  Future<void> loadMoreKeyHistories() async {
    final sampleId = _keyHistorySampleId;
    final meta = _keyHistoryPage;
    if (sampleId == null ||
        meta == null ||
        !meta.hasMore ||
        _isLoadingMoreKeyHistories ||
        _keyHistoryStatus != MasterDataStatus.success) {
      return;
    }

    final requestId = ++_keyHistoryRequestId;
    _isLoadingMoreKeyHistories = true;
    notifyListeners();

    try {
      final result = await _api.listSampleKeyHistories(
        sampleId,
        page: meta.currentPage + 1,
      );
      if (requestId != _keyHistoryRequestId) {
        return;
      }
      _keyHistories = List<SampleKeyHistory>.unmodifiable(<SampleKeyHistory>[
        ..._keyHistories,
        ...result.items,
      ]);
      _keyHistoryPage = result.meta;
    } finally {
      _isLoadingMoreKeyHistories = false;
      if (requestId == _keyHistoryRequestId) {
        notifyListeners();
      }
    }
  }

  /// Drops the loaded answer-key history.
  void clearKeyHistories() {
    _keyHistoryRequestId++;
    _keyHistorySampleId = null;
    _keyHistoryStatus = MasterDataStatus.idle;
    _keyHistoryError = null;
    _keyHistories = const <SampleKeyHistory>[];
    _keyHistoryPage = null;
    _isLoadingMoreKeyHistories = false;
    notifyListeners();
  }

  /// Resets every list when the session ends.
  void clear() {
    for (final section in MasterDataSection.values) {
      _requestIds[section] = (_requestIds[section] ?? 0) + 1;
      _status[section] = MasterDataStatus.idle;
      _errors[section] = null;
    }
    _section = MasterDataSection.plants;
    _search = '';
    _teamPlantFilterId = null;
    _samplePartTypeFilterId = null;
    _plants = const <Plant>[];
    _partTypes = const <PartType>[];
    _teams = const <Team>[];
    _samples = const <Sample>[];
    for (final section in MasterDataSection.values) {
      _pages[section] = null;
    }
    _loadingMore.clear();
    _isSaving = false;
    _deleting.clear();

    _keyHistoryRequestId++;
    _keyHistorySampleId = null;
    _keyHistoryStatus = MasterDataStatus.idle;
    _keyHistoryError = null;
    _keyHistories = const <SampleKeyHistory>[];
    _keyHistoryPage = null;
    _isLoadingMoreKeyHistories = false;

    notifyListeners();
  }

  Future<void> _loadSection(
    MasterDataSection section, {
    bool useSearch = true,
    int pages = 1,
    bool loadAll = false,
  }) async {
    final requestId = (_requestIds[section] ?? 0) + 1;
    _requestIds[section] = requestId;
    _status[section] = MasterDataStatus.loading;
    _errors[section] = null;
    _loadingMore.remove(section);
    notifyListeners();

    final search = useSearch && _search.isNotEmpty ? _search : null;
    final pageLimit = loadAll ? null : pages;

    try {
      switch (section) {
        case MasterDataSection.plants:
          final result = await _collectPages<Plant>(
            section: section,
            requestId: requestId,
            pages: pageLimit,
            fetch: (page) => _api.listPlants(search: search, page: page),
          );
          if (requestId != _requestIds[section]) {
            return;
          }
          _plants = result.items;
          _pages[section] = result.meta;
        case MasterDataSection.partTypes:
          final result = await _collectPages<PartType>(
            section: section,
            requestId: requestId,
            pages: pageLimit,
            fetch: (page) => _api.listPartTypes(search: search, page: page),
          );
          if (requestId != _requestIds[section]) {
            return;
          }
          _partTypes = result.items;
          _pages[section] = result.meta;
        case MasterDataSection.teams:
          final result = await _collectPages<Team>(
            section: section,
            requestId: requestId,
            pages: pageLimit,
            fetch: (page) => _api.listTeams(
              search: search,
              plantId: _teamPlantFilterId,
              page: page,
            ),
          );
          if (requestId != _requestIds[section]) {
            return;
          }
          _teams = result.items;
          _pages[section] = result.meta;
        case MasterDataSection.samples:
          final result = await _collectPages<Sample>(
            section: section,
            requestId: requestId,
            pages: pageLimit,
            fetch: (page) => _api.listSamples(
              search: search,
              partTypeId: _samplePartTypeFilterId,
              page: page,
            ),
          );
          if (requestId != _requestIds[section]) {
            return;
          }
          _samples = result.items;
          _pages[section] = result.meta;
      }
      _status[section] = MasterDataStatus.success;
    } on AppException catch (error) {
      if (requestId != _requestIds[section]) {
        return;
      }
      _errors[section] = error;
      _status[section] = MasterDataStatus.error;
    } finally {
      if (requestId == _requestIds[section]) {
        notifyListeners();
      }
    }
  }

  /// Fetches pages `1..pages`, or every page when [pages] is `null`, stopping
  /// at the last page the server reports.
  Future<PagedList<T>> _collectPages<T>({
    required MasterDataSection section,
    required int requestId,
    required int? pages,
    required Future<PagedList<T>> Function(int page) fetch,
  }) async {
    final items = <T>[];
    var meta = const PageMeta(
      currentPage: 1,
      lastPage: 1,
      perPage: 0,
      total: 0,
    );

    for (var index = 0; index < _maxPageRequests; index++) {
      if (pages != null && index >= pages) {
        break;
      }
      final result = await fetch(index + 1);
      if (requestId != _requestIds[section]) {
        break;
      }
      items.addAll(result.items);
      meta = result.meta;
      if (!result.hasMore) {
        break;
      }
    }

    return PagedList<T>(items: List<T>.unmodifiable(items), meta: meta);
  }

  /// Fetches pages `1..pages` of the answer-key history of [sampleId].
  Future<PagedList<SampleKeyHistory>> _collectKeyHistoryPages(
    int sampleId,
    int requestId,
    int pages,
  ) async {
    final items = <SampleKeyHistory>[];
    var meta = const PageMeta(
      currentPage: 1,
      lastPage: 1,
      perPage: 0,
      total: 0,
    );

    for (var index = 0; index < pages; index++) {
      final result = await _api.listSampleKeyHistories(
        sampleId,
        page: index + 1,
      );
      if (requestId != _keyHistoryRequestId) {
        break;
      }
      items.addAll(result.items);
      meta = result.meta;
      if (!result.hasMore) {
        break;
      }
    }

    return PagedList<SampleKeyHistory>(
      items: List<SampleKeyHistory>.unmodifiable(items),
      meta: meta,
    );
  }

  /// Reloads every page the user already reached, so appended rows survive a
  /// create, update or delete without jumping back to the first page.
  Future<void> _reloadSection(MasterDataSection section) {
    final pages = _pages[section]?.currentPage ?? 1;
    return _loadSection(section, useSearch: _section == section, pages: pages);
  }

  Future<void> _ensureDependencies(MasterDataSection section) async {
    switch (section) {
      case MasterDataSection.teams:
        await ensureSectionLoaded(MasterDataSection.plants);
      case MasterDataSection.samples:
        await ensureSectionLoaded(MasterDataSection.partTypes);
      case MasterDataSection.plants:
      case MasterDataSection.partTypes:
        return;
    }
  }

  Future<void> _deleteItem(
    MasterDataSection section,
    int id,
    Future<void> Function(int id) delete,
  ) async {
    final key = _deleteKey(section, id);
    if (_deleting.contains(key)) {
      return;
    }

    _deleting.add(key);
    notifyListeners();

    try {
      await delete(id);
      await _reloadSection(section);
    } finally {
      _deleting.remove(key);
      notifyListeners();
    }
  }

  void _beginSave() {
    if (_isSaving) {
      throw const AppException(kind: AppExceptionKind.unknown);
    }
    _isSaving = true;
    notifyListeners();
  }

  void _endSave() {
    _isSaving = false;
    notifyListeners();
  }

  static String _deleteKey(MasterDataSection section, int id) {
    return '${section.name}:$id';
  }
}
