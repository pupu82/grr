import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/api/session_api.dart';
import 'package:aaa/constants/app_enums.dart';
import 'package:aaa/store/sessions/dashboard_sessions_store.dart';

import '../../helpers/stub_http_adapter.dart';

DashboardSessionsStore _store(StubHandler handler) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/v1'))
    ..httpClientAdapter = StubHttpAdapter(handler);
  return DashboardSessionsStore(api: SessionApi(dio));
}

void main() {
  group('DashboardSessionsStore', () {
    test('loads and parses the session list', () async {
      final store = _store((options) async {
        return jsonResponse(<String, dynamic>{
          'data': <Object?>[
            <String, dynamic>{
              'id': '6c1f0f7e-0000-0000-0000-000000000001',
              'token': 'SES-2026-0001',
              'status': 'in_progress',
              'session_date': '2026-11-12',
              'samples_count': 20,
              'participants_count': 3,
            },
            <String, dynamic>{
              'id': '6c1f0f7e-0000-0000-0000-000000000002',
              'status': 'unexpected',
            },
          ],
        });
      });

      expect(store.status, DashboardSessionsStatus.idle);

      await store.load();

      expect(store.status, DashboardSessionsStatus.success);
      expect(store.error, isNull);
      expect(store.sessions, hasLength(2));
      expect(store.sessions.first.status, SessionStatus.inProgress);
      expect(store.sessions.first.samplesCount, 20);
      // Unknown backend values must not crash the app.
      expect(store.sessions.last.status, isNull);
    });

    test('passes all filters to the API and exposes them as state', () async {
      final requests = <RequestOptions>[];
      final store = _store((options) async {
        requests.add(options);
        return jsonResponse(<String, dynamic>{'data': <Object?>[]});
      });

      await store.load(status: 'draft', teamId: 4, partTypeId: 9);

      expect(store.statusFilter, 'draft');
      expect(store.teamIdFilter, 4);
      expect(store.partTypeIdsFilter, [9]);
      expect(requests.single.queryParameters, <String, dynamic>{
        'status': 'draft',
        'team_id': 4,
        'part_type_id': 9,
      });
    });

    test('refreshes with every active filter', () async {
      final requests = <RequestOptions>[];
      final store = _store((options) async {
        requests.add(options);
        return jsonResponse(<String, dynamic>{'data': <Object?>[]});
      });

      await store.load(status: 'in_progress', teamId: 2, partTypeId: 5);
      requests.clear();

      await store.refresh();

      expect(requests, hasLength(1));
      expect(requests.single.queryParameters, <String, dynamic>{
        'status': 'in_progress',
        'team_id': 2,
        'part_type_id': 5,
      });
    });

    test('ignores duplicate loads but accepts a changed filter', () async {
      final firstResponse = Completer<ResponseBody>();
      final requests = <RequestOptions>[];
      final store = _store((options) {
        requests.add(options);
        if (requests.length == 1) {
          return firstResponse.future;
        }
        return Future<ResponseBody>.value(
          jsonResponse(<String, dynamic>{'data': <Object?>[]}),
        );
      });

      final firstLoad = store.load(status: 'draft', teamId: 1, partTypeId: 2);
      final duplicateLoad = store.load(
        status: 'draft',
        teamId: 1,
        partTypeId: 2,
      );
      final changedLoad = store.load(status: 'draft', teamId: 3, partTypeId: 2);

      firstResponse.complete(
        jsonResponse(<String, dynamic>{'data': <Object?>[]}),
      );
      await Future.wait(<Future<void>>[firstLoad, duplicateLoad, changedLoad]);

      // The identical load was skipped; only the first and the changed filter
      // reached the API.
      expect(requests, hasLength(2));
      expect(requests.last.queryParameters['team_id'], 3);
      expect(store.teamIdFilter, 3);
      expect(store.partTypeIdsFilter, [2]);
    });

    test('keeps the filters when reloading after a force close', () async {
      final requests = <RequestOptions>[];
      final store = _store((options) async {
        requests.add(options);
        if (options.path.endsWith('/close')) {
          return jsonResponse(<String, dynamic>{'message': 'Session closed.'});
        }
        return jsonResponse(<String, dynamic>{'data': <Object?>[]});
      });

      await store.load(status: 'draft', teamId: 6, partTypeId: 7);
      requests.clear();

      await store.closeSession('uuid');

      expect(requests.last.queryParameters, <String, dynamic>{
        'status': 'draft',
        'team_id': 6,
        'part_type_id': 7,
      });
    });

    test('keeps an error state when the list request fails', () async {
      final store = _store((options) async {
        return jsonResponse(<String, dynamic>{
          'message': 'This action is unauthorized.',
          'code': 'forbidden',
        }, statusCode: 403);
      });

      await store.load();

      expect(store.status, DashboardSessionsStatus.error);
      expect(store.error!.code, ErrorCode.forbidden);
      expect(store.sessions, isEmpty);
    });

    test('force-closes a session and reloads the list', () async {
      final requests = <RequestOptions>[];
      final store = _store((options) async {
        requests.add(options);
        if (options.path.endsWith('/close')) {
          return jsonResponse(<String, dynamic>{'message': 'Session closed.'});
        }
        return jsonResponse(<String, dynamic>{'data': <Object?>[]});
      });

      await store.load();
      requests.clear();

      await store.closeSession('6c1f0f7e-0000-0000-0000-000000000001');

      expect(requests, hasLength(2));
      expect(requests.first.method, 'POST');
      expect(
        requests.first.path,
        '/sessions/6c1f0f7e-0000-0000-0000-000000000001/close',
      );
      expect(requests.last.method, 'GET');
      expect(store.status, DashboardSessionsStatus.success);
      expect(store.isClosing('6c1f0f7e-0000-0000-0000-000000000001'), isFalse);
    });

    test('exposes the closing state while the request is running', () async {
      final closeResponse = Completer<ResponseBody>();
      final store = _store((options) {
        if (options.path.endsWith('/close')) {
          return closeResponse.future;
        }
        return Future<ResponseBody>.value(
          jsonResponse(<String, dynamic>{'data': <Object?>[]}),
        );
      });

      await store.load();

      final future = store.closeSession('uuid');
      expect(store.isClosing('uuid'), isTrue);

      closeResponse.complete(
        jsonResponse(<String, dynamic>{'message': 'Session closed.'}),
      );
      await future;

      expect(store.isClosing('uuid'), isFalse);
    });

    test('clears the list and the error state', () async {
      final store = _store((options) async {
        return jsonResponse(<String, dynamic>{'data': <Object?>[]});
      });

      await store.load(status: 'draft', teamId: 4, partTypeId: 9);
      expect(store.status, DashboardSessionsStatus.success);

      store.clear();

      expect(store.status, DashboardSessionsStatus.idle);
      expect(store.sessions, isEmpty);
      expect(store.error, isNull);
      expect(store.statusFilter, isNull);
      expect(store.teamIdFilter, isNull);
      expect(store.partTypeIdsFilter, isEmpty);
    });
  });
}
