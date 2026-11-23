import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grr/api/report_api.dart';
import 'package:grr/generated/localization/app_localizations.dart';
import 'package:grr/model/report/report_export.dart';
import 'package:grr/model/user/user_import.dart';
import 'package:grr/pages/reports/report_export_sheet.dart';
import 'package:grr/store/reports/report_export_store.dart';
import 'package:grr/theme/app_theme.dart';
import 'package:grr/utils/import_template_file_service.dart';
import 'package:provider/provider.dart';

class _FakeReportApi extends ReportApi {
  _FakeReportApi() : super(Dio());
}

class _FakeFileService implements ImportTemplateFileService {
  @override
  Future<String> save(UserImportTemplateDownload download) async => '/tmp/x';

  @override
  Future<String> saveBytes(
    String fileName,
    Uint8List bytes, {
    required String directoryName,
  }) async => '/tmp/$fileName';

  @override
  Future<bool> open(String path) async => true;
}

/// A stopped store: the polling behaviour itself is covered by the store tests.
class _StoppedStore extends ReportExportStore {
  _StoppedStore()
    : super(api: _FakeReportApi(), fileService: _FakeFileService());

  @override
  ReportExport? get export => _processing;

  @override
  bool get pollLimitReached => true;

  @override
  bool get isPolling => false;

  @override
  bool get isQueueing => false;

  static final ReportExport _processing = ReportExport.fromResponse(
    <String, dynamic>{
      'data': <String, dynamic>{
        'id': 'e-1',
        'session_id': 's-1',
        'format': 'csv',
        'status': 'processing',
        'file_name': 'grr-evaluation-ses-2026-0001.csv',
        'created_at': '2026-11-23T07:30:00+00:00',
      },
    },
  );
}

Widget _app(ReportExportStore store) {
  return ChangeNotifierProvider<ReportExportStore>.value(
    value: store,
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: ReportExportSheet(sessionId: 's-1')),
    ),
  );
}

void main() {
  testWidgets('shows a retry hint when polling stops at its limit', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(_StoppedStore()));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Pemeriksaan status dihentikan setelah batas polling. Gunakan "Perbarui status" untuk mencoba lagi.',
      ),
      findsOneWidget,
    );
  });
}
