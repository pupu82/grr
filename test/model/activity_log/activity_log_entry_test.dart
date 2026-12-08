import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/constants/app_enums.dart';
import 'package:aaa/model/activity_log/activity_log_entry.dart';

void main() {
  group('ActivityLogEntry.fromJson', () {
    test('parses a normal admin action with an actor', () {
      final entry = ActivityLogEntry.fromJson(<String, dynamic>{
        'id': 42,
        'action': 'user.password_reset',
        'actor': <String, dynamic>{'id': 'admin-uuid', 'name': 'Admin Quality'},
        'actor_name': 'Admin Quality',
        'subject_type': 'user',
        'subject_id': 'user-uuid',
        'context': <String, dynamic>{
          'source': 'api',
          'employee_code': 'EMP-1000',
        },
        'created_at': '2026-11-23T07:30:00+00:00',
      });

      expect(entry.id, 42);
      expect(entry.action, ActivityLogAction.userPasswordReset);
      expect(entry.actor?.id, 'admin-uuid');
      expect(entry.actor?.name, 'Admin Quality');
      expect(entry.actorName, 'Admin Quality');
      expect(entry.subjectType, ActivityLogSubjectType.user);
      expect(entry.subjectId, 'user-uuid');
      expect(entry.context['source'], 'api');
      expect(entry.createdAt, DateTime.parse('2026-11-23T07:30:00+00:00'));
    });

    test('keeps a legitimate system actor without an actor object', () {
      final entry = ActivityLogEntry.fromJson(<String, dynamic>{
        'id': 43,
        'action': 'user.password_reset',
        'actor': null,
        'actor_name': 'System',
        'subject_type': 'user',
        'subject_id': 'user-uuid',
        'context': <String, dynamic>{'source': 'break_glass_command'},
        'created_at': '2026-11-23T08:00:00+00:00',
      });

      expect(entry.actor, isNull);
      expect(entry.actorName, 'System');
      expect(entry.context['source'], 'break_glass_command');
    });

    test('maps unknown enums to null and a missing context to empty', () {
      final entry = ActivityLogEntry.fromJson(<String, dynamic>{
        'id': 44,
        'action': 'future.action',
        'actor': null,
        'actor_name': 'System',
        'subject_type': 'future_type',
        'subject_id': null,
      });

      expect(entry.action, isNull);
      expect(entry.subjectType, isNull);
      expect(entry.subjectId, isNull);
      expect(entry.context, isEmpty);
      expect(entry.createdAt, isNull);
    });

    test('toJson keeps public identifiers and backend values unchanged', () {
      final entry = ActivityLogEntry.fromJson(<String, dynamic>{
        'id': 45,
        'action': 'session.closed',
        'actor': null,
        'actor_name': 'System',
        'subject_type': 'session',
        'subject_id': 'session-uuid',
        'context': <String, dynamic>{},
        'created_at': '2026-11-23T09:00:00+00:00',
      });

      final json = entry.toJson();

      expect(json['id'], 45);
      expect(json['action'], 'session.closed');
      expect(json['subject_type'], 'session');
      expect(json['subject_id'], 'session-uuid');
      expect(json['actor'], isNull);
    });
  });

  group('ActivityLogAction.tryParse', () {
    test('recognizes all thirteen contract values', () {
      expect(
        ActivityLogAction.values.map((action) => action.apiValue).toList(),
        <String>[
          'user.created',
          'user.updated',
          'user.imported',
          'user.approved',
          'user.reactivated',
          'user.deactivated',
          'user.deleted',
          'user.password_reset',
          'session.created',
          'session.updated',
          'session.started',
          'session.closed',
          'session.deleted',
        ],
      );
      for (final action in ActivityLogAction.values) {
        expect(ActivityLogAction.tryParse(action.apiValue), action);
      }
    });

    test('returns null for an unknown or non-string value', () {
      expect(ActivityLogAction.tryParse('unknown'), isNull);
      expect(ActivityLogAction.tryParse(1), isNull);
      expect(ActivityLogSubjectType.tryParse('unknown'), isNull);
    });
  });
}
