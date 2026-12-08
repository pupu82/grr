import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/api/report_api.dart';
import 'package:aaa/constants/app_enums.dart';
import 'package:aaa/model/report/report_export.dart';
import 'package:aaa/utils/app_exception.dart';

import '../helpers/stub_http_adapter.dart';

ReportApi _api(StubHandler handler) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/v1'))
    ..httpClientAdapter = StubHttpAdapter(handler);
  return ReportApi(dio);
}

Map<String, dynamic> _exportJson({
  String status = 'completed',
  Object? downloadUrl = 'https://api.example.test/api/v1/exports/e-1/download',
  Object? error,
}) {
  return <String, dynamic>{
    'data': <String, dynamic>{
      'id': 'e-1',
      'session_id': 's-1',
      'format': 'xlsx',
      'status': status,
      'file_name': 'aaa-evaluation-ses-2026-0001.xlsx',
      'download_url': ?downloadUrl,
      'error': ?error,
      'created_at': '2026-11-23T07:30:00+00:00',
      'completed_at': '2026-11-23T07:30:04+00:00',
    },
  };
}

void main() {
  group('ReportApi.queueExport', () {
    test(
      'posts the format to the session exports path and parses the export',
      () async {
        late RequestOptions captured;
        final api = _api((options) async {
          captured = options;
          return jsonResponse(
            _exportJson(status: 'pending', downloadUrl: null),
            statusCode: 202,
          );
        });

        final export = await api.queueExport('s-1', ReportExportFormat.xlsx);

        expect(captured.method, 'POST');
        expect(captured.path, '/sessions/s-1/exports');
        expect(captured.data, <String, dynamic>{'format': 'xlsx'});
        expect(export, isA<ReportExport>());
        expect(export.id, 'e-1');
        expect(export.sessionId, 's-1');
        expect(export.format, ReportExportFormat.xlsx);
        expect(export.status, ReportExportStatus.pending);
        expect(export.downloadUrl, isNull);
      },
    );

    test('sends the csv backend value unchanged', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(_exportJson(), statusCode: 202);
      });

      await api.queueExport('s-1', ReportExportFormat.csv);

      expect((captured.data as Map<String, dynamic>)['format'], 'csv');
    });
  });

  group('ReportApi.fetchExport', () {
    test('gets the export path and parses a terminal failure', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(
          _exportJson(
            status: 'failed',
            downloadUrl: null,
            error: 'queue job failed',
          ),
        );
      });

      final export = await api.fetchExport('e-1');

      expect(captured.method, 'GET');
      expect(captured.path, '/exports/e-1');
      expect(export.status, ReportExportStatus.failed);
      expect(export.error, 'queue job failed');
      expect(export.downloadUrl, isNull);
      expect(export.canOpen, isFalse);
    });

    test('maps a malformed payload to an invalid response error', () async {
      final api = _api((options) async {
        return jsonResponse(<String, dynamic>{'data': 'not an object'});
      });

      await expectLater(
        api.fetchExport('e-1'),
        throwsA(
          isA<AppException>().having(
            (error) => error.kind,
            'kind',
            AppExceptionKind.invalidResponse,
          ),
        ),
      );
    });

    test('preserves the backend error code on a forbidden response', () async {
      final api = _api((options) async {
        return jsonResponse(<String, dynamic>{
          'message': 'Not allowed.',
          'code': 'forbidden',
        }, statusCode: 403);
      });

      await expectLater(
        api.fetchExport('e-1'),
        throwsA(
          isA<AppException>()
              .having((error) => error.code, 'code', ErrorCode.forbidden)
              .having(
                (error) => error.kind,
                'kind',
                AppExceptionKind.forbidden,
              ),
        ),
      );
    });
  });

  group('ReportApi.downloadExport', () {
    test('downloads through the authenticated export endpoint', () async {
      RequestOptions? seen;
      final api = _api((options) async {
        seen = options;
        return ResponseBody.fromBytes(
          <int>[1, 2, 3],
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>['text/csv; charset=UTF-8'],
          },
        );
      });

      final bytes = await api.downloadExport('e-1');

      expect(seen?.method, 'GET');
      expect(seen?.path, '/exports/e-1/download');
      expect(seen?.responseType, ResponseType.bytes);
      expect(bytes, <int>[1, 2, 3]);
    });

    test('rejects an empty body as an invalid response', () async {
      final api = _api((options) async {
        return ResponseBody.fromBytes(const <int>[], 200);
      });

      await expectLater(
        api.downloadExport('e-1'),
        throwsA(
          isA<AppException>().having(
            (error) => error.kind,
            'kind',
            AppExceptionKind.invalidResponse,
          ),
        ),
      );
    });
  });
}
