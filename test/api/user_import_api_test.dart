import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/api/user_import_api.dart';
import 'package:aaa/constants/app_enums.dart';
import 'package:aaa/model/user/user_import.dart';
import 'package:aaa/utils/app_exception.dart';

// XFile is supplied transitively by file_picker.
// ignore: depend_on_referenced_packages
import 'package:cross_file/cross_file.dart' show XFile;

import '../helpers/stub_http_adapter.dart';

UserImportApi _api(StubHandler handler) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/v1'))
    ..httpClientAdapter = StubHttpAdapter(handler);
  return UserImportApi(dio);
}

Map<String, dynamic> _previewBody() {
  return <String, dynamic>{
    'data': <String, dynamic>{
      'id': 'batch-uuid-1',
      'filename': 'users.csv',
      'counts': <String, dynamic>{'create': 1, 'update': 0, 'skip': 0},
      'expires_at': '2026-11-23T11:30:00+00:00',
      'rows': <Map<String, dynamic>>[
        <String, dynamic>{
          'row': 2,
          'employee_code': 'EMP-1000',
          'name': 'Siti Inspector',
          'team_name': 'QC A',
          'reset_password': false,
          'action': 'create',
          'issues': <String>[],
          'team_id': 3,
          'user_id': null,
        },
      ],
    },
  };
}

Map<String, dynamic> _confirmationBody() {
  return <String, dynamic>{
    'data': <String, dynamic>{
      'import_batch_id': 'batch-uuid-1',
      'counts': <String, dynamic>{
        'created': 1,
        'updated': 0,
        'reset': 0,
        'skipped': 0,
      },
      'results': <Map<String, dynamic>>[
        <String, dynamic>{
          'row': 2,
          'employee_code': 'EMP-1000',
          'action': 'created',
          'issues': <String>[],
          'user': <String, dynamic>{
            'id': 'user-uuid-2',
            'employee_code': 'EMP-1000',
            'name': 'Siti Inspector',
          },
          'temporary_password': 'TempPass123!',
        },
      ],
    },
  };
}

void main() {
  late Directory tempDir;
  late XFile file;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('aaa-import-api-');
    final path = '${tempDir.path}${Platform.pathSeparator}users.csv';
    File(
      path,
    ).writeAsStringSync('employee_code,name,team_name\nEMP-1000,Siti,QC A\n');
    file = XFile(path);
  });

  tearDown(() {
    try {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    } on PathAccessException {
      // On Windows the multipart stream may still hold the file open until the
      // test process ends. A leaked temp file is preferable to a flaky test.
    }
  });

  group('UserImportApi.downloadTemplate', () {
    test(
      'gets raw bytes and parses the Content-Disposition filename',
      () async {
        late RequestOptions captured;
        final api = _api((options) async {
          captured = options;
          return bytesResponse(
            utf8.encode('template-bytes'),
            headers: <String, List<String>>{
              'content-disposition': <String>[
                'attachment; filename="users-import.xlsx"',
              ],
            },
          );
        });

        final result = await api.downloadTemplate(ImportTemplateFormat.xlsx);

        expect(captured.method, 'GET');
        expect(captured.uri.path, '/api/v1/users/import/template');
        expect(captured.queryParameters, <String, dynamic>{'format': 'xlsx'});
        expect(captured.responseType, ResponseType.bytes);
        expect(String.fromCharCodes(result.bytes), 'template-bytes');
        expect(result.fileName, 'users-import.xlsx');
        expect(result.format, ImportTemplateFormat.xlsx);
      },
    );

    test('sends csv unchanged and falls back to a generic filename', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return bytesResponse(utf8.encode('id,name\n'));
      });

      final result = await api.downloadTemplate(ImportTemplateFormat.csv);

      expect(captured.queryParameters, <String, dynamic>{'format': 'csv'});
      expect(result.fileName, 'user-import-template.csv');
      expect(result.format, ImportTemplateFormat.csv);
    });

    test(
      'rejects a file name that does not match the requested format',
      () async {
        final api = _api((options) async {
          return bytesResponse(
            utf8.encode('bytes'),
            headers: <String, List<String>>{
              'content-disposition': <String>[
                'attachment; filename="template.xlsx"',
              ],
            },
          );
        });

        final result = await api.downloadTemplate(ImportTemplateFormat.csv);

        expect(result.fileName, 'user-import-template.csv');
      },
    );

    test('maps byte-body validation errors to backend field errors', () async {
      final api = _api((options) async {
        return bytesResponse(
          utf8.encode(
            jsonEncode(<String, dynamic>{
              'code': 'validation_failed',
              'message': 'Unsupported format.',
              'errors': <String, dynamic>{
                'format': <String>['The selected format is invalid.'],
              },
            }),
          ),
          statusCode: 422,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      });

      await expectLater(
        api.downloadTemplate(ImportTemplateFormat.csv),
        throwsA(
          isA<AppException>()
              .having((error) => error.code, 'code', ErrorCode.validationFailed)
              .having(
                (error) => error.fieldErrors['format'],
                'format error',
                'The selected format is invalid.',
              ),
        ),
      );
    });

    test('maps an empty body to invalidResponse', () async {
      final api = _api((options) async => bytesResponse(const <int>[]));

      await expectLater(
        api.downloadTemplate(ImportTemplateFormat.xlsx),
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

  group('UserImportApi.previewUserImport', () {
    test(
      'sends the file as multipart field "file" and parses the preview',
      () async {
        late RequestOptions captured;
        final api = _api((options) async {
          captured = options;
          return jsonResponse(_previewBody());
        });

        final result = await api.previewUserImport(file);

        expect(captured.method, 'POST');
        expect(captured.uri.path, '/api/v1/users/import/preview');
        expect(captured.data, isA<FormData>());
        final form = captured.data as FormData;
        expect(form.fields, isEmpty);
        expect(form.files, hasLength(1));
        expect(form.files.single.key, 'file');
        expect(form.files.single.value.filename, 'users.csv');
        expect(result, isA<UserImportPreview>());
        expect(result.id, 'batch-uuid-1');
        expect(result.counts.create, 1);
        expect(result.rows.single.action, UserImportPreviewAction.create);
        expect(result.rows.single.issues, isEmpty);
      },
    );

    test('maps malformed responses to invalidResponse', () async {
      final api = _api((options) async {
        return jsonResponse(<String, dynamic>{'unexpected': true});
      });

      await expectLater(
        api.previewUserImport(file),
        throwsA(
          isA<AppException>().having(
            (error) => error.kind,
            'kind',
            AppExceptionKind.invalidResponse,
          ),
        ),
      );
    });

    test('maps backend error codes without using the message', () async {
      final api = _api((options) async {
        return jsonResponse(<String, dynamic>{
          'message': 'The file is invalid.',
          'code': 'validation_failed',
          'errors': <String, dynamic>{
            'file': <String>['The file field is invalid.'],
          },
        }, statusCode: 422);
      });

      await expectLater(
        api.previewUserImport(file),
        throwsA(
          isA<AppException>()
              .having((error) => error.code, 'code', ErrorCode.validationFailed)
              .having(
                (error) => error.kind,
                'kind',
                AppExceptionKind.validation,
              )
              .having(
                (error) => error.fieldErrors['file'],
                'file error',
                'The file field is invalid.',
              ),
        ),
      );
    });
  });

  group('UserImportApi.confirmUserImport', () {
    test('posts to the confirm path and parses typed results', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(_confirmationBody());
      });

      final result = await api.confirmUserImport('batch-uuid-1');

      expect(captured.method, 'POST');
      expect(captured.uri.path, '/api/v1/users/import/batch-uuid-1/confirm');
      expect(result, isA<UserImportConfirmation>());
      expect(result.importBatchId, 'batch-uuid-1');
      expect(result.counts.created, 1);
      expect(result.results.single.action, UserImportConfirmAction.created);
      expect(result.results.single.user!.uuid, 'user-uuid-2');
      expect(result.results.single.temporaryPassword, 'TempPass123!');
    });

    test('encodes the batch id used in the path', () async {
      late RequestOptions captured;
      final api = _api((options) async {
        captured = options;
        return jsonResponse(_confirmationBody());
      });

      await api.confirmUserImport('batch/with~chars');

      expect(
        captured.uri.path,
        '/api/v1/users/import/batch%2Fwith~chars/confirm',
      );
    });

    test('maps malformed responses to invalidResponse', () async {
      final api = _api((options) async {
        return jsonResponse(<String, dynamic>{'data': <String, dynamic>{}});
      });

      await expectLater(
        api.confirmUserImport('batch-uuid-1'),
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
