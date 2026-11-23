import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import '../constants/app_enums.dart';
import '../model/activity_log/activity_log_entry.dart';
import '../model/model_json.dart';
import '../model/pagination.dart';
import '../utils/app_exception.dart';
import '../utils/request.dart';

/// Read-only Admin access to the Laravel activity log.
///
/// Laravel owns ordering, filtering, validation and authorization. This class
/// only declares the request and parses the typed paginated response.
class ActivityLogApi {
  ActivityLogApi(this._dio);

  final Dio _dio;

  /// Lists one page of activity, newest first. The server fixes the page size
  /// at 50, so the client never sends `per_page`.
  Future<PagedList<ActivityLogEntry>> listActivityLogs({
    List<ActivityLogAction>? actions,
    List<String>? actorIds,
    ActivityLogSubjectType? subjectType,
    List<String>? subjectIds,
    String? dateFrom,
    String? dateTo,
    int page = 1,
  }) {
    return mapRequestErrors(() async {
      final response = await _dio.get<Object?>(
        ApiEndpoints.activityLogs,
        queryParameters: <String, dynamic>{
          'action': ?_stringFilter(
            actions?.map((action) => action.apiValue).toList(),
          ),
          'actor_id': ?_stringFilter(actorIds),
          if (subjectType != null) 'subject_type': subjectType.apiValue,
          'subject_id': ?_stringFilter(subjectIds),
          if (dateFrom != null && dateFrom.isNotEmpty) 'date_from': dateFrom,
          if (dateTo != null && dateTo.isNotEmpty) 'date_to': dateTo,
          if (page > 1) 'page': page,
        },
        // Allows `?action[]=a&action[]=b` for multi-value filters.
        options: Options(listFormat: ListFormat.multiCompatible),
      );
      return _parseList(response.data);
    });
  }

  /// Sends one value as a scalar and several as an array, as the contract does.
  Object? _stringFilter(List<String>? values) {
    if (values == null || values.isEmpty) {
      return null;
    }
    final unique = values.toSet().toList(growable: false);
    return unique.length == 1 ? unique.single : unique;
  }

  PagedList<ActivityLogEntry> _parseList(Object? body) {
    try {
      final envelope = asJsonMap(body);
      if (envelope == null) {
        throw const FormatException('Activity log response is not an object.');
      }
      final data = envelope['data'];
      if (data is! List) {
        throw const FormatException('Activity log list has no data array.');
      }
      final entries = data
          .map(asJsonMap)
          .whereType<Map<String, dynamic>>()
          .map(ActivityLogEntry.fromJson)
          .toList(growable: false);
      return PagedList<ActivityLogEntry>(
        items: List<ActivityLogEntry>.unmodifiable(entries),
        meta: PageMeta.fromJson(envelope['meta'], itemCount: entries.length),
      );
    } on FormatException {
      throw const AppException(kind: AppExceptionKind.invalidResponse);
    }
  }
}
