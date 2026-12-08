import 'package:flutter/foundation.dart';

import '../model_json.dart';

/// Line reference embedded in a user payload.
///
/// `UserResource` exposes only the line `id`, `code` and `name`, not the full
/// line object, so this is intentionally smaller than `Line`.
@immutable
class LineSummary {
  const LineSummary({required this.id, required this.code, required this.name});

  factory LineSummary.fromJson(Map<String, dynamic> json) {
    return LineSummary(
      id: requireInt(json, 'id'),
      code: requireString(json, 'code'),
      name: requireString(json, 'name'),
    );
  }

  final int id;
  final String code;
  final String name;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{'id': id, 'code': code, 'name': name};
  }

  @override
  bool operator ==(Object other) {
    return other is LineSummary &&
        other.id == id &&
        other.code == code &&
        other.name == name;
  }

  @override
  int get hashCode => Object.hash(id, code, name);
}
