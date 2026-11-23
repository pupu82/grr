import 'package:flutter_test/flutter_test.dart';
import 'package:grr/constants/app_enums.dart';
import 'package:grr/model/report/session_results.dart';

Map<String, dynamic> _response({
  String outcome = 'answered',
  Object? verdict = 'defect',
  String? answerKey = 'good',
}) {
  return <String, dynamic>{
    'data': <String, dynamic>{
      'session': <String, dynamic>{
        'id': 'uuid-session',
        'token': 'SES-2026-0001',
        'status': 'completed',
        'session_date': '2026-11-12',
        'response_time_limit_ms': 90000,
        'samples_count': 1,
        'participants_count': 1,
      },
      'samples': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 41,
          'sample_id': 5,
          'code': 'SMP-0001',
          'position': 1,
          'answer_key': ?answerKey,
        },
      ],
      'participants': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 7,
          'user': <String, dynamic>{
            'id': 'uuid-inspector',
            'employee_code': 'EMP-1000',
            'name': 'Siti Inspector',
          },
          'results_count': 1,
          'timed_out_count': outcome == 'timed_out' ? 1 : 0,
          'is_complete': true,
          'results': <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 77,
              'session_sample_id': 41,
              'position': 1,
              'outcome': outcome,
              'verdict': verdict,
              'response_time_ms': 15240,
              'answered_at': '2026-11-12T08:15:12+00:00',
            },
          ],
        },
      ],
    },
  };
}

void main() {
  group('SessionResults.fromResponse', () {
    test('parses the session, samples and participant outcomes', () {
      final results = SessionResults.fromResponse(_response());

      expect(results.session?.token, 'SES-2026-0001');
      expect(results.session?.status, SessionStatus.completed);
      expect(results.session?.samplesCount, 1);
      expect(results.samples.single.code, 'SMP-0001');
      expect(results.samples.single.answerKey, Verdict.good);
      expect(results.hasResults, isTrue);

      final participant = results.participants.single;
      expect(participant.user?.uuid, 'uuid-inspector');
      expect(participant.resultsCount, 1);
      expect(participant.timedOutCount, 0);
      expect(participant.isComplete, isTrue);

      final result = participant.results.single;
      expect(result.outcome, SessionOutcome.answered);
      expect(result.verdict, Verdict.defect);
      expect(result.responseTimeMs, 15240);
      expect(result.answeredAt, isNotNull);
      expect(results.sampleFor(result)?.code, 'SMP-0001');
    });

    test('keeps a timeout without a verdict', () {
      final results = SessionResults.fromResponse(
        _response(outcome: 'timed_out', verdict: null),
      );

      final result = results.participants.single.results.single;
      expect(result.outcome, SessionOutcome.timedOut);
      expect(result.verdict, isNull);
    });

    test('tolerates unknown outcome values and a missing answer key', () {
      final results = SessionResults.fromResponse(
        _response(outcome: 'unknown', verdict: 'unknown', answerKey: null),
      );

      expect(results.samples.single.answerKey, isNull);
      final result = results.participants.single.results.single;
      expect(result.outcome, isNull);
      expect(result.verdict, isNull);
    });

    test('treats an empty participant list as no results', () {
      final results = SessionResults.fromResponse(<String, dynamic>{
        'data': <String, dynamic>{'participants': <Object?>[]},
      });

      expect(results.hasResults, isFalse);
      expect(results.participants, isEmpty);
    });

    test('rejects a non-object payload', () {
      expect(
        () => SessionResults.fromResponse('not a json map'),
        throwsFormatException,
      );
    });
  });
}
