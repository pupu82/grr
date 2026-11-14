import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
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

/// Master-data endpoints exposed by the Laravel API.
///
/// Reads are allowed for Admin and Manager, writes only for Admin. Laravel
/// remains the authority: the client never decides access or validity.
class MasterDataApi {
  MasterDataApi(this._dio);

  final Dio _dio;

  // Plants.

  /// Lists one page of plants. The server fixes the page size at 50.
  Future<PagedList<Plant>> listPlants({String? search, int page = 1}) {
    return _getList(
      ApiEndpoints.plants,
      query: _query(search: search, page: page),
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

  // Part types.

  /// Lists one page of part types. The server fixes the page size at 50.
  Future<PagedList<PartType>> listPartTypes({String? search, int page = 1}) {
    return _getList(
      ApiEndpoints.partTypes,
      query: _query(search: search, page: page),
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
  Future<PagedList<Team>> listTeams({
    String? search,
    int? plantId,
    int page = 1,
  }) {
    return _getList(
      ApiEndpoints.teams,
      query: _query(search: search, plantId: plantId, page: page),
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
  Future<PagedList<Sample>> listSamples({
    String? search,
    int? partTypeId,
    int page = 1,
  }) {
    return _getList(
      ApiEndpoints.samples,
      query: _query(search: search, partTypeId: partTypeId, page: page),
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
    String? search,
    int? plantId,
    int? partTypeId,
    int page = 1,
  }) {
    return <String, dynamic>{
      if (search != null && search.isNotEmpty) 'search': search,
      'plant_id': ?plantId,
      'part_type_id': ?partTypeId,
      // The server fixes the page size; only the page number is client-chosen.
      if (page > 1) 'page': page,
    };
  }

  Future<PagedList<T>> _getList<T>(
    String path, {
    Map<String, dynamic>? query,
    required T Function(Map<String, dynamic>) parse,
  }) {
    return mapRequestErrors(() async {
      final response = await _dio.get<Object?>(path, queryParameters: query);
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
