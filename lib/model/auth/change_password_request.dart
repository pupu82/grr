import 'package:flutter/foundation.dart';

/// Password-change payload.
///
/// Matches the `POST /password` body in the API contract. The current password
/// is required so a stolen token cannot silently take over the account.
@immutable
class ChangePasswordRequest {
  const ChangePasswordRequest({
    required this.currentPassword,
    required this.password,
    required this.passwordConfirmation,
  });

  final String currentPassword;
  final String password;
  final String passwordConfirmation;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'current_password': currentPassword,
      'password': password,
      'password_confirmation': passwordConfirmation,
    };
  }
}
