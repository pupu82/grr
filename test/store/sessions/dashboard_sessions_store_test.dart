import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grr/api/session_api.dart';
import 'package:grr/constants/app_enums.dart';
import 'package:grr/store/sessions/dashboard_sessions_store.dart';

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

      await store.load();
      expect(store.status, DashboardSessionsStatus.success);

      store.clear();

      expect(store.status, DashboardSessionsStatus.idle);
      expect(store.sessions, isEmpty);
      expect(store.error, isNull);
      expect(store.statusFilter, isNull);
    });
  });
}
