import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/api/session_api.dart';
import 'package:aaa/constants/app_enums.dart';
import 'package:aaa/model/report/session_results.dart';
import 'package:aaa/store/sessions/session_results_store.dart';
import 'package:aaa/utils/app_exception.dart';

class _FakeSessionApi extends SessionApi {
  _FakeSessionApi({this.result, this.error}) : super(Dio());

  SessionResults? result;
  AppException? error;
  final List<String> requestedSessionIds = <String>[];

  @override
  Future<SessionResults> fetchResults(String sessionId) async {
    requestedSessionIds.add(sessionId);
    if (error != null) {
      throw error!;
    }
    return result!;
  }
}

void main() {
  group('SessionResultsStore', () {
    test('loads results and exposes them', () async {
      final api = _FakeSessionApi(
        result: const SessionResults(
          participants: <SessionResultsParticipant>[
            SessionResultsParticipant(id: 7),
          ],
        ),
      );
      final store = SessionResultsStore(api: api);

      await store.load('uuid-session');

      expect(api.requestedSessionIds, <String>['uuid-session']);
      expect(store.status, SessionResultsStatus.success);
      expect(store.results?.participants, hasLength(1));
      expect(store.sessionId, 'uuid-session');
      expect(store.error, isNull);
    });

    test('keeps the backend error and retries on demand', () async {
      final api = _FakeSessionApi(
        error: const AppException(
          kind: AppExceptionKind.forbidden,
          code: ErrorCode.forbidden,
        ),
      );
      final store = SessionResultsStore(api: api);

      await store.load('uuid-session');

      expect(store.status, SessionResultsStatus.error);
      expect(store.error?.code, ErrorCode.forbidden);
      expect(store.results, isNull);

      api
        ..error = null
        ..result = const SessionResults();
      await store.load('uuid-session');

      expect(store.status, SessionResultsStatus.success);
      expect(api.requestedSessionIds, hasLength(2));
    });

    test('ignores a duplicate load for the session already loading', () async {
      final api = _FakeSessionApi(result: const SessionResults());
      final store = SessionResultsStore(api: api);

      final first = store.load('uuid-session');
      final second = store.load('uuid-session');
      await Future.wait<void>(<Future<void>>[first, second]);

      expect(api.requestedSessionIds, <String>['uuid-session']);
    });

    test('clear resets the loaded state', () async {
      final api = _FakeSessionApi(result: const SessionResults());
      final store = SessionResultsStore(api: api);
      await store.load('uuid-session');

      store.clear();

      expect(store.status, SessionResultsStatus.idle);
      expect(store.results, isNull);
      expect(store.sessionId, isNull);
    });
  });
}
