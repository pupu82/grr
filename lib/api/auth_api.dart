import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import '../model/auth/auth_session.dart';
import '../model/auth/change_password_request.dart';
import '../model/auth/login_request.dart';
import '../model/auth/register_request.dart';
import '../model/model_json.dart';
import '../model/user/user.dart';
import '../utils/app_exception.dart';
import '../utils/request.dart';

/// Authentication endpoints exposed by the Laravel API.
class AuthApi {
  AuthApi(this._dio);

  final Dio _dio;

  /// Exchanges employee credentials for a Sanctum token.
  Future<AuthSession> login(LoginRequest request) {
    return mapRequestErrors(() async {
      final response = await _dio.post<Object?>(
        ApiEndpoints.login,
        data: request.toJson(),
      );
      return _parseLoginResponse(response.data);
    });
  }

  /// Registers a pending inspector account.
  Future<void> register(RegisterRequest request) {
    return mapRequestErrors(() async {
      await _dio.post<Object?>(ApiEndpoints.register, data: request.toJson());
    });
  }

  /// Loads the current authenticated user.
  ///
  /// Allowed while a mandatory password change is pending. The single-model
  /// response is wrapped in `data` by the contract.
  Future<User> fetchCurrentUser() {
    return mapRequestErrors(() async {
      final response = await _dio.get<Object?>(ApiEndpoints.currentUser);
      try {
        final root = asJsonMap(response.data);
        final payload = asJsonMap(root?['data']) ?? root;
        if (payload == null) {
          throw const FormatException('User response is not a JSON object.');
        }
        return User.fromJson(payload);
      } on FormatException {
        throw const AppException(kind: AppExceptionKind.invalidResponse);
      }
    });
  }

  /// Revokes the current Sanctum token.
  Future<void> logout() {
    return mapRequestErrors(() async {
      await _dio.post<Object?>(ApiEndpoints.logout);
    });
  }

  /// Changes the password and clears the mandatory change flag.
  ///
  /// Allowed while `must_change_password` is `true`; every other endpoint
  /// except `/user` and `/logout` is rejected by the backend until it is done.
  Future<void> changePassword(ChangePasswordRequest request) {
    return mapRequestErrors(() async {
      await _dio.post<Object?>(
        ApiEndpoints.changePassword,
        data: request.toJson(),
      );
    });
  }

  AuthSession _parseLoginResponse(Object? data) {
    try {
      return AuthSession.fromLoginResponse(data);
    } on FormatException {
      throw const AppException(kind: AppExceptionKind.invalidResponse);
    }
  }
}
