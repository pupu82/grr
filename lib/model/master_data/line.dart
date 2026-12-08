import 'package:flutter/foundation.dart';

import '../model_json.dart';
import 'plant.dart';

/// Production line master data.
///
/// A line belongs to exactly one plant. Mirrors `App\Models\Line` and
/// `App\Http\Resources\LineResource`; the contract revision 26 adds the
/// `/api/v1/lines` resource.
@immutable
class Line {
  const Line({
    required this.id,
    required this.plantId,
    required this.code,
    required this.name,
    this.isActive = true,
    this.plant,
    this.createdAt,
  });

  factory Line.fromJson(Map<String, dynamic> json) {
    final plantJson = asJsonMap(json['plant']);

    return Line(
      id: requireInt(json, 'id'),
      plantId: requireInt(json, 'plant_id'),
      code: requireString(json, 'code'),
      name: requireString(json, 'name'),
      isActive: readBool(json, 'is_active') ?? true,
      plant: plantJson == null ? null : Plant.fromJson(plantJson),
      createdAt: readDateTime(json, 'created_at'),
    );
  }

  /// Integer identifier used by the master-data endpoints.
  final int id;

  /// Integer identifier of the owning plant.
  final int plantId;

  final String code;
  final String name;
  final bool isActive;

  /// Present only when the server loaded the plant relation.
  final Plant? plant;

  final DateTime? createdAt;

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'id': id,
      'plant_id': plantId,
      'code': code,
      'name': name,
      'is_active': isActive,
    };
    putIfNotNull(json, 'plant', plant?.toJson());
    putIfNotNull(json, 'created_at', createdAt?.toIso8601String());
    return json;
  }
}
