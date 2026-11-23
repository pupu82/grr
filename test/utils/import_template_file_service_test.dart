import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grr/model/user/user_import.dart';
import 'package:grr/utils/import_template_file_service.dart';

void main() {
  late Directory baseDir;
  late UserImportTemplateDownload download;

  setUp(() {
    baseDir = Directory.systemTemp.createTempSync('grr-template-service-');
    download = UserImportTemplateDownload(
      fileName: 'users-import.csv',
      format: ImportTemplateFormat.csv,
      bytes: Uint8List.fromList(<int>[1, 2, 3, 4]),
    );
  });

  tearDown(() {
    if (baseDir.existsSync()) {
      baseDir.deleteSync(recursive: true);
    }
  });

  test('saves bytes under import_templates in private storage', () async {
    final service = PlatformImportTemplateFileService(
      directoryProvider: () async => baseDir,
    );

    final path = await service.save(download);
    final file = File(path);

    expect(
      path,
      endsWith(
        '${Platform.pathSeparator}import_templates'
        '${Platform.pathSeparator}users-import.csv',
      ),
    );
    expect(await file.exists(), isTrue);
    expect(await file.readAsBytes(), download.bytes);
  });

  test('creates the template directory when it is missing', () async {
    final templateDir = Directory(
      '${baseDir.path}${Platform.pathSeparator}import_templates',
    );
    expect(templateDir.existsSync(), isFalse);

    await PlatformImportTemplateFileService(
      directoryProvider: () async => baseDir,
    ).save(download);

    expect(templateDir.existsSync(), isTrue);
  });

  test('open delegates to the injected opener', () async {
    final paths = <String>[];
    final service = PlatformImportTemplateFileService(
      opener: (path) async {
        paths.add(path);
        return true;
      },
    );

    expect(await service.open('/private/template.xlsx'), isTrue);
    expect(paths, <String>['/private/template.xlsx']);
  });

  test('unavailable platform handlers report a failed open', () async {
    final service = PlatformImportTemplateFileService(
      opener: (path) async => false,
    );

    expect(await service.open('/private/template.csv'), isFalse);
  });

  test('missing platform channel reports a failed open', () async {
    final service = PlatformImportTemplateFileService(
      opener: (path) async => throw MissingPluginException('no channel'),
    );

    expect(await service.open('/private/template.csv'), isFalse);
  });
}
