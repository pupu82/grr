import '../../constants/app_enums.dart';
import '../model_json.dart';

/// Admin who performed an activity, using the public uuid as identifier.
class ActivityLogActor {
  const ActivityLogActor({required this.id, this.name});

  factory ActivityLogActor.fromJson(Map<String, dynamic> json) {
    return ActivityLogActor(
      id: requireString(json, 'id'),
      name: readString(json, 'name'),
    );
  }

  /// Public uuid of the actor.
  final String id;

  /// Name stored at the time of the event, or `null` when absent.
  final String? name;

  Map<String, dynamic> toJson() => <String, dynamic>{'id': id, 'name': ?name};
}

/// One append-only administrative activity entry returned by Laravel.
///
/// The client only displays these values. `action` is parsed tolerantly so an
/// unknown backend value becomes `null` instead of crashing the page.
class ActivityLogEntry {
  const ActivityLogEntry({
    required this.id,
    required this.action,
    required this.actor,
    required this.actorName,
    required this.subjectType,
    required this.subjectId,
    required this.context,
    required this.createdAt,
  });

  factory ActivityLogEntry.fromJson(Map<String, dynamic> json) {
    final actorJson = asJsonMap(json['actor']);
    return ActivityLogEntry(
      id: requireInt(json, 'id'),
      action: ActivityLogAction.tryParse(json['action']),
      actor: actorJson == null ? null : ActivityLogActor.fromJson(actorJson),
      actorName: readString(json, 'actor_name'),
      subjectType: ActivityLogSubjectType.tryParse(json['subject_type']),
      subjectId: readString(json, 'subject_id'),
      context: asJsonMap(json['context']) ?? const <String, dynamic>{},
      createdAt: readDateTime(json, 'created_at'),
    );
  }

  /// Numeric audit record identifier (not a public uuid).
  final int id;

  /// Backend action value, or `null` for an unknown value.
  final ActivityLogAction? action;

  /// Acting admin, or `null` for a legitimate server action.
  final ActivityLogActor? actor;

  /// Actor name snapshot, which survives renames and soft deletes.
  final String? actorName;

  /// Affected resource type, or `null` for an unknown value.
  final ActivityLogSubjectType? subjectType;

  /// Public uuid of the affected user or session.
  final String? subjectId;

  /// Server-provided context. Never parsed into business rules or logged.
  final Map<String, dynamic> context;

  final DateTime? createdAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'action': action?.apiValue,
    'actor': actor?.toJson(),
    'actor_name': actorName,
    'subject_type': subjectType?.apiValue,
    'subject_id': subjectId,
    'context': context,
    'created_at': createdAt?.toIso8601String(),
  };
}
