import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grr/api/session_api.dart';
import 'package:grr/constants/app_enums.dart';
import 'package:grr/model/session/session_requests.dart';
import 'package:grr/store/sessions/session_detail_store.dart';
import 'package:grr/utils/app_exception.dart';

import '../../helpers/stub_http_adapter.dart';

SessionDetailStore _store(StubHandler handler) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/v1'))
    ..httpClientAdapter = StubHttpAdapter(handler);
  return SessionDetailStore(api: SessionApi(dio));
}

const String _sessionId = '6c1f0f7e-0000-0000-0000-000000000001';

Map<String, dynamic> _detailJson({
  String status = 'draft',
  int responseTimeLimitMs = 90000,
}) {
  return <String, dynamic>{
    'id': _sessionId,
    'token': 'SES-2026-0001',
    'team': <String, dynamic>{'id': 3, 'name': 'Line 1', 'plant_id': 1},
    'part_type': <String, dynamic>{'id': 2, 'name': 'Upper'},
    'session_date': '2026-11-12',
    'status': status,
    'response_time_limit_ms': responseTimeLimitMs,
    'samples_count': 1,
    'participants_count': 1,
    'session_samples': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 41,
        'sample_id': 5,
        'code': 'SMP-0001',
        'position': 1,
        'answer_key': 'defect',
      },
    ],
    'participants': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 7,
        'user': <String, dynamic>{
          'id': '0f1c7c1e-0000-0000-0000-000000000001',
          'employee_code': 'EMP-1000',
          'name': 'Siti Inspector',
        },
        'started_at': null,
        'completed_at': null,
        'results_count': 0,
        'is_complete': false,
      },
    ],
  };
}

void main() {
  group('SessionDetailStore', () {
    test('loads the session detail', () async {
      final store = _store((options) async => jsonResponse(_detailJson()));

      expect(store.status, SessionDetailStatus.idle);

      await store.loadSession(_sessionId);

      expect(store.status, SessionDetailStatus.success);
      expect(store.error, isNull);
      expect(store.session!.token, 'SES-2026-0001');
      expect(store.session!.status, SessionStatus.draft);
      expect(store.session!.sessionSamples.single.answerKey, Verdict.defect);
      expect(store.session!.participants.single.isComplete, isFalse);
    });

    test('keeps an error state when the detail request fails', () async {
      final store = _store((options) async {
        return jsonResponse(<String, dynamic>{
          'message': 'This action is unauthorized.',
          'code': 'forbidden',
        }, statusCode: 403);
      });

      await store.loadSession(_sessionId);

      expect(store.status, SessionDetailStatus.error);
      expect(store.error!.code, ErrorCode.forbidden);
      expect(store.session, isNull);
    });

    test(
      'starts a draft session and reloads the authoritative detail',
      () async {
        final requests = <RequestOptions>[];
        final store = _store((options) async {
          requests.add(options);
          if (options.path.endsWith('/start')) {
            return jsonResponse(<String, dynamic>{
              'message': 'Session started.',
            });
          }
          return jsonResponse(_detailJson(status: 'in_progress'));
        });

        await store.startSession(_sessionId);

        expect(requests, hasLength(2));
        expect(requests.first.method, 'POST');
        expect(requests.first.path, '/sessions/$_sessionId/start');
        expect(requests.last.method, 'GET');
        expect(requests.last.path, '/sessions/$_sessionId');
        expect(store.status, SessionDetailStatus.success);
        expect(store.session!.status, SessionStatus.inProgress);
        expect(store.isStarting, isFalse);
      },
    );

    test('rethrows a rejected start and does not reload', () async {
      final requests = <RequestOptions>[];
      final store = _store((options) async {
        requests.add(options);
        return jsonResponse(<String, dynamic>{
          'message': 'The session status is invalid.',
          'code': 'validation_failed',
        }, statusCode: 422);
      });

      await expectLater(
        store.startSession(_sessionId),
        throwsA(
          isA<AppException>().having(
            (error) => error.code,
            'code',
            ErrorCode.validationFailed,
          ),
        ),
      );

      expect(requests, hasLength(1));
      expect(store.isStarting, isFalse);
    });

    test('exposes the starting state while the request is running', () async {
      final startResponse = Completer<ResponseBody>();
      final store = _store((options) {
        if (options.path.endsWith('/start')) {
          return startResponse.future;
        }
        return Future<ResponseBody>.value(
          jsonResponse(_detailJson(status: 'in_progress')),
        );
      });

      final future = store.startSession(_sessionId);
      expect(store.isStarting, isTrue);

      startResponse.complete(
        jsonResponse(<String, dynamic>{'message': 'Session started.'}),
      );
      await future;

      expect(store.isStarting, isFalse);
    });

    test('updates a draft and reloads the authoritative detail', () async {
      final requests = <RequestOptions>[];
      final store = _store((options) async {
        requests.add(options);
        if (options.method == 'PATCH') {
          return jsonResponse(<String, dynamic>{'message': 'Session updated.'});
        }
        return jsonResponse(_detailJson(responseTimeLimitMs: 120000));
      });

      await store.updateSession(
        _sessionId,
        const UpdateSessionRequest(
          sessionDate: '2026-11-13',
          responseTimeLimitMs: 120000,
          sampleIds: <int>[5],
          participantIds: <String>['0f1c7c1e-0000-0000-0000-000000000001'],
        ),
      );

      expect(requests, hasLength(2));
      expect(requests.first.method, 'PATCH');
      expect(requests.first.path, '/sessions/$_sessionId');
      expect(requests.last.method, 'GET');
      expect(requests.last.path, '/sessions/$_sessionId');
      expect(store.status, SessionDetailStatus.success);
      expect(store.session!.responseTimeLimitMs, 120000);
      expect(store.isUpdating, isFalse);
    });

    test('rethrows a rejected update and does not reload', () async {
      final requests = <RequestOptions>[];
      final store = _store((options) async {
        requests.add(options);
        return jsonResponse(<String, dynamic>{
          'message': 'Only a draft can be updated.',
          'code': 'validation_failed',
        }, statusCode: 422);
      });

      await expectLater(
        store.updateSession(
          _sessionId,
          const UpdateSessionRequest(sessionDate: '2026-11-13'),
        ),
        throwsA(
          isA<AppException>().having(
            (error) => error.code,
            'code',
            ErrorCode.validationFailed,
          ),
        ),
      );

      expect(requests, hasLength(1));
      expect(requests.single.method, 'PATCH');
      expect(store.isUpdating, isFalse);
    });

    test('exposes the updating state while the request is running', () async {
      final updateResponse = Completer<ResponseBody>();
      final store = _store((options) {
        if (options.method == 'PATCH') {
          return updateResponse.future;
        }
        return Future<ResponseBody>.value(jsonResponse(_detailJson()));
      });

      final future = store.updateSession(
        _sessionId,
        const UpdateSessionRequest(sessionDate: '2026-11-13'),
      );
      expect(store.isUpdating, isTrue);

      updateResponse.complete(
        jsonResponse(<String, dynamic>{'message': 'Session updated.'}),
      );
      await future;

      expect(store.isUpdating, isFalse);
    });

    test('force-closes an in-progress session and reloads it', () async {
      final requests = <RequestOptions>[];
      final store = _store((options) async {
        requests.add(options);
        if (options.path.endsWith('/close')) {
          return jsonResponse(<String, dynamic>{'message': 'Session closed.'});
        }
        return jsonResponse(_detailJson(status: 'completed'));
      });

      await store.closeSession(_sessionId);

      expect(requests, hasLength(2));
      expect(requests.first.method, 'POST');
      expect(requests.first.path, '/sessions/$_sessionId/close');
      expect(requests.last.method, 'GET');
      expect(store.status, SessionDetailStatus.success);
      expect(store.session!.status, SessionStatus.completed);
      expect(store.isClosing, isFalse);
    });

    test('deletes a draft session and clears the loaded detail', () async {
      final store = _store((options) async {
        if (options.method == 'DELETE') {
          return jsonResponse(<String, dynamic>{}, statusCode: 204);
        }
        return jsonResponse(_detailJson());
      });

      await store.loadSession(_sessionId);
      expect(store.session, isNotNull);

      await store.deleteSession(_sessionId);

      expect(store.status, SessionDetailStatus.idle);
      expect(store.session, isNull);
      expect(store.isDeleting, isFalse);
    });

    test('clear resets the state and the action flags', () async {
      final store = _store((options) async => jsonResponse(_detailJson()));

      await store.loadSession(_sessionId);
      store.clear();

      expect(store.status, SessionDetailStatus.idle);
      expect(store.session, isNull);
      expect(store.error, isNull);
      expect(store.isCreating, isFalse);
      expect(store.isUpdating, isFalse);
      expect(store.isStarting, isFalse);
      expect(store.isClosing, isFalse);
      expect(store.isDeleting, isFalse);
    });
  });
}
