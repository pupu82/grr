import 'package:flutter/foundation.dart';

import '../../api/session_api.dart';
import '../../model/session/session_detail.dart';
import '../../model/session/session_requests.dart';
import '../../utils/app_exception.dart';

/// Explicit lifecycle for an admin session creation or detail load.
enum SessionDetailStatus { idle, loading, success, error }

/// Coordinates admin session creation, detail loading and lifecycle actions.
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

  /// Whether a draft update request is in flight.
  bool _isUpdating = false;

  bool get isUpdating => _isUpdating;

  /// Whether a start request is in flight.
  bool _isStarting = false;

  bool get isStarting => _isStarting;

  /// Whether a force-close request is in flight.
  bool _isClosing = false;

  bool get isClosing => _isClosing;

  /// Whether a delete request is in flight.
  bool _isDeleting = false;

  bool get isDeleting => _isDeleting;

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

  /// Updates a draft session and reloads the authoritative detail.
  ///
  /// Rethrows [AppException] so the sheet can localize the backend `code`.
  Future<void> updateSession(
    String sessionId,
    UpdateSessionRequest request,
  ) async {
    if (_isUpdating) {
      return;
    }

    _isUpdating = true;
    notifyListeners();

    try {
      await _api.updateSession(sessionId, request);
      await loadSession(sessionId);
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  /// Starts the draft session and reloads the authoritative detail.
  ///
  /// Rethrows [AppException] so the page can localize the backend `code`.
  Future<void> startSession(String sessionId) async {
    if (_isStarting) {
      return;
    }

    _isStarting = true;
    notifyListeners();

    try {
      await _api.startSession(sessionId);
      await loadSession(sessionId);
    } finally {
      _isStarting = false;
      notifyListeners();
    }
  }

  /// Force-closes an in-progress session and reloads its detail. Admin only.
  ///
  /// Rethrows [AppException] so the page can localize the backend `code`.
  Future<void> closeSession(String sessionId) async {
    if (_isClosing) {
      return;
    }

    _isClosing = true;
    notifyListeners();

    try {
      await _api.closeSession(sessionId);
      await loadSession(sessionId);
    } finally {
      _isClosing = false;
      notifyListeners();
    }
  }

  /// Deletes a draft session and clears the loaded detail.
  ///
  /// Rethrows [AppException] so the page can localize the backend `code`.
  Future<void> deleteSession(String sessionId) async {
    if (_isDeleting) {
      return;
    }

    _isDeleting = true;
    notifyListeners();

    try {
      await _api.deleteSession(sessionId);
      _session = null;
      _error = null;
      _status = SessionDetailStatus.idle;
    } finally {
      _isDeleting = false;
      notifyListeners();
    }
  }

  /// Clears the store when the screen is left or the user changes.
  void clear() {
    _requestId++;
    _session = null;
    _error = null;
    _status = SessionDetailStatus.idle;
    _isCreating = false;
    _isUpdating = false;
    _isStarting = false;
    _isClosing = false;
    _isDeleting = false;
    notifyListeners();
  }
}
