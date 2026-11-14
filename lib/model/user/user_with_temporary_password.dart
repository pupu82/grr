import 'package:flutter/foundation.dart';

import '../model_json.dart';
import 'user.dart';

/// User plus the one-time temporary password returned by the backend.
///
/// The password exists only for the response that created or reset it. It must
/// never be persisted, logged or sent anywhere else, so this value is handed
/// straight to a one-time dialog and then discarded.
@immutable
class UserWithTemporaryPassword {
  const UserWithTemporaryPassword({
    required this.user,
    required this.temporaryPassword,
  });

  /// Parses the `{"data": {...}, "temporary_password": "..."}` envelope.
  factory UserWithTemporaryPassword.fromJson(Object? body) {
    final envelope = asJsonMap(body);
    if (envelope == null) {
      throw const FormatException(
        'Temporary password response is not an object.',
      );
    }

    final data = asJsonMap(envelope['data']);
    if (data == null) {
      throw const FormatException(
        'Temporary password response has no data object.',
      );
    }

    final temporaryPassword = readString(envelope, 'temporary_password');
    if (temporaryPassword == null) {
      throw const FormatException(
        'Temporary password response is missing "temporary_password".',
      );
    }

    return UserWithTemporaryPassword(
      user: User.fromJson(data),
      temporaryPassword: temporaryPassword,
    );
  }

  final User user;
  final String temporaryPassword;

  /// Keeps the password out of logs even if the value is printed by mistake.
  @override
  String toString() => 'UserWithTemporaryPassword(user: ${user.uuid})';
}
