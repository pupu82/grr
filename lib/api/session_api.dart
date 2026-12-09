import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import '../model/model_json.dart';
import '../model/pagination.dart';
import '../model/report/session_evaluation_result.dart';
import '../model/report/session_results.dart';
import '../model/report/session_summary.dart';
import '../model/session/inspection_progress.dart';
import '../model/session/session_detail.dart';
import '../model/session/session_requests.dart';
import '../utils/app_exception.dart';
import '../utils/request.dart';

/// Inspection session endpoints exposed by the Laravel API.
///
/// The dashboard uses the read-only session list, the Admin force-close action,
/// the Admin/Manager evaluation endpoint and the stored results. Admin session
/// creation and detail, plus the Inspector run flow, are also available here.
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
  /// Supports optional filters: `status`, `team_id`, `part_type_id`, `part_type_ids`.
  Future<PagedList<SessionSummary>> listSessions({
    String? status,
    int? teamId,
    int? partTypeId,
    List<int>? partTypeIds,
    int? page,
  }) {
    return mapRequestErrors(() async {
      final query = <String, dynamic>{};
      if (status != null && status.isNotEmpty) {
        query['status'] = status;
      }
      if (teamId != null) {
        query['team_id'] = teamId;
      }
      if (partTypeId != null) {
        query['part_type_id'] = partTypeId;
      }
      if (partTypeIds != null && partTypeIds.isNotEmpty) {
        query['part_type_ids'] = partTypeIds;
      }
      if (page != null) {
        query['page'] = page;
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

  /// Loads the stored outcomes of one session, grouped by participant.
  ///
  /// Admin and Manager receive every participant; an inspector receives only
  /// their own row, so the same call is safe for all three roles.
  Future<SessionResults> fetchResults(String sessionId) {
    return mapRequestErrors(() async {
      final response = await _dio.get<Object?>(
        ApiEndpoints.sessionResults(sessionId),
      );
      return _parseResults(response.data);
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

  /// Edits a draft session. Admin only.
  ///
  /// The contract does not document a response body for this action, so the
  /// caller reloads the session through `GET /sessions/{session}` instead of
  /// parsing an undocumented shape.
  Future<void> updateSession(String sessionId, UpdateSessionRequest request) {
    return mapRequestErrors(() async {
      await _dio.patch<Object?>(
        ApiEndpoints.session(sessionId),
        data: request.toJson(),
      );
    });
  }

  /// Starts a draft session. Admin only.
  ///
  /// The contract does not document a response body for this endpoint, so the
  /// caller reloads the session through `GET /sessions/{session}` instead of
  /// parsing an undocumented shape.
  Future<void> startSession(String sessionId) {
    return mapRequestErrors(() async {
      await _dio.post<Object?>(ApiEndpoints.sessionStart(sessionId));
    });
  }

  /// Starts the signed-in inspector's run and returns the first sample.
  ///
  /// Repeating the call is harmless: the backend returns the current progress
  /// without creating a second run.
  Future<InspectionProgress> startRun(String sessionId) {
    return mapRequestErrors(() async {
      final response = await _dio.post<Object?>(
        ApiEndpoints.sessionStartRun(sessionId),
      );
      return _parseProgress(response.data);
    });
  }

  /// Returns the next sample the signed-in inspector must answer.
  ///
  /// `current_sample` is `null` when the inspector finished or the session no
  /// longer accepts answers.
  Future<InspectionProgress> fetchCurrentSample(String sessionId) {
    return mapRequestErrors(() async {
      final response = await _dio.get<Object?>(
        ApiEndpoints.sessionCurrentSample(sessionId),
      );
      return _parseProgress(response.data);
    });
  }

  /// Submits one outcome for the current sample.
  ///
  /// Repeating an identical payload for an already accepted sample returns the
  /// stored row instead of creating a second one, so a failed request can be
  /// retried safely.
  Future<InspectionProgress> submitResult(
    String sessionId,
    SubmitResultRequest request,
  ) {
    return mapRequestErrors(() async {
      final response = await _dio.post<Object?>(
        ApiEndpoints.sessionResults(sessionId),
        data: request.toJson(),
      );
      return _parseProgress(response.data);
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

  SessionResults _parseResults(Object? body) {
    try {
      return SessionResults.fromResponse(body);
    } on FormatException {
      throw const AppException(kind: AppExceptionKind.invalidResponse);
    }
  }

  InspectionProgress _parseProgress(Object? body) {
    try {
      return InspectionProgress.fromResponse(body);
    } on FormatException {
      throw const AppException(kind: AppExceptionKind.invalidResponse);
    }
  }

  PagedList<SessionSummary> _parseSessionList(Object? body) {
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
      final items = data
          .whereType<Map<String, dynamic>>()
          .map(SessionSummary.fromJson)
          .toList(growable: false);
      final meta = PageMeta.fromJson(body['meta'], itemCount: items.length);
      return PagedList<SessionSummary>(items: items, meta: meta);
    } on FormatException {
      throw const AppException(kind: AppExceptionKind.invalidResponse);
    }
  }

  SessionDetail _parseSessionDetail(Object? body) {
    try {
      final envelope = asJsonMap(body);
      if (envelope == null) {
        throw const FormatException(
          'Session detail response is not an object.',
        );
      }
      // Single models are wrapped in `data` by the contract. The fallback keeps
      // older payloads readable.
      final json = asJsonMap(envelope['data']) ?? envelope;
      return SessionDetail.fromJson(json);
    } on FormatException {
      throw const AppException(kind: AppExceptionKind.invalidResponse);
    }
  }
}
