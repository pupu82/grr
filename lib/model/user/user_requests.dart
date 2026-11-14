import 'package:flutter/foundation.dart';

import '../../constants/app_enums.dart';

/// Body of `POST /users`.
///
/// The backend creates the account `active`, with `registered_via: admin` and
/// `must_change_password: true`, and returns the temporary password once.
@immutable
class CreateUserRequest {
  const CreateUserRequest({
    required this.employeeCode,
    required this.name,
    required this.role,
    this.teamId,
  });

  final String employeeCode;
  final String name;
  final UserRole role;

  /// `null` leaves the account without a team.
  final int? teamId;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'employee_code': employeeCode,
      'name': name,
      'role': role.apiValue,
      if (teamId != null) 'team_id': teamId,
    };
  }
}

/// Body of `PATCH /users/{user}`.
///
/// Only `name` and `team_id` are accepted. Sending an explicit `null` for
/// `team_id` clears the team, which is why [clearTeam] exists next to the
/// nullable [teamId].
@immutable
class UpdateUserRequest {
  const UpdateUserRequest({this.name, this.teamId, this.clearTeam = false});

  final String? name;
  final int? teamId;
  final bool clearTeam;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (name != null) 'name': name,
      if (clearTeam) 'team_id': null else if (teamId != null) 'team_id': teamId,
    };
  }
}

/// Body of `POST /users/{user}/approve`.
@immutable
class ApproveUserRequest {
  const ApproveUserRequest({required this.teamId});

  final int teamId;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{'team_id': teamId};
  }
}

/// Body of `POST /users/{user}/reactivate`.
///
/// A team is required only when the account has none, so [teamId] is optional.
@immutable
class ReactivateUserRequest {
  const ReactivateUserRequest({this.teamId});

  final int? teamId;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{if (teamId != null) 'team_id': teamId};
  }
}
