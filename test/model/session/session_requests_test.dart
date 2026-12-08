import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/model/session/session_requests.dart';

void main() {
  group('UpdateSessionRequest.toJson', () {
    test('sends only the supplied draft fields', () {
      const request = UpdateSessionRequest(
        sessionDate: '2026-11-13',
        responseTimeLimitMs: 120000,
        sampleIds: <int>[5, 6],
        participantIds: <String>['uuid-a', 'uuid-b'],
      );

      expect(request.toJson(), <String, dynamic>{
        'session_date': '2026-11-13',
        'response_time_limit_ms': 120000,
        'sample_ids': <int>[5, 6],
        'participant_ids': <String>['uuid-a', 'uuid-b'],
      });
    });

    test('omits fields the caller did not change', () {
      const request = UpdateSessionRequest(sessionDate: '2026-11-13');

      expect(request.toJson(), <String, dynamic>{'session_date': '2026-11-13'});
    });

    test('never sends the immutable relation fields', () {
      const request = UpdateSessionRequest(sampleIds: <int>[5]);

      final body = request.toJson();
      expect(body.containsKey('team_id'), isFalse);
      expect(body.containsKey('part_type_id'), isFalse);
    });

    test('requires at least one field', () {
      expect(() => UpdateSessionRequest(), throwsA(isA<AssertionError>()));
    });
  });
}
