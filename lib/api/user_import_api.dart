import 'dart:typed_data';

import 'package:dio/dio.dart';

// XFile is supplied transitively by file_picker. cross_file is not a direct
// dependency because this project does not add packages without approval.
// ignore: depend_on_referenced_packages
import 'package:cross_file/cross_file.dart' show XFile;

import '../constants/app_constants.dart';
import '../model/model_json.dart';
import '../model/user/user_import.dart';
import '../utils/app_exception.dart';
import '../utils/request.dart';

/// Spreadsheet import endpoints. All are Admin-only.
///
/// Laravel owns every validation rule and generates every temporary password.
/// The client only downloads the empty template, uploads a filled file, displays
/// the preview and applies it after confirmation.
class UserImportApi {
  UserImportApi(this._dio);

  final Dio _dio;

  /// Downloads the empty import template in [format].
  ///
  /// The endpoint returns raw file bytes, so the shared client's byte-safe
  /// error decoding maps backend `validation_failed` responses to the usual
  /// localized field errors.
  Future<UserImportTemplateDownload> downloadTemplate(
    ImportTemplateFormat format,
  ) {
    return mapRequestErrors(() async {
      final response = await _dio.get<List<int>>(
        ApiEndpoints.usersImportTemplate,
        queryParameters: <String, dynamic>{'format': format.apiValue},
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        throw const AppException(kind: AppExceptionKind.invalidResponse);
      }
      return UserImportTemplateDownload(
        fileName: _templateFileName(
          response.headers.value('content-disposition'),
          format,
        ),
        format: format,
        bytes: Uint8List.fromList(bytes),
      );
    });
  }

  String _templateFileName(String? disposition, ImportTemplateFormat format) {
    final fallback = 'user-import-template.${format.apiValue}';
    if (disposition == null || disposition.trim().isEmpty) {
      return fallback;
    }

    final encoded = RegExp(
      r"filename\*\s*=\s*UTF-8''([^;]+)",
      caseSensitive: false,
    ).firstMatch(disposition)?.group(1);
    if (encoded != null) {
      try {
        return _safeTemplateFileName(
          Uri.decodeComponent(encoded.trim()),
          format,
          fallback,
        );
      } on FormatException {
        // Fall through to the plain filename parameter.
      }
    }

    final plain = RegExp(
      r'filename\s*=\s*(?:"([^"]*)"|([^;]+))',
      caseSensitive: false,
    ).firstMatch(disposition);
    final candidate = plain?.group(1) ?? plain?.group(2);
    return _safeTemplateFileName(candidate ?? '', format, fallback);
  }

  String _safeTemplateFileName(
    String candidate,
    ImportTemplateFormat format,
    String fallback,
  ) {
    final name = candidate.trim().split(RegExp(r'[\\/]')).last;
    if (name.isEmpty || name == '.' || name == '..') {
      return fallback;
    }
    final cleaned = name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    if (!cleaned.toLowerCase().endsWith('.${format.apiValue}')) {
      return fallback;
    }
    return cleaned;
  }

  /// Uploads an `xlsx` or `csv` file as a multipart `file` field.
  ///
  /// Creates no account; the returned preview is short-lived on the server.
  Future<UserImportPreview> previewUserImport(XFile file) {
    return mapRequestErrors(() async {
      final form = FormData();
      form.files.add(
        MapEntry<String, MultipartFile>(
          'file',
          await MultipartFile.fromFile(file.path, filename: file.name),
        ),
      );
      final response = await _dio.post<Object?>(
        ApiEndpoints.usersImportPreview,
        data: form,
      );
      return _parsePreview(response.data);
    });
  }

  /// Applies a previously created preview and returns one-time passwords.
  Future<UserImportConfirmation> confirmUserImport(String batchId) {
    return mapRequestErrors(() async {
      final response = await _dio.post<Object?>(
        ApiEndpoints.usersImportConfirm(batchId),
      );
      return _parseConfirmation(response.data);
    });
  }

  UserImportPreview _parsePreview(Object? body) {
    try {
      final envelope = asJsonMap(body);
      if (envelope == null) {
        throw const FormatException('User import preview is not an object.');
      }
      final data = asJsonMap(envelope['data']);
      if (data == null) {
        throw const FormatException('User import preview has no data object.');
      }
      return UserImportPreview.fromJson(data);
    } on FormatException {
      throw const AppException(kind: AppExceptionKind.invalidResponse);
    }
  }

  UserImportConfirmation _parseConfirmation(Object? body) {
    try {
      final envelope = asJsonMap(body);
      if (envelope == null) {
        throw const FormatException(
          'User import confirmation is not an object.',
        );
      }
      final data = asJsonMap(envelope['data']);
      if (data == null) {
        throw const FormatException(
          'User import confirmation has no data object.',
        );
      }
      return UserImportConfirmation.fromJson(data);
    } on FormatException {
      throw const AppException(kind: AppExceptionKind.invalidResponse);
    }
  }
}
