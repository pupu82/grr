import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grr/api/user_api.dart';
import 'package:grr/constants/app_enums.dart';
import 'package:grr/model/user/user.dart';
import 'package:grr/store/users/users_store.dart';
import 'package:grr/utils/app_exception.dart';

import '../../helpers/stub_http_adapter.dart';

UsersStore _store(StubHandler handler) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/v1'))
    ..httpClientAdapter = StubHttpAdapter(handler);
  return UsersStore(api: UserApi(dio));
}

Map<String, dynamic> _userJson(String uuid, {int teamId = 3}) {
  return <String, dynamic>{
    'id': uuid,
    'employee_code': 'EMP-$uuid',
    'name': 'Inspector $uuid',
    'role': 'inspector',
    'status': 'active',
    'team': <String, dynamic>{'id': teamId, 'name': 'Line 1'},
  };
}

Map<String, dynamic> _page({
  required int page,
  required int lastPage,
  required List<Map<String, dynamic>> users,
}) {
  return <String, dynamic>{
    'data': users,
    'meta': <String, dynamic>{
      'current_page': page,
      'last_page': lastPage,
      'per_page': 20,
      'total': lastPage * 20,
    },
  };
}

void main() {
  group('UsersStore.ensureInspectorsLoaded', () {
    test('loads every page of active inspectors', () async {
      final requests = <RequestOptions>[];
      final store = _store((options) async {
        requests.add(options);
        final page = options.queryParameters['page'] as int? ?? 1;
        return jsonResponse(
          _page(
            page: page,
            lastPage: 2,
            users: <Map<String, dynamic>>[_userJson('uuid-$page')],
          ),
        );
      });

      final inspectors = await store.ensureInspectorsLoaded();

      expect(inspectors.map((inspector) => inspector.uuid), <String>[
        'uuid-1',
        'uuid-2',
      ]);
      expect(requests, hasLength(2));
      expect(requests.first.queryParameters['status'], 'active');
      expect(requests.first.queryParameters['role'], 'inspector');
      expect(requests.first.queryParameters.containsKey('page'), isFalse);
      expect(requests.last.queryParameters['page'], 2);
    });

    test('does not change the user-management list state', () async {
      final store = _store((options) async {
        return jsonResponse(
          _page(
            page: 1,
            lastPage: 1,
            users: <Map<String, dynamic>>[_userJson('uuid-1')],
          ),
        );
      });

      await store.ensureInspectorsLoaded();

      expect(store.status, UsersStatus.idle);
      expect(store.users, isEmpty);
      expect(store.pageMeta, isNull);
      expect(store.activeInspectors, hasLength(1));
    });

    test('caches the result and shares the in-flight request', () async {
      final requests = <RequestOptions>[];
      final store = _store((options) async {
        requests.add(options);
        return jsonResponse(
          _page(
            page: 1,
            lastPage: 1,
            users: <Map<String, dynamic>>[_userJson('uuid-1')],
          ),
        );
      });

      final first = store.ensureInspectorsLoaded();
      final second = store.ensureInspectorsLoaded();
      final results = await Future.wait(<Future<List<User>>>[first, second]);

      expect(requests, hasLength(1));
      expect(results.first, hasLength(1));
      expect(results.last, hasLength(1));

      await store.ensureInspectorsLoaded();
      expect(requests, hasLength(1));
    });

    test('rethrows a failure and retries on the next call', () async {
      var attempts = 0;
      final store = _store((options) async {
        attempts++;
        if (attempts == 1) {
          return jsonResponse(<String, dynamic>{
            'message': 'This action is unauthorized.',
            'code': 'forbidden',
          }, statusCode: 403);
        }
        return jsonResponse(
          _page(
            page: 1,
            lastPage: 1,
            users: <Map<String, dynamic>>[_userJson('uuid-1')],
          ),
        );
      });

      await expectLater(
        store.ensureInspectorsLoaded(),
        throwsA(
          isA<AppException>().having(
            (error) => error.code,
            'code',
            ErrorCode.forbidden,
          ),
        ),
      );
      expect(store.activeInspectors, isEmpty);

      final inspectors = await store.ensureInspectorsLoaded();

      expect(inspectors, hasLength(1));
      expect(attempts, 2);
    });

    test('a user mutation invalidates the cached inspectors', () async {
      final store = _store((options) async {
        if (options.path.endsWith('/deactivate')) {
          return jsonResponse(<String, dynamic>{});
        }
        return jsonResponse(
          _page(
            page: 1,
            lastPage: 1,
            users: <Map<String, dynamic>>[_userJson('uuid-1')],
          ),
        );
      });

      await store.ensureInspectorsLoaded();
      expect(store.activeInspectors, hasLength(1));

      await store.deactivateUser('uuid-1');

      expect(store.activeInspectors, isEmpty);

      await store.ensureInspectorsLoaded();
      expect(store.activeInspectors, hasLength(1));
    });

    test('clear resets the cached inspectors', () async {
      final requests = <RequestOptions>[];
      final store = _store((options) async {
        requests.add(options);
        return jsonResponse(
          _page(
            page: 1,
            lastPage: 1,
            users: <Map<String, dynamic>>[_userJson('uuid-1')],
          ),
        );
      });

      await store.ensureInspectorsLoaded();
      store.clear();

      expect(store.activeInspectors, isEmpty);

      await store.ensureInspectorsLoaded();
      expect(requests, hasLength(2));
    });
  });
}
