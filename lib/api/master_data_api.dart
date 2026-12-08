import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import '../constants/app_enums.dart';
import '../model/master_data/line.dart';
import '../model/master_data/master_data_requests.dart';
import '../model/master_data/part_type.dart';
import '../model/master_data/plant.dart';
import '../model/master_data/sample.dart';
import '../model/master_data/sample_key_history.dart';
import '../model/master_data/team.dart';
import '../model/model_json.dart';
import '../model/pagination.dart';
import '../utils/app_exception.dart';
import '../utils/request.dart';

/// Filters of one master-data list request.
///
/// Contract revision 22 allows every filter to carry one value or several.
/// One value is sent as a scalar query parameter; several values become
/// `filter[]=a&filter[]=b` through Dio's `ListFormat.multiCompatible`.
/// Laravel ORs values inside a filter and ANDs different filters.
class MasterDataListFilters {
  const MasterDataListFilters({
    this.search,
    this.code,
    this.name,
    this.isActive,
    this.plantIds,
    this.partTypeIds,
    this.answerKey,
    this.page = 1,
  });

  final List<String>? search;
  final List<String>? code;
  final List<String>? name;
  final List<bool>? isActive;
  final List<int>? plantIds;
  final List<int>? partTypeIds;
  final List<Verdict>? answerKey;

  /// Page number only. The server fixes the page size; `per_page` is never sent.
  final int page;

  /// Whether a request needs the array form of at least one filter.
  bool get hasArrays {
    return <Object?>[
      search,
      code,
      name,
      isActive,
      plantIds,
      partTypeIds,
      answerKey,
    ].any((values) => values is List && values.length > 1);
  }
}

/// Master-data endpoints exposed by the Laravel API.
///
/// Reads are allowed for Admin and Manager, writes only for Admin. Laravel
/// remains the authority: the client never decides access or validity.
class MasterDataApi {
  MasterDataApi(this._dio);

  final Dio _dio;

  // Plants.

  /// Lists one page of plants. The server fixes the page size at 50.
  ///
  /// Kept as the single-value entry point; [listPlantsWithFilters] accepts the
  /// same filters with one or several values each.
  Future<PagedList<Plant>> listPlants({
    String? search,
    String? code,
    bool? isActive,
    int page = 1,
  }) {
    return _listPlants(
      MasterDataListFilters(
        search: _one(search),
        code: _one(code),
        isActive: _one(isActive),
        page: page,
      ),
    );
  }

  /// Lists one page of plants using typed, multi-value filters.
  Future<PagedList<Plant>> listPlantsWithFilters(
    MasterDataListFilters filters,
  ) {
    if (!filters.hasArrays) {
      // Preserve the scalar entry point for existing single-value callers.
      return listPlants(
        search: _first(filters.search),
        code: _first(filters.code),
        isActive: _first(filters.isActive),
        page: filters.page,
      );
    }
    return _listPlants(filters);
  }

  Future<PagedList<Plant>> _listPlants(MasterDataListFilters filters) {
    return _getList(
      ApiEndpoints.plants,
      query: _query(
        search: filters.search,
        code: filters.code,
        isActive: filters.isActive,
        page: filters.page,
      ),
      parse: Plant.fromJson,
    );
  }

  Future<Plant> createPlant(PlantRequest request) {
    return _postSingle(ApiEndpoints.plants, request.toJson(), Plant.fromJson);
  }

  Future<Plant> updatePlant(int id, PlantRequest request) {
    return _patchSingle(
      ApiEndpoints.plant(id),
      request.toJson(),
      Plant.fromJson,
    );
  }

  Future<void> deletePlant(int id) => _delete(ApiEndpoints.plant(id));

  // Lines.

  /// Lists one page of production lines. The server fixes the page size at 50.
  ///
  /// Contract revision 26 filters lines by `plant_id`, `search`, `code` and
  /// `is_active`. Several plant ids become `plant_id[]=1&plant_id[]=2`; Laravel
  /// ORs values inside one filter and ANDs different filters.
  Future<PagedList<Line>> listLines({
    String? search,
    String? code,
    bool? isActive,
    List<int>? plantIds,
    int page = 1,
  }) {
    return _listLines(
      MasterDataListFilters(
        search: _one(search),
        code: _one(code),
        isActive: _one(isActive),
        plantIds: plantIds,
        page: page,
      ),
    );
  }

  /// Lists one page of production lines using typed, multi-value filters.
  Future<PagedList<Line>> listLinesWithFilters(MasterDataListFilters filters) {
    if (!filters.hasArrays) {
      return listLines(
        search: _first(filters.search),
        code: _first(filters.code),
        isActive: _first(filters.isActive),
        plantIds: filters.plantIds,
        page: filters.page,
      );
    }
    return _listLines(filters);
  }

  Future<PagedList<Line>> _listLines(MasterDataListFilters filters) {
    return _getList(
      ApiEndpoints.lines,
      query: _query(
        search: filters.search,
        code: filters.code,
        isActive: filters.isActive,
        plantIds: filters.plantIds,
        page: filters.page,
      ),
      parse: Line.fromJson,
    );
  }

  Future<Line> createLine(LineRequest request) {
    return _postSingle(ApiEndpoints.lines, request.toJson(), Line.fromJson);
  }

  Future<Line> updateLine(int id, LineRequest request) {
    return _patchSingle(ApiEndpoints.line(id), request.toJson(), Line.fromJson);
  }

  Future<void> deleteLine(int id) => _delete(ApiEndpoints.line(id));

  // Part types.

  /// Lists one page of part types. The server fixes the page size at 50.
  Future<PagedList<PartType>> listPartTypes({
    String? search,
    String? name,
    int page = 1,
  }) {
    return _listPartTypes(
      MasterDataListFilters(search: _one(search), name: _one(name), page: page),
    );
  }

  /// Lists one page of part types using typed, multi-value filters.
  Future<PagedList<PartType>> listPartTypesWithFilters(
    MasterDataListFilters filters,
  ) {
    if (!filters.hasArrays) {
      return listPartTypes(
        search: _first(filters.search),
        name: _first(filters.name),
        page: filters.page,
      );
    }
    return _listPartTypes(filters);
  }

  Future<PagedList<PartType>> _listPartTypes(MasterDataListFilters filters) {
    return _getList(
      ApiEndpoints.partTypes,
      query: _query(
        search: filters.search,
        name: filters.name,
        page: filters.page,
      ),
      parse: PartType.fromJson,
    );
  }

  Future<PartType> createPartType(PartTypeRequest request) {
    return _postSingle(
      ApiEndpoints.partTypes,
      request.toJson(),
      PartType.fromJson,
    );
  }

  Future<PartType> updatePartType(int id, PartTypeRequest request) {
    return _patchSingle(
      ApiEndpoints.partType(id),
      request.toJson(),
      PartType.fromJson,
    );
  }

  Future<void> deletePartType(int id) => _delete(ApiEndpoints.partType(id));

  // Teams.

  /// Lists one page of teams. The server fixes the page size at 50.
  ///
  /// Several plant ids are sent as `plant_id[]=1&plant_id[]=2`; Laravel ORs
  /// values inside one filter and ANDs different filters.
  Future<PagedList<Team>> listTeams({
    String? search,
    String? name,
    List<int>? plantIds,
    int page = 1,
  }) {
    return _listTeams(
      MasterDataListFilters(
        search: _one(search),
        name: _one(name),
        plantIds: plantIds,
        page: page,
      ),
    );
  }

  /// Lists one page of teams using typed, multi-value filters.
  Future<PagedList<Team>> listTeamsWithFilters(MasterDataListFilters filters) {
    if (!filters.hasArrays) {
      return listTeams(
        search: _first(filters.search),
        name: _first(filters.name),
        plantIds: filters.plantIds,
        page: filters.page,
      );
    }
    return _listTeams(filters);
  }

  Future<PagedList<Team>> _listTeams(MasterDataListFilters filters) {
    return _getList(
      ApiEndpoints.teams,
      query: _query(
        search: filters.search,
        name: filters.name,
        plantIds: filters.plantIds,
        page: filters.page,
      ),
      parse: Team.fromJson,
    );
  }

  Future<Team> createTeam(TeamRequest request) {
    return _postSingle(ApiEndpoints.teams, request.toJson(), Team.fromJson);
  }

  Future<Team> updateTeam(int id, TeamRequest request) {
    return _patchSingle(ApiEndpoints.team(id), request.toJson(), Team.fromJson);
  }

  Future<void> deleteTeam(int id) => _delete(ApiEndpoints.team(id));

  // Samples.

  /// Lists one page of samples. The server fixes the page size at 50.
  ///
  /// Several part type ids are sent as `part_type_id[]=1&part_type_id[]=2`.
  /// The answer key is a backend filter only; the value is never translated.
  Future<PagedList<Sample>> listSamples({
    String? search,
    String? code,
    Verdict? answerKey,
    List<int>? partTypeIds,
    int page = 1,
  }) {
    return _listSamples(
      MasterDataListFilters(
        search: _one(search),
        code: _one(code),
        answerKey: _one(answerKey),
        partTypeIds: partTypeIds,
        page: page,
      ),
    );
  }

  /// Lists one page of samples using typed, multi-value filters.
  Future<PagedList<Sample>> listSamplesWithFilters(
    MasterDataListFilters filters,
  ) {
    if (!filters.hasArrays) {
      return listSamples(
        search: _first(filters.search),
        code: _first(filters.code),
        answerKey: _first(filters.answerKey),
        partTypeIds: filters.partTypeIds,
        page: filters.page,
      );
    }
    return _listSamples(filters);
  }

  Future<PagedList<Sample>> _listSamples(MasterDataListFilters filters) {
    return _getList(
      ApiEndpoints.samples,
      query: _query(
        search: filters.search,
        code: filters.code,
        answerKey: filters.answerKey,
        partTypeIds: filters.partTypeIds,
        page: filters.page,
      ),
      parse: Sample.fromJson,
    );
  }

  Future<Sample> createSample(SampleRequest request) {
    return _postSingle(ApiEndpoints.samples, request.toJson(), Sample.fromJson);
  }

  Future<Sample> updateSample(int id, SampleRequest request) {
    return _patchSingle(
      ApiEndpoints.sample(id),
      request.toJson(),
      Sample.fromJson,
    );
  }

  Future<void> deleteSample(int id) => _delete(ApiEndpoints.sample(id));

  /// Lists one page of answer-key changes of [sampleId], newest first.
  Future<PagedList<SampleKeyHistory>> listSampleKeyHistories(
    int sampleId, {
    int page = 1,
  }) {
    return _getList(
      ApiEndpoints.sampleKeyHistories(sampleId),
      query: _query(page: page),
      parse: SampleKeyHistory.fromJson,
    );
  }

  Map<String, dynamic> _query({
    List<String>? search,
    List<String>? code,
    List<String>? name,
    List<bool>? isActive,
    List<int>? plantIds,
    List<int>? partTypeIds,
    List<Verdict>? answerKey,
    int page = 1,
  }) {
    return <String, dynamic>{
      'search': ?_filterValues(search, (value) => value),
      'code': ?_filterValues(code, (value) => value),
      'name': ?_filterValues(name, (value) => value),
      // Laravel expects 1 or 0, not a JSON boolean.
      'is_active': ?_filterValues(isActive, (value) => value ? 1 : 0),
      'plant_id': ?_filterValues(plantIds, (value) => value),
      'part_type_id': ?_filterValues(partTypeIds, (value) => value),
      'answer_key': ?_filterValues(answerKey, (value) => value.apiValue),
      // The server fixes the page size; only the page number is client-chosen.
      if (page > 1) 'page': page,
    };
  }

  /// One value stays a scalar query parameter; several become a list that Dio
  /// encodes as `filter[]=a&filter[]=b`. Empty strings are ignored so clearing
  /// a text filter does not send an empty `search`, `code` or `name`.
  Object? _filterValues<T>(List<T>? values, Object Function(T) encode) {
    if (values == null || values.isEmpty) {
      return null;
    }
    final encoded = <Object>[
      for (final value in values)
        if (value is! String || value.isNotEmpty) encode(value),
    ];
    if (encoded.isEmpty) {
      return null;
    }
    final unique = encoded.toSet().toList(growable: false);
    return unique.length == 1 ? unique.single : unique;
  }

  List<T>? _one<T>(T? value) => value == null ? null : <T>[value];

  T? _first<T>(List<T>? values) =>
      values == null || values.isEmpty ? null : values.first;

  Future<PagedList<T>> _getList<T>(
    String path, {
    Map<String, dynamic>? query,
    required T Function(Map<String, dynamic>) parse,
  }) {
    return mapRequestErrors(() async {
      final response = await _dio.get<Object?>(
        path,
        queryParameters: query,
        // Contract revision 17 uses `filter[]=a&filter[]=b` for multi-value.
        options: Options(listFormat: ListFormat.multiCompatible),
      );
      return _parseList(response.data, parse);
    });
  }

  Future<T> _postSingle<T>(
    String path,
    Map<String, dynamic> body,
    T Function(Map<String, dynamic>) parse,
  ) {
    return mapRequestErrors(() async {
      final response = await _dio.post<Object?>(path, data: body);
      return _parseSingle(response.data, parse);
    });
  }

  Future<T> _patchSingle<T>(
    String path,
    Map<String, dynamic> body,
    T Function(Map<String, dynamic>) parse,
  ) {
    return mapRequestErrors(() async {
      final response = await _dio.patch<Object?>(path, data: body);
      return _parseSingle(response.data, parse);
    });
  }

  Future<void> _delete(String path) {
    return mapRequestErrors(() async {
      await _dio.delete<Object?>(path);
    });
  }

  PagedList<T> _parseList<T>(
    Object? body,
    T Function(Map<String, dynamic>) parse,
  ) {
    try {
      final envelope = asJsonMap(body);
      if (envelope == null) {
        throw const FormatException('Master data response is not an object.');
      }
      final data = envelope['data'];
      if (data is! List) {
        throw const FormatException('Master data list has no data array.');
      }
      final items = data
          .map(asJsonMap)
          .whereType<Map<String, dynamic>>()
          .map(parse)
          .toList(growable: false);
      return PagedList<T>(
        items: items,
        meta: PageMeta.fromJson(envelope['meta'], itemCount: items.length),
      );
    } on FormatException {
      throw const AppException(kind: AppExceptionKind.invalidResponse);
    }
  }

  T _parseSingle<T>(Object? body, T Function(Map<String, dynamic>) parse) {
    try {
      final envelope = asJsonMap(body);
      if (envelope == null) {
        throw const FormatException('Master data response is not an object.');
      }
      final data = asJsonMap(envelope['data']);
      if (data == null) {
        throw const FormatException('Master data response has no data object.');
      }
      return parse(data);
    } on FormatException {
      throw const AppException(kind: AppExceptionKind.invalidResponse);
    }
  }
}
