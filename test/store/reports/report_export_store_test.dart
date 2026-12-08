import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/api/report_api.dart';
import 'package:aaa/constants/app_enums.dart';
import 'package:aaa/model/report/report_export.dart';
import 'package:aaa/model/user/user_import.dart';
import 'package:aaa/store/reports/report_export_store.dart';
import 'package:aaa/utils/app_exception.dart';
import 'package:aaa/utils/import_template_file_service.dart';

class _FakeReportApi extends ReportApi {
  _FakeReportApi() : super(Dio());

  final List<String> calls = <String>[];
  final List<ReportExport> queueResults = <ReportExport>[];
  final List<ReportExport> pollResults = <ReportExport>[];
  Object? errorToThrow;
  Completer<ReportExport>? queueGate;

  @override
  Future<ReportExport> queueExport(
    String sessionId,
    ReportExportFormat format,
  ) async {
    calls.add('queue:$sessionId:${format.apiValue}');
    final failure = errorToThrow;
    if (failure != null) {
      throw failure;
    }
    final gate = queueGate;
    if (gate != null) {
      queueGate = null;
      return gate.future;
    }
    return queueResults.isEmpty
        ? _export('completed')
        : queueResults.removeAt(0);
  }

  @override
  Future<ReportExport> fetchExport(String exportId) async {
    calls.add('poll:$exportId');
    final failure = errorToThrow;
    if (failure != null) {
      throw failure;
    }
    return pollResults.isEmpty ? _export('completed') : pollResults.removeAt(0);
  }

  @override
  Future<Uint8List> downloadExport(String exportId) async {
    calls.add('download:$exportId');
    final failure = errorToThrow;
    if (failure != null) {
      throw failure;
    }
    return Uint8List.fromList(<int>[1, 2, 3]);
  }
}

class _FakeFileService implements ImportTemplateFileService {
  final List<String> calls = <String>[];
  bool openResult = true;

  @override
  Future<String> save(UserImportTemplateDownload download) async {
    calls.add('save:${download.fileName}');
    return '/private/${download.fileName}';
  }

  @override
  Future<String> saveBytes(
    String fileName,
    Uint8List bytes, {
    required String directoryName,
  }) async {
    calls.add('saveBytes:$directoryName/$fileName:${bytes.length}');
    return '/private/$directoryName/$fileName';
  }

  @override
  Future<bool> open(String path) async {
    calls.add('open:$path');
    return openResult;
  }
}

ReportExport _export(String status) {
  return ReportExport.fromResponse(<String, dynamic>{
    'data': <String, dynamic>{
      'id': 'e-1',
      'session_id': 's-1',
      'format': 'csv',
      'status': status,
      'file_name': 'aaa-evaluation-ses-2026-0001.csv',
      if (status == 'completed')
        'download_url': 'https://api.example.test/api/v1/exports/e-1/download',
      'created_at': '2026-11-23T07:30:00+00:00',
    },
  });
}

/// Waits for a short polling timer without depending on wall-clock estimates.
Future<void> _waitFor(bool Function() condition) async {
  for (var attempt = 0; attempt < 100 && !condition(); attempt++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  expect(condition(), isTrue, reason: 'Timed out waiting for store state.');
}

ReportExportStore _store(
  _FakeReportApi api, {
  int maxPolls = 150,
  ImportTemplateFileService? fileService,
}) {
  return ReportExportStore(
    api: api,
    fileService: fileService ?? _FakeFileService(),
    pollInterval: const Duration(milliseconds: 20),
    maxPolls: maxPolls,
  );
}

void main() {
  group('ReportExportStore.queue', () {
    test('polls after queueing until a terminal status is reached', () async {
      final api = _FakeReportApi()
        ..queueResults.add(_export('pending'))
        ..pollResults.addAll(<ReportExport>[
          _export('processing'),
          _export('failed'),
        ]);
      final store = _store(api);

      final queued = store.queue('s-1', ReportExportFormat.csv);

      await _waitFor(() => api.calls.isNotEmpty);
      expect(store.isQueueing, isFalse);
      expect(store.isPolling, isTrue);
      expect(store.export?.status, ReportExportStatus.pending);
      expect(api.calls.first, 'queue:s-1:csv');

      await _waitFor(() => api.calls.length >= 2);
      expect(store.export?.status, ReportExportStatus.processing);

      await _waitFor(() => store.isTerminal);
      await queued;
      expect(store.export?.status, ReportExportStatus.failed);
      expect(store.isPolling, isFalse);
      expect(store.isTerminal, isTrue);
      expect(api.calls, hasLength(3));

      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(api.calls, hasLength(3));
      store.dispose();
    });

    test('ignores a second queue while one is in flight', () async {
      final gate = Completer<ReportExport>();
      final api = _FakeReportApi()..queueGate = gate;
      final store = _store(api);

      final first = store.queue('s-1', ReportExportFormat.xlsx);
      await store.queue('s-1', ReportExportFormat.xlsx);

      expect(api.calls, <String>['queue:s-1:xlsx']);
      expect(store.isQueueing, isTrue);

      gate.complete(_export('completed'));
      await first;

      expect(store.isQueueing, isFalse);
      expect(store.export?.status, ReportExportStatus.completed);
      store.dispose();
    });

    test('exposes an expected backend error as state', () async {
      final api = _FakeReportApi()
        ..errorToThrow = const AppException(
          kind: AppExceptionKind.forbidden,
          code: ErrorCode.forbidden,
        );
      final store = _store(api);

      await store.queue('s-1', ReportExportFormat.xlsx);

      expect(store.error?.code, ErrorCode.forbidden);
      expect(store.isQueueing, isFalse);
      expect(store.export, isNull);
      store.dispose();
    });

    test('does not swallow unexpected exceptions', () async {
      final api = _FakeReportApi()..errorToThrow = StateError('boom');
      final store = _store(api);

      await expectLater(
        store.queue('s-1', ReportExportFormat.xlsx),
        throwsA(isA<StateError>()),
      );

      expect(store.isQueueing, isFalse);
      store.dispose();
    });
  });

  group('ReportExportStore.refresh', () {
    test('fetches one export and exposes its backend download URI', () async {
      final api = _FakeReportApi();
      final store = _store(api);

      await store.refresh('e-1');

      expect(api.calls, <String>['poll:e-1']);
      expect(store.exportId, 'e-1');
      expect(store.export?.status, ReportExportStatus.completed);
      expect(store.isPolling, isFalse);
      expect(store.canDownload, isTrue);
      store.dispose();
    });

    test('does not swallow unexpected polling exceptions', () async {
      final api = _FakeReportApi()..errorToThrow = StateError('poll failed');
      final store = _store(api);

      await expectLater(store.refresh('e-1'), throwsA(isA<StateError>()));

      expect(store.isPolling, isFalse);
      store.dispose();
    });
  });

  group('ReportExportStore polling limits', () {
    test('stops polling when the backend returns an unknown status', () async {
      final api = _FakeReportApi()..pollResults.add(_export('unknown'));
      final store = _store(api);

      await store.refresh('e-1');
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(api.calls, <String>['poll:e-1']);
      expect(store.export?.status, isNull);
      expect(store.isPolling, isFalse);
      expect(store.pollLimitReached, isFalse);
      store.dispose();
    });

    test(
      'stops after the poll limit when status never becomes terminal',
      () async {
        final api = _FakeReportApi()
          ..queueResults.add(_export('pending'))
          ..pollResults.addAll(
            List<ReportExport>.generate(5, (_) => _export('processing')),
          );
        final store = _store(api, maxPolls: 3);

        final queued = store.queue('s-1', ReportExportFormat.csv);
        await _waitFor(() => store.pollLimitReached);
        await queued;

        expect(api.calls, hasLength(4));
        expect(api.calls.first, 'queue:s-1:csv');
        expect(store.export?.status, ReportExportStatus.processing);
        expect(store.isPolling, isFalse);
        expect(store.pollLimitReached, isTrue);

        await Future<void>.delayed(const Duration(milliseconds: 100));
        expect(api.calls, hasLength(4));
        store.dispose();
      },
    );

    test('refresh clears the previous poll limit', () async {
      final api = _FakeReportApi()
        ..queueResults.add(_export('pending'))
        ..pollResults.addAll(
          List<ReportExport>.generate(2, (_) => _export('processing')),
        );
      final store = _store(api, maxPolls: 2);

      final queued = store.queue('s-1', ReportExportFormat.csv);
      await _waitFor(() => store.pollLimitReached);
      await queued;
      expect(store.pollLimitReached, isTrue);

      await store.refresh('e-1');

      expect(store.pollLimitReached, isFalse);
      expect(store.export?.status, ReportExportStatus.completed);
      expect(store.isPolling, isFalse);
      store.dispose();
    });
  });

  group('ReportExportStore.download', () {
    test(
      'downloads through Dio, saves privately, and opens the file',
      () async {
        final api = _FakeReportApi();
        final files = _FakeFileService();
        final store = _store(api, fileService: files);

        await store.refresh('e-1');
        final opened = await store.downloadAndOpen();

        expect(opened, isTrue);
        expect(api.calls, contains('download:e-1'));
        expect(
          files.calls,
          contains(
            'saveBytes:report_exports/aaa-evaluation-ses-2026-0001.csv:3',
          ),
        );
        expect(
          files.calls,
          contains(
            'open:/private/report_exports/aaa-evaluation-ses-2026-0001.csv',
          ),
        );
        expect(store.isDownloading, isFalse);
        store.dispose();
      },
    );

    test('reports a missing platform handler without throwing', () async {
      final api = _FakeReportApi();
      final files = _FakeFileService()..openResult = false;
      final store = _store(api, fileService: files);

      await store.refresh('e-1');
      final opened = await store.downloadAndOpen();

      expect(opened, isFalse);
      expect(store.error, isNull);
      expect(store.isDownloading, isFalse);
      store.dispose();
    });
  });

  group('ReportExportStore lifecycle', () {
    test('clear cancels polling and resets the state', () async {
      final api = _FakeReportApi()..queueResults.add(_export('pending'));
      final store = _store(api);

      final queued = store.queue('s-1', ReportExportFormat.xlsx);
      await _waitFor(() => api.calls.isNotEmpty);
      expect(store.isPolling, isTrue);

      store.clear();

      expect(store.isPolling, isFalse);
      expect(store.isBusy, isFalse);
      expect(store.export, isNull);
      expect(store.exportId, isNull);
      expect(store.error, isNull);

      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(api.calls, hasLength(1));
      await queued;
      store.dispose();
    });

    test('dispose cancels polling', () async {
      final api = _FakeReportApi()..queueResults.add(_export('pending'));
      final store = _store(api);

      final queued = store.queue('s-1', ReportExportFormat.xlsx);
      await _waitFor(() => api.calls.isNotEmpty);
      store.dispose();

      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(api.calls, hasLength(1));
      await queued;
    });
  });
}
