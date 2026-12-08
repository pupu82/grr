import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/api/user_import_api.dart';
import 'package:aaa/generated/localization/app_localizations.dart';
import 'package:aaa/model/user/user_import.dart';
import 'package:aaa/pages/users/user_import_sheet.dart';
import 'package:aaa/store/users/user_import_store.dart';
import 'package:aaa/theme/app_theme.dart';
import 'package:aaa/utils/import_template_file_service.dart';
import 'package:provider/provider.dart';

class _FakeTemplateApi extends UserImportApi {
  _FakeTemplateApi({this.gate}) : super(Dio());

  ImportTemplateFormat? requestedFormat;
  Completer<void>? gate;

  @override
  Future<UserImportTemplateDownload> downloadTemplate(
    ImportTemplateFormat format,
  ) async {
    requestedFormat = format;
    await gate?.future;
    return UserImportTemplateDownload(
      fileName: 'user-import-template.${format.apiValue}',
      format: format,
      bytes: Uint8List.fromList(<int>[1, 2, 3]),
    );
  }
}

class _FakeFileService implements ImportTemplateFileService {
  @override
  Future<String> save(UserImportTemplateDownload download) async {
    return '/private/${download.fileName}';
  }

  @override
  Future<String> saveBytes(
    String fileName,
    Uint8List bytes, {
    required String directoryName,
  }) async => '/private/$directoryName/$fileName';

  @override
  Future<bool> open(String path) async => true;
}

Widget _app(UserImportStore store) {
  return ChangeNotifierProvider<UserImportStore>.value(
    value: store,
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: UserImportSheet()),
    ),
  );
}

void _useLargeSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 2200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('downloads the selected template format and shows feedback', (
    tester,
  ) async {
    _useLargeSurface(tester);
    final api = _FakeTemplateApi();
    final store = UserImportStore(api: api, fileService: _FakeFileService());

    await tester.pumpWidget(_app(store));
    await tester.pumpAndSettle();

    expect(find.text('Unduh templat'), findsWidgets);
    expect(find.text('Excel (.xlsx)'), findsOneWidget);
    expect(find.text('CSV (.csv)'), findsOneWidget);

    await tester.tap(find.text('CSV (.csv)'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Unduh templat'));
    await tester.pumpAndSettle();

    expect(api.requestedFormat, ImportTemplateFormat.csv);
    expect(
      find.text('Templat dibuka: user-import-template.csv'),
      findsOneWidget,
    );
  });

  testWidgets('keeps the download control disabled while busy', (tester) async {
    _useLargeSurface(tester);
    final gate = Completer<void>();
    final api = _FakeTemplateApi(gate: gate);
    final store = UserImportStore(api: api, fileService: _FakeFileService());

    await tester.pumpWidget(_app(store));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Unduh templat'));
    await tester.pump();

    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Unduh templat'),
    );
    expect(button.onPressed, isNull);

    gate.complete();
    await tester.pumpAndSettle();
    expect(api.requestedFormat, ImportTemplateFormat.xlsx);
  });
}
