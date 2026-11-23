import 'package:dio/dio.dart';
import 'package:grr/api/session_api.dart';
import 'package:grr/model/report/session_evaluation_result.dart';
import 'package:grr/model/report/session_summary.dart';
import 'package:grr/utils/app_exception.dart';

/// [SessionApi] substitute for widget tests.
///
/// Widget tests run inside a fake async zone, so a real Dio request never
/// completes without `runAsync`. Returning typed values directly keeps the
/// tests deterministic and fast.
class FakeSessionApi extends SessionApi {
  FakeSessionApi({
    this.sessions = const <SessionSummary>[],
    this.evaluation,
    this.listError,
  }) : super(Dio());

  List<SessionSummary> sessions;
  SessionEvaluationResult? evaluation;
  AppException? listError;

  final List<String?> listStatusFilters = <String?>[];
  final List<int?> listTeamIdFilters = <int?>[];
  final List<int?> listPartTypeIdFilters = <int?>[];
  final List<String> closedSessionIds = <String>[];
  final List<String> evaluationSessionIds = <String>[];

  @override
  Future<List<SessionSummary>> listSessions({
    String? status,
    int? teamId,
    int? partTypeId,
  }) async {
    listStatusFilters.add(status);
    listTeamIdFilters.add(teamId);
    listPartTypeIdFilters.add(partTypeId);
    if (listError != null) {
      throw listError!;
    }
    return sessions;
  }

  @override
  Future<void> closeSession(String sessionId) async {
    closedSessionIds.add(sessionId);
  }

  @override
  Future<SessionEvaluationResult> fetchEvaluation(String sessionId) async {
    evaluationSessionIds.add(sessionId);
    final result = evaluation;
    if (result == null) {
      throw const AppException(kind: AppExceptionKind.invalidResponse);
    }
    return result;
  }
}
