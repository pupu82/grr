import 'package:flutter/foundation.dart';

import '../../api/session_api.dart';
import '../../model/session/session_detail.dart';
import '../../model/session/session_requests.dart';
import '../../utils/app_exception.dart';

/// Explicit lifecycle for an admin session creation or detail load.
enum SessionDetailStatus { idle, loading, success, error }

/// Coordinates admin session creation, detail loading and start actions.
///
/// The store never validates business rules or decides access; Laravel remains
/// the authority. It exposes typed state so pages can render loading, empty
/// and error states without raw JSON.
class SessionDetailStore extends ChangeNotifier {
  SessionDetailStore({required this._api});

  final SessionApi _api;

  SessionDetailStatus _status = SessionDetailStatus.idle;
  AppException? _error;
  SessionDetail? _session;
  int _requestId = 0;

  SessionDetailStatus get status => _status;

  AppException? get error => _error;

  /// The loaded session, or `null` before a successful load.
  SessionDetail? get session => _session;

  /// Whether a create request is in flight.
  bool _isCreating = false;

  bool get isCreating => _isCreating;

  /// Whether a start request is in flight.
  bool _isStarting = false;

  bool get isStarting => _isStarting;

  /// Creates a new draft session. Rethrows [AppException] for the caller.
  Future<SessionDetail> createSession(CreateSessionRequest request) async {
    if (_isCreating) {
      throw const AppException(kind: AppExceptionKind.unknown);
    }

    _isCreating = true;
    notifyListeners();

    try {
      final created = await _api.createSession(request);
      _session = created;
      _status = SessionDetailStatus.success;
      _error = null;
      return created;
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  /// Loads the detail of [sessionId] and exposes it as [session].
  Future<void> loadSession(String sessionId) async {
    final requestId = ++_requestId;
    _status = SessionDetailStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final detail = await _api.fetchSession(sessionId);
      if (requestId != _requestId) {
        return;
      }
      _session = detail;
      _status = SessionDetailStatus.success;
    } on AppException catch (error) {
      if (requestId != _requestId) {
        return;
      }
      _error = error;
      _status = SessionDetailStatus.error;
    } finally {
      if (requestId == _requestId) {
        notifyListeners();
      }
    }
  }

  /// Starts the draft session and updates [session] with the live state.
  Future<SessionDetail> startSession(String sessionId) async {
    if (_isStarting) {
      throw const AppException(kind: AppExceptionKind.unknown);
    }

    _isStarting = true;
    notifyListeners();

    try {
      final started = await _api.startSession(sessionId);
      _session = started;
      _status = SessionDetailStatus.success;
      _error = null;
      return started;
    } finally {
      _isStarting = false;
      notifyListeners();
    }
  }

  /// Force-closes an in-progress session. Admin only.
  Future<void> closeSession(String sessionId) async {
    final requestId = ++_requestId;
    _status = SessionDetailStatus.loading;
    _error = null;
    notifyListeners();

    try {
      await _api.closeSession(sessionId);
      if (requestId != _requestId) {
        return;
      }
      _session = _session; // keep current session
      _status = SessionDetailStatus.success;
    } on AppException catch (error) {
      if (requestId != _requestId) {
        return;
      }
      _error = error;
      _status = SessionDetailStatus.error;
    } finally {
      if (requestId == _requestId) {
        notifyListeners();
      }
    }
  }

  /// Deletes a draft session. Rethrows [AppException] for the caller.
  Future<void> deleteSession(String sessionId) async {
    final requestId = ++_requestId;
    _status = SessionDetailStatus.loading;
    _error = null;
    notifyListeners();

    try {
      await _api.deleteSession(sessionId);
      if (requestId != _requestId) {
        return;
      }
      _session = null;
      _status = SessionDetailStatus.idle;
    } on AppException catch (error) {
      if (requestId != _requestId) {
        return;
      }
      _error = error;
      _status = SessionDetailStatus.error;
    } finally {
      if (requestId == _requestId) {
        notifyListeners();
      }
    }
  }

  /// Clears the store when the screen is left or the user changes.
  void clear() {
    _requestId++;
    _session = null;
    _error = null;
    _status = SessionDetailStatus.idle;
    _isCreating = false;
    _isStarting = false;
    notifyListeners();
  }
}
