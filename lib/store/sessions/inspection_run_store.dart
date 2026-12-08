import 'package:flutter/foundation.dart';

import '../../api/session_api.dart';
import '../../model/session/inspection_progress.dart';
import '../../model/session/session_detail.dart';
import '../../model/session/session_requests.dart';
import '../../utils/app_exception.dart';

/// Explicit lifecycle of the inspector run screen.
enum InspectionRunStatus {
  /// Nothing requested yet.
  idle,

  /// `start-run` or `current-sample` is in flight.
  loading,

  /// A sample is waiting for an answer.
  ready,

  /// An answer is being submitted.
  submitting,

  /// No sample is left to answer.
  finished,

  /// The initial load failed and no sample is available.
  error,
}

/// Coordinates the Inspector inspection run.
///
/// The store owns the current sample and the request lifecycle. It never
/// decides the order of samples, validates a verdict or invents a timeout:
/// the backend returns the only sample that may be answered next and stores the
/// outcome.
class InspectionRunStore extends ChangeNotifier {
  InspectionRunStore({required this._api});

  final SessionApi _api;

  InspectionRunStatus _status = InspectionRunStatus.idle;
  InspectionProgress? _progress;
  SessionSample? _currentSample;
  AppException? _loadError;
  AppException? _submitError;
  SubmitResultRequest? _pendingSubmission;
  String? _sessionId;
  int _requestId = 0;
  DateTime? _sampleStartedAt;
  int? _timerSampleId;

  InspectionRunStatus get status => _status;

  /// Latest progress payload, or `null` before a successful load.
  InspectionProgress? get progress => _progress;

  /// The only sample the inspector may answer now, or `null` when finished.
  SessionSample? get currentSample => _currentSample;

  /// Session currently loaded or being loaded.
  String? get sessionId => _sessionId;

  /// Failure of the initial `start-run` or `current-sample` request.
  AppException? get loadError => _loadError;

  /// Failure of the last submission. The answer can be retried unchanged.
  AppException? get submitError => _submitError;

  /// The answer waiting to be retried, if the last submission failed.
  SubmitResultRequest? get pendingSubmission => _pendingSubmission;

  /// Whether an answer is in flight.
  bool get isSubmitting => _status == InspectionRunStatus.submitting;

  /// The session time limit, when the backend reported one.
  int? get responseTimeLimitMs => _progress?.session?.responseTimeLimitMs;

  /// Elapsed milliseconds since the current sample started answering, computed
  /// live. Zero when no sample is being timed.
  int get elapsedMs {
    if (_sampleStartedAt == null) {
      return 0;
    }
    return DateTime.now().difference(_sampleStartedAt!).inMilliseconds;
  }

  /// The sample id the running timer belongs to, or `null`.
  int? get timerSampleId => _timerSampleId;

  /// Begins (or continues) timing for [sampleId]. The stopwatch is reset only
  /// when the sample changes; re-entering the same sample keeps it running so
  /// navigating away and back does not reset the time.
  void startSampleTimer(int sampleId) {
    if (_timerSampleId == sampleId && _sampleStartedAt != null) {
      return;
    }
    _timerSampleId = sampleId;
    _sampleStartedAt = DateTime.now();
  }

  /// Stops the running sample timer.
  void stopSampleTimer() {
    _sampleStartedAt = null;
    _timerSampleId = null;
  }

  /// Starts the run. Repeating it is harmless on the backend.
  Future<void> startRun(String sessionId) => _load(sessionId, start: true);

  /// Reloads the current sample without restarting the run.
  Future<void> reloadCurrentSample(String sessionId) =>
      _load(sessionId, start: false);

  Future<void> _load(String sessionId, {required bool start}) async {
    final requestId = ++_requestId;
    if (_sessionId != sessionId) {
      stopSampleTimer();
    }
    _sessionId = sessionId;
    _status = InspectionRunStatus.loading;
    _progress = null;
    _currentSample = null;
    _loadError = null;
    _submitError = null;
    _pendingSubmission = null;
    notifyListeners();

    try {
      final progress = start
          ? await _api.startRun(sessionId)
          : await _api.fetchCurrentSample(sessionId);
      if (requestId != _requestId) {
        return;
      }
      _apply(progress);
    } on AppException catch (error) {
      if (requestId != _requestId) {
        return;
      }
      _loadError = error;
      _status = InspectionRunStatus.error;
    } finally {
      if (requestId == _requestId) {
        notifyListeners();
      }
    }
  }

  /// Submits [request] and advances to the sample the backend returns next.
  Future<void> submit(SubmitResultRequest request) async {
    final sessionId = _sessionId;
    if (sessionId == null ||
        _status == InspectionRunStatus.submitting ||
        _currentSample == null) {
      return;
    }

    final requestId = ++_requestId;
    _pendingSubmission = request;
    _submitError = null;
    _status = InspectionRunStatus.submitting;
    notifyListeners();

    try {
      final progress = await _api.submitResult(sessionId, request);
      if (requestId != _requestId) {
        return;
      }
      _pendingSubmission = null;
      _apply(progress);
    } on AppException catch (error) {
      if (requestId != _requestId) {
        return;
      }
      // Keep the current sample so the inspector can retry the identical
      // payload. The backend accepts an idempotent repeat and rejects a
      // different payload for an already locked sample.
      _submitError = error;
      _status = InspectionRunStatus.ready;
    } finally {
      if (requestId == _requestId) {
        notifyListeners();
      }
    }
  }

  /// Re-sends the last failed submission with its original payload.
  Future<void> retrySubmission() async {
    final pending = _pendingSubmission;
    if (pending == null) {
      return;
    }
    await submit(pending);
  }

  void _apply(InspectionProgress progress) {
    _progress = progress;
    _currentSample = progress.currentSample;
    _loadError = null;
    _submitError = null;
    if (_currentSample == null) {
      stopSampleTimer();
      _status = InspectionRunStatus.finished;
    } else {
      _status = InspectionRunStatus.ready;
    }
  }

  /// Resets the store when the screen is left or the user changes.
  void clear() {
    _requestId++;
    _sessionId = null;
    _progress = null;
    _currentSample = null;
    _loadError = null;
    _submitError = null;
    _pendingSubmission = null;
    _sampleStartedAt = null;
    _timerSampleId = null;
    _status = InspectionRunStatus.idle;
    notifyListeners();
  }
}
