import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import '../constants/app_enums.dart';
import '../model/model_json.dart';
import '../model/pagination.dart';
import '../model/user/user.dart';
import '../model/user/user_requests.dart';
import '../model/user/user_with_temporary_password.dart';
import '../utils/app_exception.dart';
import '../utils/request.dart';

/// User-management endpoints exposed by the Laravel API.
///
/// Every method is Admin-only except `PATCH /users/{user}`, which an account may
/// also use for its own display name. Laravel remains the authority: the client
/// never decides access, validity or account state.
class UserApi {
  UserApi(this._dio);

  final Dio _dio;

  /// Lists one page of users. The server fixes the page size at 20.
  Future<PagedList<User>> listUsers({
    AccountStatus? status,
    UserRole? role,
    String? teamId,
    String? plantId,
    String? search,
    int page = 1,
  }) {
    return mapRequestErrors(() async {
      final response = await _dio.get<Object?>(
        ApiEndpoints.users,
        queryParameters: <String, dynamic>{
          if (status != null) 'status': status.apiValue,
          if (role != null) 'role': role.apiValue,
          if (teamId != null) 'team_id': teamId,
          if (plantId != null) 'plant_id': plantId,
          if (search != null && search.isNotEmpty) 'search': search,
          // The server fixes the page size; only the page number is chosen.
          if (page > 1) 'page': page,
        },
      );
      return _parseList(response.data);
    });
  }

  /// Creates an account and returns its one-time temporary password.
  Future<UserWithTemporaryPassword> createUser(CreateUserRequest request) {
    return mapRequestErrors(() async {
      final response = await _dio.post<Object?>(
        ApiEndpoints.users,
        data: request.toJson(),
      );
      return _parseTemporaryPassword(response.data);
    });
  }

  /// Shows one user. An inspector may read only their own record.
  Future<User> fetchUser(String userId) {
    return mapRequestErrors(() async {
      final response = await _dio.get<Object?>(ApiEndpoints.user(userId));
      return _parseSingle(response.data);
    });
  }

  /// Updates the display name and, for an admin, the team.
  Future<User> updateUser(String userId, UpdateUserRequest request) {
    return mapRequestErrors(() async {
      final response = await _dio.patch<Object?>(
        ApiEndpoints.user(userId),
        data: request.toJson(),
      );
      return _parseSingle(response.data);
    });
  }

  /// Approves a pending account with the required team.
  Future<void> approveUser(String userId, ApproveUserRequest request) {
    return mapRequestErrors(() async {
      await _dio.post<Object?>(
        ApiEndpoints.userApprove(userId),
        data: request.toJson(),
      );
    });
  }

  /// Generates a temporary password and revokes the target's tokens.
  Future<UserWithTemporaryPassword> resetPassword(String userId) {
    return mapRequestErrors(() async {
      final response = await _dio.post<Object?>(
        ApiEndpoints.userResetPassword(userId),
      );
      return _parseTemporaryPassword(response.data);
    });
  }

  /// Returns an inactive account to active.
  Future<void> reactivateUser(String userId, ReactivateUserRequest request) {
    return mapRequestErrors(() async {
      await _dio.post<Object?>(
        ApiEndpoints.userReactivate(userId),
        data: request.toJson(),
      );
    });
  }

  /// Sets an active account to inactive and revokes its tokens.
  Future<void> deactivateUser(String userId) {
    return mapRequestErrors(() async {
      await _dio.post<Object?>(ApiEndpoints.userDeactivate(userId));
    });
  }

  /// Soft deletes an account.
  Future<void> deleteUser(String userId) {
    return mapRequestErrors(() async {
      await _dio.delete<Object?>(ApiEndpoints.user(userId));
    });
  }

  PagedList<User> _parseList(Object? body) {
    try {
      final envelope = asJsonMap(body);
      if (envelope == null) {
        throw const FormatException('User response is not an object.');
      }
      final data = envelope['data'];
      if (data is! List) {
        throw const FormatException('User list has no data array.');
      }
      final users = data
          .map(asJsonMap)
          .whereType<Map<String, dynamic>>()
          .map(User.fromJson)
          .toList(growable: false);
      return PagedList<User>(
        items: users,
        meta: PageMeta.fromJson(envelope['meta'], itemCount: users.length),
      );
    } on FormatException {
      throw const AppException(kind: AppExceptionKind.invalidResponse);
    }
  }

  User _parseSingle(Object? body) {
    try {
      final envelope = asJsonMap(body);
      if (envelope == null) {
        throw const FormatException('User response is not an object.');
      }
      final data = asJsonMap(envelope['data']);
      if (data == null) {
        throw const FormatException('User response has no data object.');
      }
      return User.fromJson(data);
    } on FormatException {
      throw const AppException(kind: AppExceptionKind.invalidResponse);
    }
  }

  UserWithTemporaryPassword _parseTemporaryPassword(Object? body) {
    try {
      return UserWithTemporaryPassword.fromJson(body);
    } on FormatException {
      throw const AppException(kind: AppExceptionKind.invalidResponse);
    }
  }
}
