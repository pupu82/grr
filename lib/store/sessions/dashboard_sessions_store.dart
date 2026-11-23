import 'package:flutter/foundation.dart';

import '../../api/session_api.dart';
import '../../model/report/session_summary.dart';
import '../../utils/app_exception.dart';

/// Explicit lifecycle for the dashboard sessions list.
enum DashboardSessionsStatus { idle, loading, success, error }

/// Loads the session list for the dashboard.
///
/// The store coordinates the request and exposes typed state. It never
/// calculates metrics or decides access; Laravel remains the authority.
class DashboardSessionsStore extends ChangeNotifier {
  DashboardSessionsStore({required this._api});

  final SessionApi _api;

  DashboardSessionsStatus _status = DashboardSessionsStatus.idle;
  List<SessionSummary> _sessions = const <SessionSummary>[];
  AppException? _error;
  String? _statusFilter;
  int? _teamIdFilter;
  int? _partTypeIdFilter;
  int _requestId = 0;
  final Set<String> _closingSessions = <String>{};

  DashboardSessionsStatus get status => _status;

  List<SessionSummary> get sessions => _sessions;

  AppException? get error => _error;

  /// The status filter currently applied, or `null` for all sessions.
  String? get statusFilter => _statusFilter;

  /// The team id filter currently applied, or `null` for all teams.
  int? get teamIdFilter => _teamIdFilter;

  /// The part type id filter currently applied, or `null` for all part types.
  int? get partTypeIdFilter => _partTypeIdFilter;

  /// Whether a force-close request for [sessionId] is in flight.
  bool isClosing(String sessionId) => _closingSessions.contains(sessionId);

  /// Loads sessions, optionally filtered by status, team and part type.
  Future<void> load({String? status, int? teamId, int? partTypeId}) async {
    if (_status == DashboardSessionsStatus.loading &&
        _statusFilter == status &&
        _teamIdFilter == teamId &&
        _partTypeIdFilter == partTypeId) {
      return;
    }

    final requestId = ++_requestId;
    _statusFilter = status;
    _teamIdFilter = teamId;
    _partTypeIdFilter = partTypeId;
    _status = DashboardSessionsStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final sessions = await _api.listSessions(
        status: status,
        teamId: teamId,
        partTypeId: partTypeId,
      );
      if (requestId != _requestId) {
        return;
      }
      _sessions = sessions;
      _status = DashboardSessionsStatus.success;
    } on AppException catch (error) {
      if (requestId != _requestId) {
        return;
      }
      _error = error;
      _status = DashboardSessionsStatus.error;
    } finally {
      if (requestId == _requestId) {
        notifyListeners();
      }
    }
  }

  /// Refreshes the current list with the same filters.
  Future<void> refresh() => load(
    status: _statusFilter,
    teamId: _teamIdFilter,
    partTypeId: _partTypeIdFilter,
  );

  /// Force-closes an in-progress session, then reloads the list.
  ///
  /// Admin only. The backend rejects any other status, so the [AppException] is
  /// rethrown for the page to localize.
  Future<void> closeSession(String sessionId) async {
    if (_closingSessions.contains(sessionId)) {
      return;
    }

    _closingSessions.add(sessionId);
    notifyListeners();

    try {
      await _api.closeSession(sessionId);
      await load(
        status: _statusFilter,
        teamId: _teamIdFilter,
        partTypeId: _partTypeIdFilter,
      );
    } finally {
      _closingSessions.remove(sessionId);
      notifyListeners();
    }
  }

  /// Resets the store when the screen is left or the user changes.
  void clear() {
    _requestId++;
    _statusFilter = null;
    _teamIdFilter = null;
    _partTypeIdFilter = null;
    _closingSessions.clear();
    _sessions = const <SessionSummary>[];
    _error = null;
    _status = DashboardSessionsStatus.idle;
    notifyListeners();
  }
}
