import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grr/api/user_import_api.dart';
import 'package:grr/constants/app_enums.dart';
import 'package:grr/model/user/user_import.dart';
import 'package:grr/store/users/user_import_store.dart';
import 'package:grr/utils/app_exception.dart';
import 'package:grr/utils/import_template_file_service.dart';

// XFile is supplied transitively by file_picker.
// ignore: depend_on_referenced_packages
import 'package:cross_file/cross_file.dart' show XFile;

import '../../helpers/stub_http_adapter.dart';

UserImportStore _store(StubHandler handler) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/v1'))
    ..httpClientAdapter = StubHttpAdapter(handler);
  return UserImportStore(api: UserImportApi(dio));
}

UserImportStore _storeWithFileService(
  StubHandler handler,
  ImportTemplateFileService fileService,
) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test/api/v1'))
    ..httpClientAdapter = StubHttpAdapter(handler);
  return UserImportStore(api: UserImportApi(dio), fileService: fileService);
}

class _FakeTemplateFileService implements ImportTemplateFileService {
  _FakeTemplateFileService({this.openResult = true, this.saveError});

  final bool openResult;
  final Object? saveError;
  final saved = <UserImportTemplateDownload>[];
  final openedPaths = <String>[];

  @override
  Future<String> save(UserImportTemplateDownload download) async {
    if (saveError != null) {
      throw saveError!;
    }
    saved.add(download);
    return '/private/${download.fileName}';
  }

  @override
  Future<String> saveBytes(
    String fileName,
    Uint8List bytes, {
    required String directoryName,
  }) async {
    return '/private/$directoryName/$fileName';
  }

  @override
  Future<bool> open(String path) async {
    openedPaths.add(path);
    return openResult;
  }
}

ResponseBody _templateResponse() {
  return bytesResponse(
    Uint8List.fromList(<int>[1, 2, 3]),
    headers: <String, List<String>>{
      'content-disposition': <String>[
        'attachment; filename="users-import.xlsx"',
      ],
    },
  );
}

/// API substitute that throws a non-[AppException] to prove the store does not
/// swallow unexpected failures.
class _ThrowingUserImportApi extends UserImportApi {
  _ThrowingUserImportApi() : super(Dio());

  @override
  Future<UserImportPreview> previewUserImport(XFile file) async {
    throw StateError('unexpected transport failure');
  }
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
          'action': 'create',
          'issues': <String>[],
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
    tempDir = Directory.systemTemp.createTempSync('grr-import-store-');
    final path = '${tempDir.path}${Platform.pathSeparator}users.csv';
    File(path).writeAsStringSync('employee_code,name,team_name\n');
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

  group('UserImportStore.downloadTemplate', () {
    test('saves, opens and exposes the downloaded template', () async {
      final fileService = _FakeTemplateFileService();
      final store = _storeWithFileService(
        (options) async => _templateResponse(),
        fileService,
      );

      await store.downloadTemplate(ImportTemplateFormat.xlsx);

      expect(fileService.saved.single.fileName, 'users-import.xlsx');
      expect(fileService.saved.single.format, ImportTemplateFormat.xlsx);
      expect(fileService.openedPaths, <String>['/private/users-import.xlsx']);
      expect(store.templateFileName, 'users-import.xlsx');
      expect(store.isDownloadingTemplate, isFalse);
      expect(store.error, isNull);
    });

    test('reports a failed file open as an unexpected error', () async {
      final fileService = _FakeTemplateFileService(openResult: false);
      final store = _storeWithFileService(
        (options) async => _templateResponse(),
        fileService,
      );

      await expectLater(
        store.downloadTemplate(ImportTemplateFormat.xlsx),
        throwsA(
          isA<AppException>().having(
            (error) => error.kind,
            'kind',
            AppExceptionKind.unknown,
          ),
        ),
      );

      expect(store.error?.kind, AppExceptionKind.unknown);
      expect(store.templateFileName, isNull);
      expect(store.isDownloadingTemplate, isFalse);
    });

    test('preserves backend errors and resets loading', () async {
      final fileService = _FakeTemplateFileService();
      final store = _storeWithFileService((options) async {
        return jsonResponse(<String, dynamic>{
          'code': 'forbidden',
          'message': 'Forbidden.',
        }, statusCode: 403);
      }, fileService);

      await expectLater(
        store.downloadTemplate(ImportTemplateFormat.csv),
        throwsA(
          isA<AppException>().having(
            (error) => error.code,
            'code',
            ErrorCode.forbidden,
          ),
        ),
      );

      expect(store.error?.code, ErrorCode.forbidden);
      expect(fileService.saved, isEmpty);
      expect(store.isDownloadingTemplate, isFalse);
    });

    test('rejects a duplicate download while one is in flight', () async {
      final completer = Completer<ResponseBody>();
      var calls = 0;
      final fileService = _FakeTemplateFileService();
      final store = _storeWithFileService((options) async {
        calls++;
        return completer.future;
      }, fileService);

      final first = store.downloadTemplate(ImportTemplateFormat.csv);
      expect(store.isDownloadingTemplate, isTrue);

      await expectLater(
        store.downloadTemplate(ImportTemplateFormat.xlsx),
        throwsA(isA<AppException>()),
      );

      completer.complete(_templateResponse());
      await first;

      expect(calls, 1);
      expect(fileService.saved, hasLength(1));
      expect(store.isDownloadingTemplate, isFalse);
    });

    test('wraps an unexpected file-system failure', () async {
      final fileService = _FakeTemplateFileService(
        saveError: StateError('disk failure'),
      );
      final store = _storeWithFileService(
        (options) async => _templateResponse(),
        fileService,
      );

      await expectLater(
        store.downloadTemplate(ImportTemplateFormat.xlsx),
        throwsA(
          isA<AppException>().having(
            (error) => error.kind,
            'kind',
            AppExceptionKind.unknown,
          ),
        ),
      );

      expect(store.error?.kind, AppExceptionKind.unknown);
      expect(store.isDownloadingTemplate, isFalse);
    });
  });

  group('UserImportStore.preview', () {
    test('exposes loading and success state with a typed preview', () async {
      final store = _store((options) async => jsonResponse(_previewBody()));
      final notifications = <int>[];
      store.addListener(() => notifications.add(notifications.length + 1));

      final result = await store.preview(file);

      expect(result.id, 'batch-uuid-1');
      expect(store.previewResult, same(result));
      expect(store.previewResult!.rows.single.employeeCode, 'EMP-1000');
      expect(store.selectedFileName, 'users.csv');
      expect(store.isPreviewing, isFalse);
      expect(store.error, isNull);
      expect(notifications.length, greaterThanOrEqualTo(2));
    });

    test(
      'rejects a duplicate submission while a preview is in flight',
      () async {
        final completer = Completer<ResponseBody>();
        var calls = 0;
        final store = _store((options) async {
          calls++;
          return completer.future;
        });

        final first = store.preview(file);
        expect(store.isPreviewing, isTrue);

        await expectLater(
          store.preview(file),
          throwsA(
            isA<AppException>().having(
              (error) => error.kind,
              'kind',
              AppExceptionKind.unknown,
            ),
          ),
        );

        completer.complete(jsonResponse(_previewBody()));
        await first;

        expect(calls, 1);
        expect(store.isPreviewing, isFalse);
        expect(store.previewResult, isNotNull);
      },
    );

    test('keeps the error state and rethrows a backend failure', () async {
      final store = _store((options) async {
        return jsonResponse(<String, dynamic>{
          'message': 'Forbidden.',
          'code': 'forbidden',
        }, statusCode: 403);
      });

      await expectLater(
        store.preview(file),
        throwsA(
          isA<AppException>().having(
            (error) => error.code,
            'code',
            ErrorCode.forbidden,
          ),
        ),
      );

      expect(store.error?.code, ErrorCode.forbidden);
      expect(store.previewResult, isNull);
      expect(store.isPreviewing, isFalse);
    });

    test('does not swallow unexpected exceptions and resets loading', () async {
      final store = UserImportStore(api: _ThrowingUserImportApi());

      await expectLater(store.preview(file), throwsA(isA<StateError>()));

      expect(store.isPreviewing, isFalse);
      expect(store.previewResult, isNull);
    });
  });

  group('UserImportStore.confirm', () {
    test(
      'uses the preview id and exposes typed confirmation results',
      () async {
        final requests = <RequestOptions>[];
        final store = _store((options) async {
          requests.add(options);
          if (options.path.contains('/preview')) {
            return jsonResponse(_previewBody());
          }
          return jsonResponse(_confirmationBody());
        });

        await store.preview(file);
        final result = await store.confirm();

        expect(
          requests.last.uri.path,
          '/api/v1/users/import/batch-uuid-1/confirm',
        );
        expect(store.confirmation, same(result));
        expect(
          store.confirmation!.results.single.temporaryPassword,
          'TempPass123!',
        );
        expect(store.isConfirming, isFalse);
        expect(store.error, isNull);
      },
    );

    test('rejects confirmation without a preview', () async {
      final store = _store(
        (options) async => jsonResponse(_confirmationBody()),
      );

      await expectLater(store.confirm(), throwsA(isA<AppException>()));
    });

    test('rejects a duplicate confirmation while one is in flight', () async {
      final completer = Completer<ResponseBody>();
      var calls = 0;
      final store = _store((options) async {
        if (options.path.contains('/preview')) {
          return jsonResponse(_previewBody());
        }
        calls++;
        return completer.future;
      });
      await store.preview(file);

      final first = store.confirm();
      expect(store.isConfirming, isTrue);

      await expectLater(store.confirm(), throwsA(isA<AppException>()));

      completer.complete(jsonResponse(_confirmationBody()));
      await first;

      expect(calls, 1);
      expect(store.isConfirming, isFalse);
      expect(store.confirmation, isNotNull);
    });
  });

  group('UserImportStore.clear', () {
    test('discards preview, results, temporary passwords and flags', () async {
      final store = _store((options) async {
        if (options.path.contains('/preview')) {
          return jsonResponse(_previewBody());
        }
        return jsonResponse(_confirmationBody());
      });
      await store.preview(file);
      await store.confirm();
      expect(store.confirmation!.results.single.temporaryPassword, isNotNull);

      store.clear();

      expect(store.previewResult, isNull);
      expect(store.confirmation, isNull);
      expect(store.error, isNull);
      expect(store.selectedFileName, isNull);
      expect(store.isPreviewing, isFalse);
      expect(store.isConfirming, isFalse);
    });

    test('discards the last downloaded template state', () async {
      final store = _storeWithFileService(
        (options) async => _templateResponse(),
        _FakeTemplateFileService(),
      );
      await store.downloadTemplate(ImportTemplateFormat.csv);
      expect(store.templateFileName, isNotNull);

      store.clear();

      expect(store.templateFileName, isNull);
      expect(store.isDownloadingTemplate, isFalse);
    });
  });
}
