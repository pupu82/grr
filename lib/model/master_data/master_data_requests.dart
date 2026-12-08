import 'package:flutter/foundation.dart';

import '../../constants/app_enums.dart';

/// Body of a plant create or update request.
///
/// `PATCH` accepts a subset of the fields, so every member is nullable in the
/// update constructor. The create constructor keeps the fields the contract
/// requires non-null.
@immutable
class PlantRequest {
  factory PlantRequest.create({
    required String code,
    required String name,
    bool? isActive,
  }) {
    return PlantRequest._(code: code, name: name, isActive: isActive);
  }

  const PlantRequest._({this.code, this.name, this.isActive});

  const PlantRequest.update({this.code, this.name, this.isActive});

  final String? code;
  final String? name;
  final bool? isActive;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (isActive != null) 'is_active': isActive,
    };
  }
}

/// Body of a part type create or update request.
@immutable
class PartTypeRequest {
  factory PartTypeRequest.create({required String name}) {
    return PartTypeRequest._(name: name);
  }

  const PartTypeRequest._({this.name});

  const PartTypeRequest.update({this.name});

  final String? name;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{if (name != null) 'name': name};
  }
}

/// Body of a team create or update request.
@immutable
class TeamRequest {
  factory TeamRequest.create({required int plantId, required String name}) {
    return TeamRequest._(plantId: plantId, name: name);
  }

  const TeamRequest._({this.plantId, this.name});

  const TeamRequest.update({this.plantId, this.name});

  final int? plantId;
  final String? name;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (plantId != null) 'plant_id': plantId,
      if (name != null) 'name': name,
    };
  }
}

/// Body of a line create or update request.
///
/// A line belongs to one plant and carries its own code and display name.
/// `PATCH` accepts a subset, so every member is nullable in the update
/// constructor while create keeps the fields the contract requires.
@immutable
class LineRequest {
  factory LineRequest.create({
    required int plantId,
    required String code,
    required String name,
    bool? isActive,
  }) {
    return LineRequest._(
      plantId: plantId,
      code: code,
      name: name,
      isActive: isActive,
    );
  }

  const LineRequest._({this.plantId, this.code, this.name, this.isActive});

  const LineRequest.update({this.plantId, this.code, this.name, this.isActive});

  final int? plantId;
  final String? code;
  final String? name;
  final bool? isActive;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (plantId != null) 'plant_id': plantId,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (isActive != null) 'is_active': isActive,
    };
  }
}

/// Body of a sample create or update request.
@immutable
class SampleRequest {
  factory SampleRequest.create({
    required String code,
    required int partTypeId,
    required Verdict answerKey,
  }) {
    return SampleRequest._(
      code: code,
      partTypeId: partTypeId,
      answerKey: answerKey,
    );
  }

  const SampleRequest._({this.code, this.partTypeId, this.answerKey});

  const SampleRequest.update({this.code, this.partTypeId, this.answerKey});

  final String? code;
  final int? partTypeId;
  final Verdict? answerKey;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (code != null) 'code': code,
      if (partTypeId != null) 'part_type_id': partTypeId,
      if (answerKey != null) 'answer_key': answerKey!.apiValue,
    };
  }
}
