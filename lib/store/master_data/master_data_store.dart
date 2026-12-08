import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../api/master_data_api.dart';
import '../../constants/app_enums.dart';
import '../../model/master_data/line.dart';
import '../../model/master_data/master_data_requests.dart';
import '../../model/master_data/part_type.dart';
import '../../model/master_data/plant.dart';
import '../../model/master_data/sample.dart';
import '../../model/master_data/sample_key_history.dart';
import '../../model/master_data/team.dart';
import '../../model/pagination.dart';
import '../../utils/app_exception.dart';

/// Master-data resources managed by the admin screen.
enum MasterDataSection { plants, lines, partTypes, teams, samples }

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

  // Every filter is scoped to its own section so switching tabs keeps the
  // user's choices, while pickers always load an unfiltered list. Values are
  // kept in insertion order: one value is sent as a scalar, several as an
  // array, with OR applied inside a filter by Laravel.
  final List<String> _plantCodeFilters = <String>[];
  final List<bool> _plantIsActiveFilters = <bool>[];
  final Set<int> _linePlantFilterIds = <int>{};
  final List<String> _lineCodeFilters = <String>[];
  final List<bool> _lineIsActiveFilters = <bool>[];
  final List<String> _partTypeNameFilters = <String>[];
  final Set<int> _teamPlantFilterIds = <int>{};
  final List<String> _teamNameFilters = <String>[];
  final Set<int> _samplePartTypeFilterIds = <int>{};
  final List<String> _sampleCodeFilters = <String>[];
  final List<Verdict> _sampleAnswerKeyFilters = <Verdict>[];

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

  /// Sections whose rows were loaded without search or filters, so dependent
  /// pickers can reuse them.
  final Set<MasterDataSection> _pickerLoadedSections = <MasterDataSection>{};

  List<Plant> _plants = const <Plant>[];
  List<Line> _lines = const <Line>[];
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

  /// Plant codes applied to the plant list (OR inside the filter).
  List<String> get plantCodeFilters =>
      List<String>.unmodifiable(_plantCodeFilters);

  /// First plant code, kept for single-value callers.
  String? get plantCodeFilter => _first(_plantCodeFilters);

  /// Active states applied to the plant list (OR inside the filter).
  List<bool> get plantIsActiveFilters =>
      List<bool>.unmodifiable(_plantIsActiveFilters);

  /// First active state, kept for single-value callers.
  bool? get plantIsActiveFilter => _first(_plantIsActiveFilters);

  /// Plant ids applied to the line list (OR inside the filter).
  Set<int> get linePlantFilterIds => Set<int>.unmodifiable(_linePlantFilterIds);

  /// Line codes applied to the line list (OR inside the filter).
  List<String> get lineCodeFilters =>
      List<String>.unmodifiable(_lineCodeFilters);

  /// First line code, kept for single-value callers.
  String? get lineCodeFilter => _first(_lineCodeFilters);

  /// Active states applied to the line list (OR inside the filter).
  List<bool> get lineIsActiveFilters =>
      List<bool>.unmodifiable(_lineIsActiveFilters);

  /// First active state, kept for single-value callers.
  bool? get lineIsActiveFilter => _first(_lineIsActiveFilters);

  /// Part type names applied to the part type list (OR inside the filter).
  List<String> get partTypeNameFilters =>
      List<String>.unmodifiable(_partTypeNameFilters);

  /// First part type name, kept for single-value callers.
  String? get partTypeNameFilter => _first(_partTypeNameFilters);

  /// Plant ids applied to the team list (OR inside the filter).
  Set<int> get teamPlantFilterIds => Set<int>.unmodifiable(_teamPlantFilterIds);

  /// Team names applied to the team list (OR inside the filter).
  List<String> get teamNameFilters =>
      List<String>.unmodifiable(_teamNameFilters);

  /// First team name, kept for single-value callers.
  String? get teamNameFilter => _first(_teamNameFilters);

  /// Part type ids applied to the sample list (OR inside the filter).
  Set<int> get samplePartTypeFilterIds =>
      Set<int>.unmodifiable(_samplePartTypeFilterIds);

  /// Sample codes applied to the sample list (OR inside the filter).
  List<String> get sampleCodeFilters =>
      List<String>.unmodifiable(_sampleCodeFilters);

  /// First sample code, kept for single-value callers.
  String? get sampleCodeFilter => _first(_sampleCodeFilters);

  /// Backend answer keys applied to the sample list (OR inside the filter).
  List<Verdict> get sampleAnswerKeyFilters =>
      List<Verdict>.unmodifiable(_sampleAnswerKeyFilters);

  /// First answer key, kept for single-value callers.
  Verdict? get sampleAnswerKeyFilter => _first(_sampleAnswerKeyFilters);

  MasterDataStatus get status => _status[_section]!;

  AppException? get error => _errors[_section];

  List<Plant> get plants => _plants;

  List<Line> get lines => _lines;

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
      MasterDataSection.lines => _lines.length,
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

  /// Loads [section] for a dependent picker, without applying the search or
  /// the filters of the Master Data screen.
  ///
  /// Pickers must offer every option, so the remaining pages are loaded too.
  /// A list loaded earlier under a search or filter is not reusable here, even
  /// when its status is `success`.
  Future<void> ensureSectionLoaded(MasterDataSection section) {
    if (_status[section] == MasterDataStatus.loading) {
      return Future<void>.value();
    }
    if (_status[section] == MasterDataStatus.success &&
        _pickerLoadedSections.contains(section) &&
        !(_pages[section]?.hasMore ?? false)) {
      return Future<void>.value();
    }
    return _loadSection(
      section,
      useSearch: false,
      useFilters: false,
      loadAll: true,
    );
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

  /// Applies one plant code, replacing earlier values.
  Future<void> setPlantCodeFilter(String value) =>
      setPlantCodeFilters(<String>[value]);

  /// Applies several plant codes to the plant list (OR inside the filter).
  Future<void> setPlantCodeFilters(Iterable<String> values) {
    return _setFilterValues(
      MasterDataSection.plants,
      _plantCodeFilters,
      _cleanStrings(values),
    );
  }

  /// Adds or removes one plant code from the plant filter.
  Future<void> togglePlantCodeFilter(String value) {
    return _toggleFilterValue(
      MasterDataSection.plants,
      _plantCodeFilters,
      value.trim(),
    );
  }

  /// Applies one active state, or clears the filter with `null`.
  Future<void> setPlantIsActiveFilter(bool? value) {
    return _setFilterValues(
      MasterDataSection.plants,
      _plantIsActiveFilters,
      value == null ? const <bool>[] : <bool>[value],
    );
  }

  /// Applies several active states to the plant list (OR inside the filter).
  Future<void> setPlantIsActiveFilters(Iterable<bool> values) {
    return _setFilterValues(
      MasterDataSection.plants,
      _plantIsActiveFilters,
      values.toSet().toList(growable: false),
    );
  }

  /// Adds or removes one active state from the plant filter.
  Future<void> togglePlantIsActiveFilter(bool value) {
    return _toggleFilterValue(
      MasterDataSection.plants,
      _plantIsActiveFilters,
      value,
    );
  }

  /// Adds or removes one plant from the line filter.
  Future<void> toggleLinePlantFilter(int plantId) {
    return _applyFilter(MasterDataSection.lines, () {
      if (!_linePlantFilterIds.remove(plantId)) {
        _linePlantFilterIds.add(plantId);
      }
      return true;
    });
  }

  /// Clears the plant filter of the line list.
  Future<void> clearLinePlantFilter() {
    return _applyFilter(MasterDataSection.lines, () {
      if (_linePlantFilterIds.isEmpty) {
        return false;
      }
      _linePlantFilterIds.clear();
      return true;
    });
  }

  /// Applies one line code, replacing earlier values.
  Future<void> setLineCodeFilter(String value) =>
      setLineCodeFilters(<String>[value]);

  /// Applies several line codes (OR inside the filter).
  Future<void> setLineCodeFilters(Iterable<String> values) {
    return _setFilterValues(
      MasterDataSection.lines,
      _lineCodeFilters,
      _cleanStrings(values),
    );
  }

  /// Adds or removes one line code from the filter.
  Future<void> toggleLineCodeFilter(String value) {
    return _toggleFilterValue(
      MasterDataSection.lines,
      _lineCodeFilters,
      value.trim(),
    );
  }

  /// Applies one active state, or clears the filter with `null`.
  Future<void> setLineIsActiveFilter(bool? value) {
    return _setFilterValues(
      MasterDataSection.lines,
      _lineIsActiveFilters,
      value == null ? const <bool>[] : <bool>[value],
    );
  }

  /// Applies several active states to the line list (OR inside the filter).
  Future<void> setLineIsActiveFilters(Iterable<bool> values) {
    return _setFilterValues(
      MasterDataSection.lines,
      _lineIsActiveFilters,
      values.toSet().toList(growable: false),
    );
  }

  /// Adds or removes one active state from the line filter.
  Future<void> toggleLineIsActiveFilter(bool value) {
    return _toggleFilterValue(
      MasterDataSection.lines,
      _lineIsActiveFilters,
      value,
    );
  }

  /// Applies one part type name, replacing earlier values.
  Future<void> setPartTypeNameFilter(String value) =>
      setPartTypeNameFilters(<String>[value]);

  /// Applies several part type names (OR inside the filter).
  Future<void> setPartTypeNameFilters(Iterable<String> values) {
    return _setFilterValues(
      MasterDataSection.partTypes,
      _partTypeNameFilters,
      _cleanStrings(values),
    );
  }

  /// Adds or removes one part type name from the filter.
  Future<void> togglePartTypeNameFilter(String value) {
    return _toggleFilterValue(
      MasterDataSection.partTypes,
      _partTypeNameFilters,
      value.trim(),
    );
  }

  /// Adds or removes one plant from the team filter.
  Future<void> toggleTeamPlantFilter(int plantId) {
    return _applyFilter(MasterDataSection.teams, () {
      if (!_teamPlantFilterIds.remove(plantId)) {
        _teamPlantFilterIds.add(plantId);
      }
      return true;
    });
  }

  /// Clears the plant filter of the team list.
  Future<void> clearTeamPlantFilter() {
    return _applyFilter(MasterDataSection.teams, () {
      if (_teamPlantFilterIds.isEmpty) {
        return false;
      }
      _teamPlantFilterIds.clear();
      return true;
    });
  }

  /// Applies one team name, replacing earlier values.
  Future<void> setTeamNameFilter(String value) =>
      setTeamNameFilters(<String>[value]);

  /// Applies several team names (OR inside the filter).
  Future<void> setTeamNameFilters(Iterable<String> values) {
    return _setFilterValues(
      MasterDataSection.teams,
      _teamNameFilters,
      _cleanStrings(values),
    );
  }

  /// Adds or removes one team name from the filter.
  Future<void> toggleTeamNameFilter(String value) {
    return _toggleFilterValue(
      MasterDataSection.teams,
      _teamNameFilters,
      value.trim(),
    );
  }

  /// Applies one part type id, replacing earlier values.
  Future<void> setSamplePartTypeFilter(int partTypeId) =>
      setSamplePartTypeFilters(<int>[partTypeId]);

  /// Applies several part type ids to the sample list (OR inside the filter).
  Future<void> setSamplePartTypeFilters(Iterable<int> values) {
    return _applyFilter(MasterDataSection.samples, () {
      final next = values.toSet();
      if (setEquals(_samplePartTypeFilterIds, next)) {
        return false;
      }
      _samplePartTypeFilterIds
        ..clear()
        ..addAll(next);
      return true;
    });
  }

  /// Adds or removes one part type from the sample filter.
  Future<void> toggleSamplePartTypeFilter(int partTypeId) {
    return _applyFilter(MasterDataSection.samples, () {
      if (!_samplePartTypeFilterIds.remove(partTypeId)) {
        _samplePartTypeFilterIds.add(partTypeId);
      }
      return true;
    });
  }

  /// Clears the part type filter of the sample list.
  Future<void> clearSamplePartTypeFilter() {
    return _applyFilter(MasterDataSection.samples, () {
      if (_samplePartTypeFilterIds.isEmpty) {
        return false;
      }
      _samplePartTypeFilterIds.clear();
      return true;
    });
  }

  /// Applies one sample code, replacing earlier values.
  Future<void> setSampleCodeFilter(String value) =>
      setSampleCodeFilters(<String>[value]);

  /// Applies several sample codes (OR inside the filter).
  Future<void> setSampleCodeFilters(Iterable<String> values) {
    return _setFilterValues(
      MasterDataSection.samples,
      _sampleCodeFilters,
      _cleanStrings(values),
    );
  }

  /// Adds or removes one sample code from the filter.
  Future<void> toggleSampleCodeFilter(String value) {
    return _toggleFilterValue(
      MasterDataSection.samples,
      _sampleCodeFilters,
      value.trim(),
    );
  }

  /// Applies one answer key, or clears the filter with `null`.
  Future<void> setSampleAnswerKeyFilter(Verdict? value) {
    return _setFilterValues(
      MasterDataSection.samples,
      _sampleAnswerKeyFilters,
      value == null ? const <Verdict>[] : <Verdict>[value],
    );
  }

  /// Applies several backend answer keys (OR inside the filter).
  Future<void> setSampleAnswerKeyFilters(Iterable<Verdict> values) {
    return _setFilterValues(
      MasterDataSection.samples,
      _sampleAnswerKeyFilters,
      values.toSet().toList(growable: false),
    );
  }

  /// Adds or removes one answer key from the sample filter.
  Future<void> toggleSampleAnswerKeyFilter(Verdict value) {
    return _toggleFilterValue(
      MasterDataSection.samples,
      _sampleAnswerKeyFilters,
      value,
    );
  }

  Future<void> _setFilterValues<T>(
    MasterDataSection section,
    List<T> target,
    List<T> next,
  ) {
    return _applyFilter(section, () {
      if (_sameValues(target, next)) {
        return false;
      }
      target
        ..clear()
        ..addAll(next);
      return true;
    });
  }

  Future<void> _toggleFilterValue<T>(
    MasterDataSection section,
    List<T> target,
    T value,
  ) {
    return _applyFilter(section, () {
      if (!target.remove(value)) {
        target.add(value);
      }
      return true;
    });
  }

  List<String> _cleanStrings(Iterable<String> values) {
    final result = <String>[];
    for (final value in values) {
      final trimmed = value.trim();
      if (trimmed.isNotEmpty && !result.contains(trimmed)) {
        result.add(trimmed);
      }
    }
    return result;
  }

  bool _sameValues<T>(List<T> current, List<T> next) {
    if (current.length != next.length) {
      return false;
    }
    for (var index = 0; index < current.length; index++) {
      if (current[index] != next[index]) {
        return false;
      }
    }
    return true;
  }

  T? _first<T>(List<T> values) => values.isEmpty ? null : values.first;

  /// Runs [update] and reloads [section] only when a filter really changed.
  Future<void> _applyFilter(MasterDataSection section, bool Function() update) {
    if (!update()) {
      return Future<void>.value();
    }
    return _loadSection(section);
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

    final page = meta.currentPage + 1;
    final filters = _filtersFor(section, page: page);

    try {
      switch (section) {
        case MasterDataSection.plants:
          final result = await _api.listPlantsWithFilters(filters);
          if (requestId != _requestIds[section]) {
            return;
          }
          _plants = List<Plant>.unmodifiable(<Plant>[
            ..._plants,
            ...result.items,
          ]);
          _pages[section] = result.meta;
        case MasterDataSection.lines:
          final result = await _api.listLinesWithFilters(filters);
          if (requestId != _requestIds[section]) {
            return;
          }
          _lines = List<Line>.unmodifiable(<Line>[..._lines, ...result.items]);
          _pages[section] = result.meta;
        case MasterDataSection.partTypes:
          final result = await _api.listPartTypesWithFilters(filters);
          if (requestId != _requestIds[section]) {
            return;
          }
          _partTypes = List<PartType>.unmodifiable(<PartType>[
            ..._partTypes,
            ...result.items,
          ]);
          _pages[section] = result.meta;
        case MasterDataSection.teams:
          final result = await _api.listTeamsWithFilters(filters);
          if (requestId != _requestIds[section]) {
            return;
          }
          _teams = List<Team>.unmodifiable(<Team>[..._teams, ...result.items]);
          _pages[section] = result.meta;
        case MasterDataSection.samples:
          final result = await _api.listSamplesWithFilters(filters);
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

  Future<Line> createLine(LineRequest request) async {
    _beginSave();
    try {
      final line = await _api.createLine(request);
      await _reloadSection(MasterDataSection.lines);
      return line;
    } finally {
      _endSave();
    }
  }

  Future<Line> updateLine(int id, LineRequest request) async {
    _beginSave();
    try {
      final line = await _api.updateLine(id, request);
      await _reloadSection(MasterDataSection.lines);
      return line;
    } finally {
      _endSave();
    }
  }

  Future<void> deleteLine(int id) {
    return _deleteItem(MasterDataSection.lines, id, _api.deleteLine);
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
    _plantCodeFilters.clear();
    _plantIsActiveFilters.clear();
    _linePlantFilterIds.clear();
    _lineCodeFilters.clear();
    _lineIsActiveFilters.clear();
    _partTypeNameFilters.clear();
    _teamPlantFilterIds.clear();
    _teamNameFilters.clear();
    _samplePartTypeFilterIds.clear();
    _sampleCodeFilters.clear();
    _sampleAnswerKeyFilters.clear();
    _plants = const <Plant>[];
    _lines = const <Line>[];
    _partTypes = const <PartType>[];
    _teams = const <Team>[];
    _samples = const <Sample>[];
    for (final section in MasterDataSection.values) {
      _pages[section] = null;
    }
    _loadingMore.clear();
    _pickerLoadedSections.clear();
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
    bool useFilters = true,
    int pages = 1,
    bool loadAll = false,
  }) async {
    final requestId = (_requestIds[section] ?? 0) + 1;
    _requestIds[section] = requestId;
    _status[section] = MasterDataStatus.loading;
    _errors[section] = null;
    _loadingMore.remove(section);
    _pickerLoadedSections.remove(section);
    notifyListeners();

    final pageLimit = loadAll ? null : pages;

    try {
      switch (section) {
        case MasterDataSection.plants:
          final result = await _collectPages<Plant>(
            section: section,
            requestId: requestId,
            pages: pageLimit,
            fetch: (page) => _api.listPlantsWithFilters(
              _filtersFor(
                MasterDataSection.plants,
                useSearch: useSearch,
                useFilters: useFilters,
                page: page,
              ),
            ),
          );
          if (requestId != _requestIds[section]) {
            return;
          }
          _plants = result.items;
          _pages[section] = result.meta;
        case MasterDataSection.lines:
          final result = await _collectPages<Line>(
            section: section,
            requestId: requestId,
            pages: pageLimit,
            fetch: (page) => _api.listLinesWithFilters(
              _filtersFor(
                MasterDataSection.lines,
                useSearch: useSearch,
                useFilters: useFilters,
                page: page,
              ),
            ),
          );
          if (requestId != _requestIds[section]) {
            return;
          }
          _lines = result.items;
          _pages[section] = result.meta;
        case MasterDataSection.partTypes:
          final result = await _collectPages<PartType>(
            section: section,
            requestId: requestId,
            pages: pageLimit,
            fetch: (page) => _api.listPartTypesWithFilters(
              _filtersFor(
                MasterDataSection.partTypes,
                useSearch: useSearch,
                useFilters: useFilters,
                page: page,
              ),
            ),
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
            fetch: (page) => _api.listTeamsWithFilters(
              _filtersFor(
                MasterDataSection.teams,
                useSearch: useSearch,
                useFilters: useFilters,
                page: page,
              ),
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
            fetch: (page) => _api.listSamplesWithFilters(
              _filtersFor(
                MasterDataSection.samples,
                useSearch: useSearch,
                useFilters: useFilters,
                page: page,
              ),
            ),
          );
          if (requestId != _requestIds[section]) {
            return;
          }
          _samples = result.items;
          _pages[section] = result.meta;
      }
      if (!useSearch && !useFilters) {
        _pickerLoadedSections.add(section);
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

  /// Builds the typed request of one section. Pickers pass `false` for search
  /// and filters so their options stay complete.
  MasterDataListFilters _filtersFor(
    MasterDataSection section, {
    bool useSearch = true,
    bool useFilters = true,
    int page = 1,
  }) {
    final search = useSearch && _search.isNotEmpty ? <String>[_search] : null;
    return switch (section) {
      MasterDataSection.plants => MasterDataListFilters(
        search: search,
        code: useFilters && _plantCodeFilters.isNotEmpty
            ? List<String>.of(_plantCodeFilters)
            : null,
        isActive: useFilters && _plantIsActiveFilters.isNotEmpty
            ? List<bool>.of(_plantIsActiveFilters)
            : null,
        page: page,
      ),
      MasterDataSection.lines => MasterDataListFilters(
        search: search,
        code: useFilters && _lineCodeFilters.isNotEmpty
            ? List<String>.of(_lineCodeFilters)
            : null,
        isActive: useFilters && _lineIsActiveFilters.isNotEmpty
            ? List<bool>.of(_lineIsActiveFilters)
            : null,
        plantIds: useFilters && _linePlantFilterIds.isNotEmpty
            ? _linePlantFilterIds.toList(growable: false)
            : null,
        page: page,
      ),
      MasterDataSection.partTypes => MasterDataListFilters(
        search: search,
        name: useFilters && _partTypeNameFilters.isNotEmpty
            ? List<String>.of(_partTypeNameFilters)
            : null,
        page: page,
      ),
      MasterDataSection.teams => MasterDataListFilters(
        search: search,
        name: useFilters && _teamNameFilters.isNotEmpty
            ? List<String>.of(_teamNameFilters)
            : null,
        plantIds: useFilters && _teamPlantFilterIds.isNotEmpty
            ? _teamPlantFilterIds.toList(growable: false)
            : null,
        page: page,
      ),
      MasterDataSection.samples => MasterDataListFilters(
        search: search,
        code: useFilters && _sampleCodeFilters.isNotEmpty
            ? List<String>.of(_sampleCodeFilters)
            : null,
        answerKey: useFilters && _sampleAnswerKeyFilters.isNotEmpty
            ? List<Verdict>.of(_sampleAnswerKeyFilters)
            : null,
        partTypeIds: useFilters && _samplePartTypeFilterIds.isNotEmpty
            ? _samplePartTypeFilterIds.toList(growable: false)
            : null,
        page: page,
      ),
    };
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
      case MasterDataSection.lines:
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
