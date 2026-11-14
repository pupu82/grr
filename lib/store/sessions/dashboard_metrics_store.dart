import 'package:flutter/foundation.dart';

import '../../api/session_api.dart';
import '../../model/report/session_evaluation_result.dart';
import '../../utils/app_exception.dart';

/// Explicit lifecycle of the dashboard evaluation summary.
enum DashboardMetricsStatus { idle, loading, success, error }

/// Loads the evaluation of the most recent completed session for the Manager
/// dashboard.
///
/// The store only coordinates the request and exposes the backend result. It
/// never calculates metrics or derives a judgement; Laravel remains the
/// authority.
class DashboardMetricsStore extends ChangeNotifier {
  DashboardMetricsStore({required this._api});

  final SessionApi _api;

  DashboardMetricsStatus _status = DashboardMetricsStatus.idle;
  SessionEvaluationResult? _result;
  AppException? _error;
  String? _sessionId;
  int _requestId = 0;

  DashboardMetricsStatus get status => _status;

  SessionEvaluationResult? get result => _result;

  AppException? get error => _error;

  /// Session currently loaded or being loaded.
  String? get sessionId => _sessionId;

  /// Loads the evaluation of [sessionId].
  Future<void> load(String sessionId) async {
    final requestId = ++_requestId;
    _sessionId = sessionId;
    _status = DashboardMetricsStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final result = await _api.fetchEvaluation(sessionId);
      if (requestId != _requestId) {
        return;
      }
      _result = result;
      _status = DashboardMetricsStatus.success;
    } on AppException catch (error) {
      if (requestId != _requestId) {
        return;
      }
      _error = error;
      _status = DashboardMetricsStatus.error;
    } finally {
      if (requestId == _requestId) {
        notifyListeners();
      }
    }
  }

  /// Drops the current result, for example when no completed session exists.
  void clear() {
    _requestId++;
    _sessionId = null;
    _result = null;
    _error = null;
    _status = DashboardMetricsStatus.idle;
    notifyListeners();
  }
}
