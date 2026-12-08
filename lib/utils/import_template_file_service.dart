import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../model/user/user_import.dart';

/// Storage boundary for files downloaded through the authenticated Dio client.
///
/// Keeping this abstract makes [UserImportStore] testable without touching the
/// filesystem or the Android file-opening channel.
abstract interface class ImportTemplateFileService {
  /// Writes [download] inside the app's private storage and returns its path.
  Future<String> save(UserImportTemplateDownload download);

  /// Writes arbitrary downloaded bytes under [directoryName] in private
  /// storage. Exports use the same flow as import templates, but must not be
  /// stored in the template directory.
  Future<String> saveBytes(
    String fileName,
    Uint8List bytes, {
    required String directoryName,
  });

  /// Opens a saved file in a suitable external app.
  ///
  /// Returns `false` when Android has no handler or the channel is unavailable;
  /// the caller shows a generic localized message.
  Future<bool> open(String path);
}

/// Saves templates under the Android app-support `files/import_templates/`
/// directory exposed by the app's FileProvider.
class PlatformImportTemplateFileService implements ImportTemplateFileService {
  PlatformImportTemplateFileService({
    ApplicationDirectoryProvider? directoryProvider,
    TemplateBytesWriter? writer,
    TemplateFileOpener? opener,
  }) : _directoryProvider = directoryProvider ?? getApplicationSupportDirectory,
       _writer = writer ?? _writeBytes,
       _opener = opener ?? _openWithPlatform;

  /// Must match the `path` root in `res/xml/file_paths.xml`.
  static const String templateDirectoryName = 'import_templates';

  /// Must match the second `path` root in `res/xml/file_paths.xml`.
  static const String exportDirectoryName = 'report_exports';
  static const String channelName = 'com.taekwang.aaa/template_file';
  static const String openFileMethod = 'openFile';

  static const MethodChannel _channel = MethodChannel(channelName);

  final ApplicationDirectoryProvider _directoryProvider;
  final TemplateBytesWriter _writer;
  final TemplateFileOpener _opener;

  @override
  Future<String> save(UserImportTemplateDownload download) {
    return saveBytes(
      download.fileName,
      download.bytes,
      directoryName: templateDirectoryName,
    );
  }

  @override
  Future<String> saveBytes(
    String fileName,
    Uint8List bytes, {
    required String directoryName,
  }) async {
    final directory = await _directoryProvider();
    final target = Directory(
      '${directory.path}${Platform.pathSeparator}$directoryName',
    );
    if (!await target.exists()) {
      await target.create(recursive: true);
    }

    final safeName = _safeFileName(fileName);
    final file = File('${target.path}${Platform.pathSeparator}$safeName');
    await _writer(file.path, bytes);
    return file.path;
  }

  static String _safeFileName(String candidate) {
    final name = candidate.trim().split(RegExp(r'[\\/]')).last;
    final cleaned = name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    if (cleaned.isEmpty || cleaned == '.' || cleaned == '..') {
      return 'download.bin';
    }
    return cleaned;
  }

  @override
  Future<bool> open(String path) async {
    try {
      final opened = await _opener(path);
      return opened ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  static Future<void> _writeBytes(String path, Uint8List bytes) {
    return File(path).writeAsBytes(bytes, flush: true);
  }

  static Future<bool?> _openWithPlatform(String path) {
    return _channel.invokeMethod<bool>(openFileMethod, <String, dynamic>{
      'path': path,
    });
  }
}

/// Returns the writable application directory used for template downloads.
typedef ApplicationDirectoryProvider = Future<Directory> Function();

/// Writes downloaded bytes to [path].
typedef TemplateBytesWriter = Future<void> Function(
  String path,
  Uint8List bytes,
);

/// Requests that the platform open the file at [path].
typedef TemplateFileOpener = Future<bool?> Function(String path);
