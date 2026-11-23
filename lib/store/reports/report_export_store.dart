import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../api/report_api.dart';
import '../../model/report/report_export.dart';
import '../../utils/app_exception.dart';
import '../../utils/import_template_file_service.dart';

/// Coordinates queueing and polling of evaluation exports.
///
/// The store holds only the backend response and explicit request states. It
/// never calculates metrics, persists files, or decides which roles may export;
/// Laravel and the caller own those rules.
class ReportExportStore extends ChangeNotifier {
  ReportExportStore({
    required this._api,
    required this._fileService,
    this.pollInterval = const Duration(seconds: 2),
    this.maxPolls = 150,
  }) : assert(pollInterval > Duration.zero, 'pollInterval must be positive'),
       assert(maxPolls > 0, 'maxPolls must be positive');

  final ReportApi _api;
  final ImportTemplateFileService _fileService;

  /// Delay between poll requests. Injectable so tests can use fake timers.
  final Duration pollInterval;

  /// Maximum polls for one queue or refresh.
  ///
  /// Laravel owns the export lifecycle. This bound only stops the client from
  /// issuing endless requests when a job never reaches a terminal status.
  final int maxPolls;

  Timer? _pollTimer;
  int _requestId = 0;
  bool _isQueueing = false;
  bool _isPolling = false;
  bool _disposed = false;
  bool _isDownloading = false;
  int _pollCount = 0;
  bool _pollLimitReached = false;
  ReportExport? _export;
  String? _exportId;
  String? _sessionId;
  AppException? _error;

  bool get isQueueing => _isQueueing;

  bool get isPolling => _isPolling;

  bool get isDownloading => _isDownloading;

  bool get isBusy => _isQueueing || _isPolling || _isDownloading;

  /// Whether polling stopped before a terminal status because [maxPolls] was
  /// reached. The user can still retry with `refresh`.
  bool get pollLimitReached => _pollLimitReached;

  /// Whether the stored export reached `completed` or `failed`.
  bool get isTerminal => _export?.status?.isTerminal ?? false;

  ReportExport? get export => _export;

  /// UUID of the export currently queued or polled.
  String? get exportId => _exportId;

  String? get sessionId => _sessionId;

  /// Expected, localized-by-the-view error from the last failed request.
  AppException? get error => _error;

  /// Whether the backend-marked completed export can be downloaded.
  bool get canDownload => _export?.canOpen ?? false;

  /// Queues a new export for [sessionId] and polls it to a terminal status.
  ///
  /// Calls made while a queue or poll is in flight are ignored, so a double tap
  /// cannot queue two files. Pass `poll: false` when the caller polls itself.
  Future<void> queue(
    String sessionId,
    ReportExportFormat format, {
    bool poll = true,
  }) async {
    if (_isQueueing || _isPolling) {
      return;
    }

    final requestId = ++_requestId;
    _cancelTimer();
    _sessionId = sessionId;
    _export = null;
    _exportId = null;
    _error = null;
    _pollCount = 0;
    _pollLimitReached = false;
    _isQueueing = true;
    _isPolling = false;
    _notify();

    try {
      final export = await _api.queueExport(sessionId, format);
      if (_isStale(requestId)) {
        return;
      }
      _export = export;
      _exportId = export.id;
      _isQueueing = false;
      _notify();

      if (poll && !(export.status?.isTerminal ?? false)) {
        _startPolling(requestId);
      }
    } on AppException catch (error) {
      if (_isStale(requestId)) {
        return;
      }
      _isQueueing = false;
      _error = error;
      _notify();
    } catch (error) {
      if (!_isStale(requestId)) {
        _isQueueing = false;
        _notify();
      }
      rethrow;
    }
  }

  /// Downloads the completed export through the shared Dio client and opens it.
  ///
  /// The bearer token is attached by the Dio interceptor. The browser is never
  /// used, because a browser cannot send the Sanctum header. Returns `false`
  /// when the platform cannot open the saved file.
  Future<bool> downloadAndOpen() async {
    final export = _export;
    if (_isDownloading || export == null || !export.canOpen) {
      return false;
    }

    final requestId = _requestId;
    _isDownloading = true;
    _error = null;
    _notify();

    try {
      final bytes = await _api.downloadExport(export.id);
      if (_isStale(requestId)) {
        return false;
      }
      final path = await _fileService.saveBytes(
        export.fileName,
        bytes,
        directoryName: PlatformImportTemplateFileService.exportDirectoryName,
      );
      final opened = await _fileService.open(path);
      if (_isStale(requestId)) {
        return opened;
      }
      _isDownloading = false;
      _notify();
      return opened;
    } on AppException catch (error) {
      if (_isStale(requestId)) {
        return false;
      }
      _isDownloading = false;
      _error = error;
      _notify();
      return false;
    } catch (error) {
      if (!_isStale(requestId)) {
        _isDownloading = false;
        _notify();
      }
      rethrow;
    }
  }

  /// Fetches one known export once, then keeps polling until it is terminal.
  Future<void> refresh(String exportId) async {
    if (_isPolling && _exportId == exportId) {
      return;
    }

    final requestId = ++_requestId;
    _cancelTimer();
    if (_export?.id != exportId) {
      _export = null;
    }
    _exportId = exportId;
    _error = null;
    _pollCount = 0;
    _pollLimitReached = false;
    _isQueueing = false;
    _isPolling = true;
    _notify();

    await _pollOnce(requestId);
  }

  /// Clears the visible state and cancels any pending poll.
  void clear() {
    _requestId++;
    _cancelTimer();
    _isQueueing = false;
    _isPolling = false;
    _isDownloading = false;
    _export = null;
    _exportId = null;
    _sessionId = null;
    _error = null;
    _pollCount = 0;
    _pollLimitReached = false;
    _notify();
  }

  @override
  void dispose() {
    _requestId++;
    _cancelTimer();
    _disposed = true;
    super.dispose();
  }

  void _startPolling(int requestId) {
    _isPolling = true;
    _notify();
    _schedulePoll(requestId);
  }

  void _schedulePoll(int requestId) {
    _cancelTimer();
    _pollTimer = Timer(pollInterval, () {
      _pollTimer = null;
      if (!_isStale(requestId)) {
        unawaited(_pollOnce(requestId));
      }
    });
  }

  Future<void> _pollOnce(int requestId) async {
    final exportId = _exportId;
    if (exportId == null) {
      _isPolling = false;
      _notify();
      return;
    }

    try {
      final export = await _api.fetchExport(exportId);
      if (_isStale(requestId)) {
        return;
      }
      _export = export;
      _exportId = export.id;
      _error = null;

      final status = export.status;
      if (status == null || status.isTerminal) {
        // An unknown status is an explicit "unknown" state in the model, not a
        // reason to keep asking the backend forever.
        _isPolling = false;
        _cancelTimer();
        _notify();
        return;
      }

      _pollCount++;
      if (_pollCount >= maxPolls) {
        _isPolling = false;
        _pollLimitReached = true;
        _cancelTimer();
        _notify();
        return;
      }

      _notify();
      _schedulePoll(requestId);
    } on AppException catch (error) {
      if (_isStale(requestId)) {
        return;
      }
      _error = error;
      _isPolling = false;
      _cancelTimer();
      _notify();
    } catch (error) {
      if (!_isStale(requestId)) {
        _isPolling = false;
        _cancelTimer();
        _notify();
      }
      rethrow;
    }
  }

  void _cancelTimer() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  bool _isStale(int requestId) => _disposed || requestId != _requestId;

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }
}
