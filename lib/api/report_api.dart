import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import '../model/report/report_export.dart';
import '../utils/app_exception.dart';
import '../utils/request.dart';

/// Evaluation export endpoints exposed by the Laravel API.
///
/// Admin and Manager only. The client queues an export, polls the returned UUID
/// and opens the backend-provided download URL. It never builds a download URL
/// from a hard-coded host and never reads or writes the generated file itself.
class ReportApi {
  ReportApi(this._dio);

  /// Shared Dio instance supplied by `ApiRequestClient`.
  final Dio _dio;

  /// Queues an export for one completed session. Returns a `pending` export.
  ///
  /// The backend returns `202`. Invalid formats or non-completed sessions are
  /// rejected with `422 validation_failed`; an inspector receives `403`.
  Future<ReportExport> queueExport(
    String sessionId,
    ReportExportFormat format,
  ) {
    return mapRequestErrors(() async {
      final response = await _dio.post<Object?>(
        ApiEndpoints.sessionExports(sessionId),
        data: <String, dynamic>{'format': format.apiValue},
      );
      return _parseExport(response.data);
    });
  }

  /// Polls one queued export until its status is terminal.
  Future<ReportExport> fetchExport(String exportId) {
    return mapRequestErrors(() async {
      final response = await _dio.get<Object?>(ApiEndpoints.export(exportId));
      return _parseExport(response.data);
    });
  }

  /// Downloads a completed export through the shared authenticated Dio client.
  ///
  /// The browser cannot be used because the download endpoint requires the
  /// Sanctum bearer token. The raw bytes are kept in memory only long enough to
  /// be written to the app's private storage.
  Future<Uint8List> downloadExport(String exportId) {
    return mapRequestErrors(() async {
      final response = await _dio.get<List<int>>(
        ApiEndpoints.exportDownload(exportId),
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        throw const AppException(kind: AppExceptionKind.invalidResponse);
      }
      return Uint8List.fromList(bytes);
    });
  }

  ReportExport _parseExport(Object? body) {
    try {
      return ReportExport.fromResponse(body);
    } on FormatException {
      throw const AppException(kind: AppExceptionKind.invalidResponse);
    }
  }
}
