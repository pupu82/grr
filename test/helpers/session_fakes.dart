import 'package:dio/dio.dart';
import 'package:aaa/api/session_api.dart';
import 'package:aaa/model/pagination.dart';
import 'package:aaa/model/report/session_evaluation_result.dart';
import 'package:aaa/model/report/session_summary.dart';
import 'package:aaa/utils/app_exception.dart';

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
  final List<List<int>?> listPartTypeIdsFilters = <List<int>?>[];
  final List<int?> listPageParams = <int?>[];
  final List<String> closedSessionIds = <String>[];
  final List<String> evaluationSessionIds = <String>[];

  @override
  Future<PagedList<SessionSummary>> listSessions({
    String? status,
    int? teamId,
    int? partTypeId,
    List<int>? partTypeIds,
    int? page,
  }) async {
    listStatusFilters.add(status);
    listTeamIdFilters.add(teamId);
    listPartTypeIdFilters.add(partTypeId);
    listPartTypeIdsFilters.add(partTypeIds);
    listPageParams.add(page);
    if (listError != null) {
      throw listError!;
    }
    return PagedList(
      items: sessions,
      meta: PageMeta(
        currentPage: page ?? 1,
        lastPage: 1,
        perPage: sessions.length,
        total: sessions.length,
      ),
    );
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
