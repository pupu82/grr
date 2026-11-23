import 'package:flutter_test/flutter_test.dart';
import 'package:grr/constants/app_enums.dart';
import 'package:grr/model/session/inspection_progress.dart';

void main() {
  group('InspectionProgress.fromResponse', () {
    test('unwraps the data envelope and parses the current sample', () {
      final progress = InspectionProgress.fromResponse(<String, dynamic>{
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
            'completed_at': null,
            'answered_count': 1,
            'samples_count': 20,
            'is_complete': false,
          },
          'current_sample': <String, dynamic>{
            'id': 41,
            'sample_id': 5,
            'code': 'SMP-0001',
            'position': 2,
          },
          'result': null,
        },
      });

      expect(progress.session?.id, 'uuid-session');
      expect(progress.session?.status, SessionStatus.inProgress);
      expect(progress.session?.responseTimeLimitMs, 90000);
      expect(progress.participant?.answeredCount, 1);
      expect(progress.participant?.samplesCount, 20);
      expect(progress.participant?.isComplete, isFalse);
      expect(progress.currentSample?.id, 41);
      expect(progress.currentSample?.position, 2);
      // The run flow never receives an answer key.
      expect(progress.currentSample?.answerKey, isNull);
      expect(progress.result, isNull);
      expect(progress.isFinished, isFalse);
      expect(progress.isSessionInProgress, isTrue);
    });

    test('accepts an unwrapped payload', () {
      final progress = InspectionProgress.fromResponse(<String, dynamic>{
        'session': <String, dynamic>{'status': 'completed'},
        'current_sample': null,
      });

      expect(progress.session?.status, SessionStatus.completed);
      expect(progress.currentSample, isNull);
      expect(progress.isFinished, isTrue);
      expect(progress.isSessionInProgress, isFalse);
    });

    test('keeps an unknown session status from crashing', () {
      final progress = InspectionProgress.fromResponse(<String, dynamic>{
        'session': <String, dynamic>{'status': 'archived'},
      });

      expect(progress.session?.status, isNull);
    });

    test('parses a timed-out submission without a verdict', () {
      final progress = InspectionProgress.fromResponse(<String, dynamic>{
        'data': <String, dynamic>{
          'result': <String, dynamic>{
            'id': 77,
            'session_sample_id': 41,
            'position': 1,
            'outcome': 'timed_out',
            'verdict': null,
            'response_time_ms': 90000,
            'answered_at': '2026-11-12T08:15:12+00:00',
            'created_at': '2026-11-12T08:15:40+00:00',
          },
          'result_created': true,
        },
      });

      expect(progress.result?.outcome, SessionOutcome.timedOut);
      expect(progress.result?.verdict, isNull);
      expect(progress.result?.responseTimeMs, 90000);
      expect(progress.resultCreated, isTrue);
    });

    test('maps a non-object payload to a format exception', () {
      expect(
        () => InspectionProgress.fromResponse('not a json map'),
        throwsFormatException,
      );
    });
  });

  group('InspectionProgress.toJson', () {
    test('round-trips the parsed values', () {
      final progress = InspectionProgress(
        session: const InspectionProgressSession(
          id: 'uuid-session',
          token: 'SES-2026-0001',
          status: SessionStatus.inProgress,
          responseTimeLimitMs: 90000,
        ),
        participant: const InspectionParticipantProgress(
          answeredCount: 1,
          samplesCount: 20,
        ),
      );

      final json = progress.toJson();

      expect(json['session'], isA<Map<String, dynamic>>());
      expect(json['participant'], isA<Map<String, dynamic>>());
      expect(json.containsKey('current_sample'), isFalse);
      expect(json.containsKey('result'), isFalse);
      expect(
        (json['session'] as Map<String, dynamic>)['status'],
        'in_progress',
      );
    });
  });
}
