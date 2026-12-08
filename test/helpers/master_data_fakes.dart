import 'package:dio/dio.dart';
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
import 'package:aaa/utils/app_exception.dart';

/// [MasterDataApi] substitute for widget and store tests.
///
/// It keeps an in-memory list per resource and records the filters the store
/// applied, so tests stay deterministic and never touch the network.
class FakeMasterDataApi extends MasterDataApi {
  FakeMasterDataApi({
    List<Plant> plants = const <Plant>[],
    List<Line> lines = const <Line>[],
    List<PartType> partTypes = const <PartType>[],
    List<Team> teams = const <Team>[],
    List<Sample> samples = const <Sample>[],
    List<SampleKeyHistory> keyHistories = const <SampleKeyHistory>[],
    this.pageSize = 50,
    this.listError,
  }) : plants = List<Plant>.of(plants),
       lines = List<Line>.of(lines),
       partTypes = List<PartType>.of(partTypes),
       teams = List<Team>.of(teams),
       samples = List<Sample>.of(samples),
       keyHistories = List<SampleKeyHistory>.of(keyHistories),
       super(Dio());

  List<Plant> plants;
  List<Line> lines;
  List<PartType> partTypes;
  List<Team> teams;
  List<Sample> samples;
  List<SampleKeyHistory> keyHistories;

  /// Number of rows returned per page, mirroring the server-fixed page size.
  final int pageSize;

  /// When set, every list request throws it.
  AppException? listError;

  final List<String?> plantSearches = <String?>[];
  final List<String?> plantCodeFilters = <String?>[];
  final List<bool?> plantActiveFilters = <bool?>[];
  final List<String?> lineSearches = <String?>[];
  final List<String?> lineCodeFilters = <String?>[];
  final List<bool?> lineActiveFilters = <bool?>[];
  final List<List<int>?> linePlantFilters = <List<int>?>[];
  final List<String?> partTypeSearches = <String?>[];
  final List<String?> partTypeNameFilters = <String?>[];
  final List<String?> teamSearches = <String?>[];
  final List<String?> teamNameFilters = <String?>[];
  final List<List<int>?> teamPlantFilters = <List<int>?>[];
  final List<String?> sampleSearches = <String?>[];
  final List<String?> sampleCodeFilters = <String?>[];
  final List<Verdict?> sampleAnswerKeyFilters = <Verdict?>[];
  final List<List<int>?> samplePartTypeFilters = <List<int>?>[];
  final List<int> keyHistorySampleIds = <int>[];

  final List<int> plantPages = <int>[];
  final List<int> linePages = <int>[];
  final List<int> partTypePages = <int>[];
  final List<int> teamPages = <int>[];
  final List<int> samplePages = <int>[];
  final List<int> keyHistoryPages = <int>[];

  int _nextId = 1000;

  @override
  Future<PagedList<Plant>> listPlants({
    String? search,
    String? code,
    bool? isActive,
    int page = 1,
  }) async {
    plantSearches.add(search);
    plantCodeFilters.add(code);
    plantActiveFilters.add(isActive);
    plantPages.add(page);
    _throwIfNeeded();
    final filtered = plants
        .where(
          (plant) =>
              (code == null || plant.code.contains(code)) &&
              (isActive == null || plant.isActive == isActive),
        )
        .toList(growable: false);
    return _pageOf(filtered, page);
  }

  @override
  Future<PagedList<Line>> listLines({
    String? search,
    String? code,
    bool? isActive,
    List<int>? plantIds,
    int page = 1,
  }) async {
    lineSearches.add(search);
    lineCodeFilters.add(code);
    lineActiveFilters.add(isActive);
    linePlantFilters.add(plantIds);
    linePages.add(page);
    _throwIfNeeded();
    final ids = plantIds == null || plantIds.isEmpty ? null : plantIds.toSet();
    final filtered = lines
        .where(
          (line) =>
              (code == null || line.code.contains(code)) &&
              (isActive == null || line.isActive == isActive) &&
              (ids == null || ids.contains(line.plantId)),
        )
        .toList(growable: false);
    return _pageOf(filtered, page);
  }

  @override
  Future<PagedList<PartType>> listPartTypes({
    String? search,
    String? name,
    int page = 1,
  }) async {
    partTypeSearches.add(search);
    partTypeNameFilters.add(name);
    partTypePages.add(page);
    _throwIfNeeded();
    final filtered = name == null
        ? partTypes
        : partTypes
              .where((partType) => partType.name.contains(name))
              .toList(growable: false);
    return _pageOf(filtered, page);
  }

  @override
  Future<PagedList<Team>> listTeams({
    String? search,
    String? name,
    List<int>? plantIds,
    int page = 1,
  }) async {
    teamSearches.add(search);
    teamNameFilters.add(name);
    teamPlantFilters.add(plantIds);
    teamPages.add(page);
    _throwIfNeeded();
    final ids = plantIds == null || plantIds.isEmpty ? null : plantIds.toSet();
    final filtered = teams
        .where(
          (team) =>
              (name == null || team.name.contains(name)) &&
              (ids == null || ids.contains(team.plantId)),
        )
        .toList(growable: false);
    return _pageOf(filtered, page);
  }

  @override
  Future<PagedList<Sample>> listSamples({
    String? search,
    String? code,
    Verdict? answerKey,
    List<int>? partTypeIds,
    int page = 1,
  }) async {
    sampleSearches.add(search);
    sampleCodeFilters.add(code);
    sampleAnswerKeyFilters.add(answerKey);
    samplePartTypeFilters.add(partTypeIds);
    samplePages.add(page);
    _throwIfNeeded();
    final ids = partTypeIds == null || partTypeIds.isEmpty
        ? null
        : partTypeIds.toSet();
    final filtered = samples
        .where(
          (sample) =>
              (code == null || sample.code.contains(code)) &&
              (answerKey == null || sample.answerKey == answerKey) &&
              (ids == null || ids.contains(sample.partTypeId)),
        )
        .toList(growable: false);
    return _pageOf(filtered, page);
  }

  @override
  Future<PagedList<SampleKeyHistory>> listSampleKeyHistories(
    int sampleId, {
    int page = 1,
  }) async {
    keyHistorySampleIds.add(sampleId);
    keyHistoryPages.add(page);
    _throwIfNeeded();
    return _pageOf(keyHistories, page);
  }

  /// Slices [items] into a page that mirrors Laravel's `meta` object.
  PagedList<T> _pageOf<T>(List<T> items, int page) {
    final lastPage = items.isEmpty
        ? 1
        : (items.length + pageSize - 1) ~/ pageSize;
    final currentPage = page < 1 ? 1 : page;
    final start = (currentPage - 1) * pageSize;
    final end = start + pageSize > items.length
        ? items.length
        : start + pageSize;
    final slice = start >= items.length ? <T>[] : items.sublist(start, end);

    return PagedList<T>(
      items: slice,
      meta: PageMeta(
        currentPage: currentPage,
        lastPage: lastPage,
        perPage: pageSize,
        total: items.length,
      ),
    );
  }

  @override
  Future<Plant> createPlant(PlantRequest request) async {
    final plant = Plant(
      id: _nextId++,
      code: request.code ?? '',
      name: request.name ?? '',
      isActive: request.isActive ?? true,
    );
    plants = [...plants, plant];
    return plant;
  }

  @override
  Future<Plant> updatePlant(int id, PlantRequest request) async {
    final plant = Plant(
      id: id,
      code: request.code ?? '',
      name: request.name ?? '',
      isActive: request.isActive ?? true,
    );
    plants = [for (final item in plants) item.id == id ? plant : item];
    return plant;
  }

  @override
  Future<void> deletePlant(int id) async {
    plants = plants.where((item) => item.id != id).toList(growable: false);
  }

  @override
  Future<Line> createLine(LineRequest request) async {
    final line = Line(
      id: _nextId++,
      plantId: request.plantId ?? 0,
      code: request.code ?? '',
      name: request.name ?? '',
      isActive: request.isActive ?? true,
    );
    lines = [...lines, line];
    return line;
  }

  @override
  Future<Line> updateLine(int id, LineRequest request) async {
    final line = Line(
      id: id,
      plantId: request.plantId ?? 0,
      code: request.code ?? '',
      name: request.name ?? '',
      isActive: request.isActive ?? true,
    );
    lines = [for (final item in lines) item.id == id ? line : item];
    return line;
  }

  @override
  Future<void> deleteLine(int id) async {
    lines = lines.where((item) => item.id != id).toList(growable: false);
  }

  @override
  Future<PartType> createPartType(PartTypeRequest request) async {
    final partType = PartType(id: _nextId++, name: request.name ?? '');
    partTypes = [...partTypes, partType];
    return partType;
  }

  @override
  Future<PartType> updatePartType(int id, PartTypeRequest request) async {
    final partType = PartType(id: id, name: request.name ?? '');
    partTypes = [for (final item in partTypes) item.id == id ? partType : item];
    return partType;
  }

  @override
  Future<void> deletePartType(int id) async {
    partTypes = partTypes
        .where((item) => item.id != id)
        .toList(growable: false);
  }

  @override
  Future<Team> createTeam(TeamRequest request) async {
    final team = Team(
      id: _nextId++,
      name: request.name ?? '',
      plantId: request.plantId ?? 0,
    );
    teams = [...teams, team];
    return team;
  }

  @override
  Future<Team> updateTeam(int id, TeamRequest request) async {
    final team = Team(
      id: id,
      name: request.name ?? '',
      plantId: request.plantId ?? 0,
    );
    teams = [for (final item in teams) item.id == id ? team : item];
    return team;
  }

  @override
  Future<void> deleteTeam(int id) async {
    teams = teams.where((item) => item.id != id).toList(growable: false);
  }

  @override
  Future<Sample> createSample(SampleRequest request) async {
    final sample = Sample(
      id: _nextId++,
      code: request.code ?? '',
      partTypeId: request.partTypeId ?? 0,
      answerKey: request.answerKey,
    );
    samples = [...samples, sample];
    return sample;
  }

  @override
  Future<Sample> updateSample(int id, SampleRequest request) async {
    final sample = Sample(
      id: id,
      code: request.code ?? '',
      partTypeId: request.partTypeId ?? 0,
      answerKey: request.answerKey,
    );
    samples = [for (final item in samples) item.id == id ? sample : item];
    return sample;
  }

  @override
  Future<void> deleteSample(int id) async {
    samples = samples.where((item) => item.id != id).toList(growable: false);
  }

  void _throwIfNeeded() {
    final error = listError;
    if (error != null) {
      throw error;
    }
  }
}
