import 'package:flutter/foundation.dart';

import '../../api/session_api.dart';
import '../../model/report/session_results.dart';
import '../../utils/app_exception.dart';

/// Explicit lifecycle of the results screen.
enum SessionResultsStatus { idle, loading, success, error }

/// Loads the stored outcomes of one session.
///
/// The store only coordinates the request and exposes typed state. It never
/// evaluates verdicts or decides whether the caller may read them; Laravel
/// remains the authority and already scopes an inspector to their own row.
class SessionResultsStore extends ChangeNotifier {
  SessionResultsStore({required this._api});

  final SessionApi _api;

  SessionResultsStatus _status = SessionResultsStatus.idle;
  SessionResults? _results;
  AppException? _error;
  String? _sessionId;
  int _requestId = 0;

  SessionResultsStatus get status => _status;

  SessionResults? get results => _results;

  AppException? get error => _error;

  /// Session currently loaded or being loaded.
  String? get sessionId => _sessionId;

  /// Fetches the results for [sessionId].
  ///
  /// Repeating the call for the session that is already loading is ignored so
  /// the screen cannot send duplicate requests.
  Future<void> load(String sessionId) async {
    if (_status == SessionResultsStatus.loading && _sessionId == sessionId) {
      return;
    }

    final requestId = ++_requestId;
    _sessionId = sessionId;
    _status = SessionResultsStatus.loading;
    _results = null;
    _error = null;
    notifyListeners();

    try {
      final results = await _api.fetchResults(sessionId);
      if (requestId != _requestId) {
        return;
      }
      _results = results;
      _status = SessionResultsStatus.success;
    } on AppException catch (error) {
      if (requestId != _requestId) {
        return;
      }
      _error = error;
      _status = SessionResultsStatus.error;
    } finally {
      if (requestId == _requestId) {
        notifyListeners();
      }
    }
  }

  /// Resets the store when the screen is left or the user changes.
  void clear() {
    _requestId++;
    _sessionId = null;
    _results = null;
    _error = null;
    _status = SessionResultsStatus.idle;
    notifyListeners();
  }
}
