import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grr/api/activity_log_api.dart';
import 'package:grr/constants/app_enums.dart';
import 'package:grr/store/activity_log/activity_logs_store.dart';

import '../../helpers/stub_http_adapter.dart';

ActivityLogsStore _store(StubHandler handler) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/v1'))
    ..httpClientAdapter = StubHttpAdapter(handler);
  return ActivityLogsStore(api: ActivityLogApi(dio));
}

Map<String, dynamic> _entry(int id) {
  return <String, dynamic>{
    'id': id,
    'action': 'user.created',
    'actor': null,
    'actor_name': 'System',
    'subject_type': 'user',
    'subject_id': 'user-$id',
    'context': <String, dynamic>{},
    'created_at': '2026-11-23T07:30:00+00:00',
  };
}

Map<String, dynamic> _page({
  required int page,
  required int lastPage,
  required List<Map<String, dynamic>> entries,
}) {
  return <String, dynamic>{
    'data': entries,
    'links': <String, dynamic>{},
    'meta': <String, dynamic>{
      'current_page': page,
      'last_page': lastPage,
      'per_page': 50,
      'total': lastPage * 50,
    },
  };
}

void main() {
  group('ActivityLogsStore', () {
    test('ensureLoaded loads page one without filters', () async {
      final requests = <RequestOptions>[];
      final store = _store((options) async {
        requests.add(options);
        return jsonResponse(
          _page(
            page: 1,
            lastPage: 1,
            entries: <Map<String, dynamic>>[_entry(1)],
          ),
        );
      });

      await store.ensureLoaded();

      expect(store.status, ActivityLogsStatus.success);
      expect(store.entries, hasLength(1));
      expect(store.totalCount, 50);
      expect(store.hasMore, isFalse);
      expect(requests, hasLength(1));
      expect(requests.single.queryParameters.containsKey('page'), isFalse);
      expect(requests.single.queryParameters.containsKey('action'), isFalse);
    });

    test('updates filters and reloads page one', () async {
      final requests = <RequestOptions>[];
      final store = _store((options) async {
        requests.add(options);
        return jsonResponse(
          _page(page: 1, lastPage: 1, entries: const <Map<String, dynamic>>[]),
        );
      });

      await store.setFilters(
        actions: const [ActivityLogAction.userCreated],
        actorIds: const ['admin-uuid'],
        subjectType: ActivityLogSubjectType.user,
        subjectIds: const ['user-uuid'],
        dateFrom: '2026-11-01',
        dateTo: '2026-11-23',
      );

      expect(store.status, ActivityLogsStatus.success);
      expect(store.activeFilterCount, 6);
      expect(store.actions, <ActivityLogAction>[ActivityLogAction.userCreated]);
      expect(store.actorIds, <String>['admin-uuid']);
      expect(store.subjectType, ActivityLogSubjectType.user);
      expect(store.dateFrom, '2026-11-01');
      expect(store.dateTo, '2026-11-23');
      expect(requests.single.queryParameters['action'], 'user.created');
      expect(requests.single.queryParameters['subject_type'], 'user');
    });

    test('loadMore appends the next page with the same filters', () async {
      final requests = <RequestOptions>[];
      final store = _store((options) async {
        requests.add(options);
        final page = options.queryParameters['page'] as int? ?? 1;
        return jsonResponse(
          _page(
            page: page,
            lastPage: 2,
            entries: <Map<String, dynamic>>[_entry(page)],
          ),
        );
      });
      await store.setFilters(actions: const [ActivityLogAction.sessionClosed]);

      await store.loadMore();

      expect(store.entries.map((entry) => entry.id), <int>[1, 2]);
      expect(store.pageMeta?.currentPage, 2);
      expect(store.hasMore, isFalse);
      expect(requests.last.queryParameters['page'], 2);
      expect(requests.last.queryParameters['action'], 'session.closed');
    });

    test('failed load keeps an explicit error state', () async {
      final store = _store((options) async {
        return jsonResponse(<String, dynamic>{
          'message': 'Forbidden',
        }, statusCode: 403);
      });

      await store.ensureLoaded();

      expect(store.status, ActivityLogsStatus.error);
      expect(store.error, isNotNull);
      expect(store.entries, isEmpty);
    });

    test('clear resets entries and filters', () async {
      final store = _store((options) async {
        return jsonResponse(
          _page(
            page: 1,
            lastPage: 1,
            entries: <Map<String, dynamic>>[_entry(1)],
          ),
        );
      });
      await store.setFilters(actions: const [ActivityLogAction.userDeleted]);

      store.clear();

      expect(store.status, ActivityLogsStatus.idle);
      expect(store.entries, isEmpty);
      expect(store.pageMeta, isNull);
      expect(store.activeFilterCount, 0);
      expect(store.error, isNull);
    });
  });
}
