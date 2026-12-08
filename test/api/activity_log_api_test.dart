import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/api/activity_log_api.dart';
import 'package:aaa/constants/app_enums.dart';
import 'package:aaa/utils/app_exception.dart';

import '../helpers/stub_http_adapter.dart';

ActivityLogApi _api(StubHandler handler) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/v1'))
    ..httpClientAdapter = StubHttpAdapter(handler);
  return ActivityLogApi(dio);
}

Map<String, dynamic> _entry({int id = 1}) {
  return <String, dynamic>{
    'id': id,
    'action': 'session.started',
    'actor': <String, dynamic>{'id': 'admin-uuid', 'name': 'Admin'},
    'actor_name': 'Admin',
    'subject_type': 'session',
    'subject_id': 'session-uuid',
    'context': <String, dynamic>{'source': 'api'},
    'created_at': '2026-11-23T07:30:00+00:00',
  };
}

Map<String, dynamic> _page({
  required List<Map<String, dynamic>> entries,
  int currentPage = 1,
  int lastPage = 1,
}) {
  return <String, dynamic>{
    'data': entries,
    'links': <String, dynamic>{},
    'meta': <String, dynamic>{
      'current_page': currentPage,
      'last_page': lastPage,
      'per_page': 50,
      'total': lastPage * 50,
    },
  };
}

void main() {
  group('ActivityLogApi.listActivityLogs', () {
    test(
      'requests the contract path without per_page on the first page',
      () async {
        late RequestOptions captured;
        final api = _api((options) async {
          captured = options;
          return jsonResponse(_page(entries: <Map<String, dynamic>>[_entry()]));
        });

        final result = await api.listActivityLogs();

        expect(captured.method, 'GET');
        expect(captured.uri.path, '/api/v1/activity-logs');
        expect(captured.queryParameters.containsKey('page'), isFalse);
        expect(captured.queryParameters.containsKey('per_page'), isFalse);
        expect(result.items, hasLength(1));
        expect(result.items.single.action, ActivityLogAction.sessionStarted);
        expect(result.meta.perPage, 50);
        expect(result.hasMore, isFalse);
      },
    );

    test('encodes multi-value filters as arrays and sends only page', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(
          _page(
            entries: <Map<String, dynamic>>[_entry(id: 2)],
            currentPage: 2,
            lastPage: 3,
          ),
        );
      });

      final result = await api.listActivityLogs(
        actions: const [
          ActivityLogAction.userCreated,
          ActivityLogAction.userDeleted,
        ],
        actorIds: const ['actor-1', 'actor-2'],
        subjectType: ActivityLogSubjectType.user,
        subjectIds: const ['subject-1'],
        dateFrom: '2026-11-01',
        dateTo: '2026-11-23',
        page: 2,
      );

      expect(captured.uri.queryParametersAll['action[]'], <String>[
        'user.created',
        'user.deleted',
      ]);
      expect(captured.uri.queryParametersAll['actor_id[]'], <String>[
        'actor-1',
        'actor-2',
      ]);
      expect(captured.queryParameters['subject_id'], 'subject-1');
      expect(captured.queryParameters['subject_type'], 'user');
      expect(captured.queryParameters['date_from'], '2026-11-01');
      expect(captured.queryParameters['date_to'], '2026-11-23');
      expect(captured.queryParameters['page'], 2);
      expect(result.hasMore, isTrue);
    });

    test('keeps one filter value as a scalar', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(_page(entries: const <Map<String, dynamic>>[]));
      });

      await api.listActivityLogs(
        actions: const [ActivityLogAction.userApproved],
      );

      expect(captured.queryParameters['action'], 'user.approved');
      expect(captured.uri.queryParametersAll.containsKey('action[]'), isFalse);
    });

    test('throws invalidResponse for a malformed envelope', () async {
      final api = _api((options) async {
        return jsonResponse(<String, dynamic>{'unexpected': true});
      });

      expect(
        api.listActivityLogs(),
        throwsA(
          isA<AppException>().having(
            (error) => error.kind,
            'kind',
            AppExceptionKind.invalidResponse,
          ),
        ),
      );
    });
  });
}
