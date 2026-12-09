import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/api/session_api.dart';
import 'package:aaa/constants/app_enums.dart';
import 'package:aaa/model/session/session_requests.dart';
import 'package:aaa/utils/app_exception.dart';

import '../helpers/stub_http_adapter.dart';

SessionApi _api(StubHandler handler) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/v1'))
    ..httpClientAdapter = StubHttpAdapter(handler);
  return SessionApi(dio);
}

void main() {
  group('SessionApi.fetchEvaluation', () {
    test('gets the session evaluation path and parses the result', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{
          'data': <String, dynamic>{
            'session': <String, dynamic>{
              'id': '6c1f0f7e-0000-0000-0000-000000000001',
              'token': 'SES-2026-0001',
              'status': 'completed',
              'session_date': '2026-11-12',
              'part_type_id': 2,
              'part_type_ids': <int>[2, 7],
              'response_time_limit_ms': 90000,
              'started_at': '2026-11-12T08:00:00+00:00',
              'completed_at': '2026-11-12T09:00:00+00:00',
              'samples_count': 20,
              'participants_count': 1,
            },
            'participants': <Map<String, dynamic>>[
              <String, dynamic>{
                'participant_id': 7,
                'user': <String, dynamic>{
                  'id': '0f1c7c1e-0000-0000-0000-000000000001',
                  'employee_code': 'EMP-1000',
                  'name': 'Siti Inspector',
                },
                'started_at': '2026-11-12T08:00:00+00:00',
                'completed_at': '2026-11-12T08:40:00+00:00',
                'is_complete': true,
                'metrics': <String, dynamic>{
                  'effectiveness': '95.00',
                  'miss_rate': '10.00',
                  'false_alarm_rate': '0.00',
                  'decisions': 19,
                  'correct_decisions': 18,
                  'defect_decisions': 10,
                  'good_decisions': 9,
                  'missed_defects': 1,
                  'false_alarms': 0,
                  'timed_out_samples': 1,
                },
              },
            ],
            'agreement': <String, dynamic>{
              'participants_compared': 1,
              'compared_samples': 19,
              'excluded_samples': 1,
              'between_agreement': '90.00',
              'all_vs_standard': '45.50',
            },
            'part_types': <Map<String, dynamic>>[
              <String, dynamic>{
                'part_type_id': 2,
                'part_type_name': 'Upper',
                'is_primary': true,
                'samples_count': 12,
                'participants': <Map<String, dynamic>>[],
                'agreement': <String, dynamic>{
                  'between_agreement': '88.00',
                  'all_vs_standard': '44.00',
                },
              },
            ],
          },
        });
      });

      final result = await api.fetchEvaluation(
        '6c1f0f7e-0000-0000-0000-000000000001',
      );

      expect(captured.method, 'GET');
      expect(
        captured.path,
        '/sessions/6c1f0f7e-0000-0000-0000-000000000001/evaluation',
      );
      expect(result.session, isNotNull);
      expect(result.agreement, isNotNull);
      expect(result.agreement!.betweenAgreement, 90);
      expect(result.agreement!.allVsStandard, 45.5);
      expect(result.agreement!.comparedSamples, 19);
      expect(result.agreement!.excludedSamples, 1);
      expect(result.agreement!.participantsCompared, 1);
      expect(result.participants.length, 1);
      expect(result.session?.partTypeId, 2);
      expect(result.session?.partTypeIds, <int>[2, 7]);
      expect(result.partTypes, hasLength(1));
      expect(result.partTypes.single.partTypeName, 'Upper');
      expect(result.partTypes.single.isPrimary, isTrue);
      expect(result.partTypes.single.agreement?.betweenAgreement, 88);

      final participant = result.participants.single;
      expect(participant.participantId, 7);
      expect(participant.user?.employeeCode, 'EMP-1000');
      expect(participant.isComplete, isTrue);
      expect(participant.metrics, isNotNull);
      expect(participant.metrics!.effectiveness, 95.0);
      expect(participant.metrics!.missRate, 10.0);
      expect(participant.metrics!.falseAlarmRate, 0.0);
      expect(participant.metrics!.decisions, 19);
      expect(participant.metrics!.correctDecisions, 18);
      expect(participant.metrics!.defectDecisions, 10);
      expect(participant.metrics!.goodDecisions, 9);
      expect(participant.metrics!.missedDefects, 1);
      expect(participant.metrics!.falseAlarms, 0);
      expect(participant.metrics!.timedOutSamples, 1);
    });

    test(
      'maps a non-object response payload to an invalid response error',
      () async {
        final api = _api((options) async {
          return jsonResponse('not a json map');
        });

        await expectLater(
          api.fetchEvaluation('uuid'),
          throwsA(
            isA<AppException>().having(
              (error) => error.kind,
              'kind',
              AppExceptionKind.invalidResponse,
            ),
          ),
        );
      },
    );
  });

  group('SessionApi.listSessions', () {
    test(
      'gets the session list with the status filter and parses it',
      () async {
        late RequestOptions captured;
        final api = _api((options) async {
          captured = options;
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

        final sessions = await api.listSessions(status: 'in_progress');

        expect(captured.method, 'GET');
        expect(captured.path, '/sessions');
        expect(captured.queryParameters['status'], 'in_progress');
        expect(captured.queryParameters.containsKey('team_id'), isFalse);
        expect(captured.queryParameters.containsKey('part_type_id'), isFalse);
        expect(sessions.items, hasLength(2));
        expect(sessions.items.first.status, SessionStatus.inProgress);
        expect(sessions.items.first.samplesCount, 20);
        expect(sessions.items.first.participantsCount, 3);
        // Unknown backend values must not crash the app.
        expect(sessions.items.last.status, isNull);
      },
    );

    test('sends team and part type ids as scalar query parameters', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{'data': <Object?>[]});
      });

      await api.listSessions(status: 'draft', teamId: 7, partTypeId: 3);

      expect(captured.method, 'GET');
      expect(captured.path, '/sessions');
      expect(captured.queryParameters, <String, dynamic>{
        'status': 'draft',
        'team_id': 7,
        'part_type_id': 3,
      });
      expect(captured.queryParameters['team_id'], isA<int>());
      expect(captured.queryParameters['part_type_id'], isA<int>());
    });

    test(
      'maps a payload without a data array to an invalid response',
      () async {
        final api = _api((options) async {
          return jsonResponse(<String, dynamic>{'data': 'not a list'});
        });

        await expectLater(
          api.listSessions(),
          throwsA(
            isA<AppException>().having(
              (error) => error.kind,
              'kind',
              AppExceptionKind.invalidResponse,
            ),
          ),
        );
      },
    );
  });

  group('SessionApi.closeSession', () {
    test('posts to the force-close path', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{'message': 'Session closed.'});
      });

      await api.closeSession('6c1f0f7e-0000-0000-0000-000000000001');

      expect(captured.method, 'POST');
      expect(
        captured.path,
        '/sessions/6c1f0f7e-0000-0000-0000-000000000001/close',
      );
    });
  });

  group('SessionApi.createSession', () {
    test('posts the contract fields and parses the detail', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(_sessionDetailJson(), statusCode: 201);
      });

      final created = await api.createSession(
        const CreateSessionRequest(
          teamId: 3,
          partTypeId: 2,
          sessionDate: '2026-11-12',
          sampleIds: <int>[5, 6],
          participantIds: <String>['0f1c7c1e-0000-0000-0000-000000000001'],
          responseTimeLimitMs: 90000,
        ),
      );

      expect(captured.method, 'POST');
      expect(captured.path, '/sessions');
      final body = captured.data as Map<String, dynamic>;
      expect(body['team_id'], 3);
      expect(body['part_type_id'], 2);
      expect(body['session_date'], '2026-11-12');
      expect(body['sample_ids'], <int>[5, 6]);
      expect(body['participant_ids'], <String>[
        '0f1c7c1e-0000-0000-0000-000000000001',
      ]);
      expect(body['response_time_limit_ms'], 90000);
      expect(created.id, '6c1f0f7e-0000-0000-0000-000000000001');
      expect(created.status, SessionStatus.draft);
      expect(created.sessionSamples, hasLength(1));
      expect(created.participants, hasLength(1));
    });
  });

  group('SessionApi.updateSession', () {
    test('patches only the editable draft fields', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{'message': 'Session updated.'});
      });

      await api.updateSession(
        '6c1f0f7e-0000-0000-0000-000000000001',
        const UpdateSessionRequest(
          sessionDate: '2026-11-13',
          responseTimeLimitMs: 120000,
          sampleIds: <int>[5, 6],
          participantIds: <String>['0f1c7c1e-0000-0000-0000-000000000001'],
        ),
      );

      expect(captured.method, 'PATCH');
      expect(captured.path, '/sessions/6c1f0f7e-0000-0000-0000-000000000001');
      final body = captured.data as Map<String, dynamic>;
      expect(body, <String, dynamic>{
        'session_date': '2026-11-13',
        'response_time_limit_ms': 120000,
        'sample_ids': <int>[5, 6],
        'participant_ids': <String>['0f1c7c1e-0000-0000-0000-000000000001'],
      });
      expect(body.containsKey('team_id'), isFalse);
      expect(body.containsKey('part_type_id'), isFalse);
    });
  });

  group('SessionApi.fetchSession', () {
    test(
      'gets the session detail and parses samples and participants',
      () async {
        late RequestOptions captured;
        final api = _api((options) async {
          captured = options;
          return jsonResponse(_sessionDetailJson());
        });

        final detail = await api.fetchSession(
          '6c1f0f7e-0000-0000-0000-000000000001',
        );

        expect(captured.method, 'GET');
        expect(captured.path, '/sessions/6c1f0f7e-0000-0000-0000-000000000001');
        expect(detail.token, 'SES-2026-0001');
        expect(detail.plantId, 1);
        expect(detail.teamId, 3);
        expect(detail.partTypeId, 2);
        expect(detail.partTypeIds, <int>[2, 7]);
        expect(detail.partTypes.map((partType) => partType.name), <String>[
          'Upper',
          'Lower',
        ]);
        expect(detail.responseTimeLimitMs, 90000);
        expect(detail.sessionSamples.single.partTypeName, 'Upper');
        expect(detail.sessionSamples.single.code, 'SMP-0001');
        expect(detail.sessionSamples.single.position, 1);
        expect(detail.sessionSamples.single.answerKey, Verdict.defect);
        expect(detail.participants.single.user?.employeeCode, 'EMP-1000');
        expect(detail.participants.single.isComplete, isFalse);
      },
    );

    test('maps a non-object response to an invalid response error', () async {
      final api = _api((options) async {
        return jsonResponse('not a json map');
      });

      await expectLater(
        api.fetchSession('uuid'),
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

  group('SessionApi.startSession', () {
    test('posts to the start path without parsing the response body', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{'message': 'Session started.'});
      });

      await api.startSession('6c1f0f7e-0000-0000-0000-000000000001');

      expect(captured.method, 'POST');
      expect(
        captured.path,
        '/sessions/6c1f0f7e-0000-0000-0000-000000000001/start',
      );
    });
  });

  group('SessionApi.fetchResults', () {
    test('gets the results path and parses outcomes per participant', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(_resultsJson());
      });

      final results = await api.fetchResults(
        '6c1f0f7e-0000-0000-0000-000000000001',
      );

      expect(captured.method, 'GET');
      expect(
        captured.path,
        '/sessions/6c1f0f7e-0000-0000-0000-000000000001/results',
      );
      expect(results.session?.token, 'SES-2026-0001');
      expect(results.session?.status, SessionStatus.completed);
      expect(results.samples.first.answerKey, Verdict.good);

      final participant = results.participants.single;
      expect(participant.user?.employeeCode, 'EMP-1000');
      expect(participant.resultsCount, 2);
      expect(participant.timedOutCount, 1);
      expect(participant.isComplete, isTrue);
      expect(participant.results, hasLength(2));

      final answered = participant.results.first;
      expect(answered.outcome, SessionOutcome.answered);
      expect(answered.verdict, Verdict.good);
      expect(answered.responseTimeMs, 15240);
      expect(results.sampleFor(answered)?.code, 'SMP-0001');

      final timedOut = participant.results.last;
      expect(timedOut.outcome, SessionOutcome.timedOut);
      expect(timedOut.verdict, isNull);
      expect(results.sampleFor(timedOut)?.code, 'SMP-0002');
    });

    test('maps a non-object response to an invalid response error', () async {
      final api = _api((options) async {
        return jsonResponse('not a json map');
      });

      await expectLater(
        api.fetchResults('uuid'),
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

  group('SessionApi.deleteSession', () {
    test('deletes a draft session', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(<String, dynamic>{}, statusCode: 204);
      });

      await api.deleteSession('6c1f0f7e-0000-0000-0000-000000000001');

      expect(captured.method, 'DELETE');
      expect(captured.path, '/sessions/6c1f0f7e-0000-0000-0000-000000000001');
    });
  });

  group('SessionApi.startRun', () {
    test('posts to the start-run path and parses the progress', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(_progressJson());
      });

      final progress = await api.startRun('uuid-session');

      expect(captured.method, 'POST');
      expect(captured.path, '/sessions/uuid-session/start-run');
      expect(progress.session?.status, SessionStatus.inProgress);
      expect(progress.session?.responseTimeLimitMs, 90000);
      expect(progress.participant?.answeredCount, 1);
      expect(progress.currentSample?.position, 2);
      expect(progress.currentSample?.answerKey, isNull);
      expect(progress.result, isNull);
      expect(progress.resultCreated, isNull);
      expect(progress.isFinished, isFalse);
    });

    test('maps a non-object response to an invalid response error', () async {
      final api = _api((options) async {
        return jsonResponse('not a json map');
      });

      await expectLater(
        api.startRun('uuid-session'),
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

  group('SessionApi.fetchCurrentSample', () {
    test('gets the current-sample path and parses a finished run', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(_progressJson(finished: true));
      });

      final progress = await api.fetchCurrentSample('uuid-session');

      expect(captured.method, 'GET');
      expect(captured.path, '/sessions/uuid-session/current-sample');
      expect(progress.currentSample, isNull);
      expect(progress.isFinished, isTrue);
      expect(progress.participant?.isComplete, isTrue);
    });
  });

  group('SessionApi.submitResult', () {
    test('posts the answered payload with the verdict', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(_progressJson(withResult: true), statusCode: 201);
      });

      final progress = await api.submitResult(
        'uuid-session',
        SubmitResultRequest(
          sessionSampleId: 41,
          outcome: SessionOutcome.answered,
          verdict: Verdict.good,
          responseTimeMs: 15240,
          answeredAt: DateTime.utc(2026, 11, 12, 8, 15, 12),
        ),
      );

      expect(captured.method, 'POST');
      expect(captured.path, '/sessions/uuid-session/results');
      final body = captured.data as Map<String, dynamic>;
      expect(body['session_sample_id'], 41);
      expect(body['outcome'], 'answered');
      expect(body['verdict'], 'good');
      expect(body['response_time_ms'], 15240);
      expect(body['answered_at'], '2026-11-12T08:15:12.000Z');
      expect(progress.result?.outcome, SessionOutcome.answered);
      expect(progress.result?.verdict, Verdict.good);
      expect(progress.resultCreated, isTrue);
    });

    test('omits the verdict for a timed-out outcome', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(_progressJson(withResult: true));
      });

      await api.submitResult(
        'uuid-session',
        SubmitResultRequest(
          sessionSampleId: 41,
          outcome: SessionOutcome.timedOut,
          responseTimeMs: 90000,
          answeredAt: DateTime.utc(2026, 11, 12, 8, 15, 12),
        ),
      );

      final body = captured.data as Map<String, dynamic>;
      expect(body['outcome'], 'timed_out');
      expect(body.containsKey('verdict'), isFalse);
      expect(body['response_time_ms'], 90000);
    });
  });
}

Map<String, dynamic> _progressJson({
  bool finished = false,
  bool withResult = false,
}) {
  return <String, dynamic>{
    'data': <String, dynamic>{
      'session': <String, dynamic>{
        'id': 'uuid-session',
        'token': 'SES-2026-0001',
        'status': 'in_progress',
        'response_time_limit_ms': 90000,
        'completed_at': null,
      },
      'participant': <String, dynamic>{
        'started_at': '2026-11-12T08:00:00+00:00',
        'completed_at': finished ? '2026-11-12T08:40:00+00:00' : null,
        'answered_count': finished ? 2 : 1,
        'samples_count': 2,
        'is_complete': finished,
      },
      'current_sample': finished
          ? null
          : <String, dynamic>{
              'id': 41,
              'sample_id': 5,
              'code': 'SMP-0001',
              'position': 2,
            },
      if (withResult)
        'result': <String, dynamic>{
          'id': 77,
          'session_sample_id': 41,
          'position': 1,
          'outcome': 'answered',
          'verdict': 'good',
          'response_time_ms': 15240,
          'answered_at': '2026-11-12T08:15:12+00:00',
          'created_at': '2026-11-12T08:15:40+00:00',
        },
      if (withResult) 'result_created': true,
    },
  };
}

Map<String, dynamic> _resultsJson() {
  return <String, dynamic>{
    'data': <String, dynamic>{
      'session': <String, dynamic>{
        'id': '6c1f0f7e-0000-0000-0000-000000000001',
        'token': 'SES-2026-0001',
        'status': 'completed',
        'session_date': '2026-11-12',
        'response_time_limit_ms': 90000,
        'started_at': '2026-11-12T08:00:00+00:00',
        'completed_at': '2026-11-12T09:00:00+00:00',
        'samples_count': 2,
        'participants_count': 1,
      },
      'samples': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 41,
          'sample_id': 5,
          'code': 'SMP-0001',
          'position': 1,
          'answer_key': 'good',
        },
        <String, dynamic>{
          'id': 42,
          'sample_id': 6,
          'code': 'SMP-0002',
          'position': 2,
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
          'started_at': '2026-11-12T08:00:00+00:00',
          'completed_at': '2026-11-12T08:40:00+00:00',
          'results_count': 2,
          'timed_out_count': 1,
          'is_complete': true,
          'results': <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 77,
              'session_sample_id': 41,
              'position': 1,
              'outcome': 'answered',
              'verdict': 'good',
              'response_time_ms': 15240,
              'answered_at': '2026-11-12T08:15:12+00:00',
              'created_at': '2026-11-12T08:15:40+00:00',
            },
            <String, dynamic>{
              'id': 78,
              'session_sample_id': 42,
              'position': 2,
              'outcome': 'timed_out',
              'verdict': null,
              'response_time_ms': 90000,
              'answered_at': '2026-11-12T08:16:00+00:00',
              'created_at': '2026-11-12T08:16:01+00:00',
            },
          ],
        },
      ],
    },
  };
}

Map<String, dynamic> _sessionDetailJson() {
  return <String, dynamic>{
    'id': '6c1f0f7e-0000-0000-0000-000000000001',
    'token': 'SES-2026-0001',
    'plant_id': 1,
    'plant': <String, dynamic>{
      'id': 1,
      'code': 'BCP',
      'name': 'BCP',
      'is_active': true,
    },
    'team_id': 3,
    'team': <String, dynamic>{'id': 3, 'name': 'Line 1', 'plant_id': 1},
    'part_type_id': 2,
    'part_type': <String, dynamic>{'id': 2, 'name': 'Upper'},
    'part_type_ids': <int>[2, 7],
    'part_types': <Map<String, dynamic>>[
      <String, dynamic>{'id': 2, 'name': 'Upper'},
      <String, dynamic>{'id': 7, 'name': 'Lower'},
    ],
    'session_date': '2026-11-12',
    'status': 'draft',
    'response_time_limit_ms': 90000,
    'samples_count': 1,
    'participants_count': 1,
    'session_samples': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 41,
        'sample_id': 5,
        'part_type_id': 2,
        'part_type_name': 'Upper',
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
