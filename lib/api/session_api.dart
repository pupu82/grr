import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import '../model/model_json.dart';
import '../model/report/session_evaluation_result.dart';
import '../model/report/session_summary.dart';
import '../model/session/session_detail.dart';
import '../model/session/session_requests.dart';
import '../utils/app_exception.dart';
import '../utils/request.dart';

/// Inspection session endpoints exposed by the Laravel API.
///
/// The dashboard uses the read-only session list, the Admin force-close action
/// and the Admin/Manager evaluation endpoint. Admin session creation and detail
/// are also available here.
class SessionApi {
  SessionApi(this._dio);

  final Dio _dio;

  /// Fetches the computed evaluation of a completed session.
  ///
  /// Admin and Manager only. The backend returns `403 forbidden` for an
  /// inspector, so callers must not request it for that role.
  Future<SessionEvaluationResult> fetchEvaluation(String sessionId) {
    return mapRequestErrors(() async {
      final response = await _dio.get<Object?>(
        ApiEndpoints.sessionEvaluation(sessionId),
      );
      return _parseEvaluation(response.data);
    });
  }

  /// Lists all sessions for Admin/Manager, or the current user's sessions for Inspector.
  ///
  /// Supports optional filters: `status`, `team_id`, `part_type_id`.
  Future<List<SessionSummary>> listSessions({String? status}) {
    return mapRequestErrors(() async {
      final query = <String, dynamic>{};
      if (status != null && status.isNotEmpty) {
        query['status'] = status;
      }
      final response = await _dio.get<Object?>(
        ApiEndpoints.sessions(),
        queryParameters: query,
      );
      return _parseSessionList(response.data);
    });
  }

  /// Force-closes an in-progress session. Admin only.
  Future<void> closeSession(String sessionId) {
    return mapRequestErrors(() async {
      await _dio.post<Object?>(ApiEndpoints.sessionClose(sessionId));
    });
  }

  /// Creates a new inspection session in the draft state. Admin only.
  Future<SessionDetail> createSession(CreateSessionRequest request) {
    return mapRequestErrors(() async {
      final response = await _dio.post<Object?>(
        ApiEndpoints.sessions(),
        data: request.toJson(),
      );
      return _parseSessionDetail(response.data);
    });
  }

  /// Loads the full detail of one session, including its samples and
  /// participants. Admin and Manager can read any session; Inspector is
  /// limited to their own sessions.
  Future<SessionDetail> fetchSession(String sessionId) {
    return mapRequestErrors(() async {
      final response = await _dio.get<Object?>(ApiEndpoints.session(sessionId));
      return _parseSessionDetail(response.data);
    });
  }

  /// Starts a draft session. Admin only. Returns the updated session.
  Future<SessionDetail> startSession(String sessionId) {
    return mapRequestErrors(() async {
      final response = await _dio.post<Object?>(
        '/sessions/${Uri.encodeComponent(sessionId)}/start',
      );
      return _parseSessionDetail(response.data);
    });
  }

  /// Deletes a draft session. Admin only. Returns the updated list or
  /// confirmation.
  Future<void> deleteSession(String sessionId) {
    return mapRequestErrors(() async {
      await _dio.delete<Object?>(ApiEndpoints.session(sessionId));
    });
  }

  SessionEvaluationResult _parseEvaluation(Object? body) {
    try {
      return SessionEvaluationResult.fromResponse(body);
    } on FormatException {
      throw const AppException(kind: AppExceptionKind.invalidResponse);
    }
  }

  List<SessionSummary> _parseSessionList(Object? body) {
    try {
      if (body is! Map) {
        throw const FormatException(
          'Session list response is not a JSON object.',
        );
      }
      final data = body['data'];
      if (data is! List) {
        throw const FormatException('Session list has no data array.');
      }
      return data
          .whereType<Map<String, dynamic>>()
          .map(SessionSummary.fromJson)
          .toList(growable: false);
    } on FormatException {
      throw const AppException(kind: AppExceptionKind.invalidResponse);
    }
  }

  SessionDetail _parseSessionDetail(Object? body) {
    try {
      final json = asJsonMap(body);
      if (json == null) {
        throw const FormatException(
          'Session detail response is not an object.',
        );
      }
      return SessionDetail.fromJson(json);
    } on FormatException {
      throw const AppException(kind: AppExceptionKind.invalidResponse);
    }
  }
}
