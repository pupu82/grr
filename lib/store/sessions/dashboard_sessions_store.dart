import 'package:flutter/foundation.dart';

import '../../api/session_api.dart';
import '../../model/pagination.dart';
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
  List<int> _partTypeIdsFilter = const <int>[];
  int _requestId = 0;
  final Set<String> _closingSessions = <String>{};
  PageMeta? _meta;

  DashboardSessionsStatus get status => _status;

  List<SessionSummary> get sessions => _sessions;

  AppException? get error => _error;

  bool get hasMore => _meta?.hasMore ?? false;

  /// The status filter currently applied, or `null` for all sessions.
  String? get statusFilter => _statusFilter;

  /// The team id filter currently applied, or `null` for all teams.
  int? get teamIdFilter => _teamIdFilter;

  /// The part type id filter currently applied, or empty for all part types.
  List<int> get partTypeIdsFilter => _partTypeIdsFilter;

  /// Whether a loadMore request is in flight.
  bool get isLoadingMore => _isLoadingMore;

  /// Whether a force-close request for [sessionId] is in flight.
  bool isClosing(String sessionId) => _closingSessions.contains(sessionId);

  /// Loads sessions, optionally filtered by status, team and part type.
  Future<void> load({
    String? status,
    int? teamId,
    int? partTypeId,
    List<int>? partTypeIds,
    int? page,
  }) async {
    final effectivePartTypeIds =
        partTypeIds ?? (partTypeId != null ? [partTypeId] : null);
    if (_status == DashboardSessionsStatus.loading &&
        _statusFilter == status &&
        _teamIdFilter == teamId &&
        listEquals(_partTypeIdsFilter, effectivePartTypeIds ?? const <int>[]) &&
        (_meta == null || page == null || page == _meta!.currentPage)) {
      return;
    }

    final requestId = ++_requestId;
    _statusFilter = status;
    _teamIdFilter = teamId;
    _partTypeIdsFilter = effectivePartTypeIds ?? const <int>[];
    _status = DashboardSessionsStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final result = await _api.listSessions(
        status: status,
        teamId: teamId,
        partTypeIds: effectivePartTypeIds,
        page: page,
      );
      if (requestId != _requestId) {
        return;
      }
      if (page == null || page == 1) {
        _sessions = result.items;
      } else {
        _sessions = List<SessionSummary>.unmodifiable([
          ..._sessions,
          ...result.items,
        ]);
      }
      _meta = result.meta;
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

  /// Loads the next page and appends it.
  Future<void> loadMore() async {
    if (_status != DashboardSessionsStatus.success ||
        _meta == null ||
        !_meta!.hasMore ||
        _isLoadingMore) {
      return;
    }

    final requestId = ++_requestId;
    _isLoadingMore = true;
    notifyListeners();

    try {
      final result = await _api.listSessions(
        status: _statusFilter,
        teamId: _teamIdFilter,
        partTypeIds: _partTypeIdsFilter.isEmpty ? null : _partTypeIdsFilter,
        page: _meta!.currentPage + 1,
      );
      if (requestId != _requestId) {
        return;
      }
      _sessions = List<SessionSummary>.unmodifiable([
        ..._sessions,
        ...result.items,
      ]);
      _meta = result.meta;
    } on AppException catch (error) {
      if (requestId != _requestId) {
        return;
      }
      _error = error;
    } finally {
      if (requestId == _requestId) {
        _isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  /// Refreshes the current list with the same filters.
  Future<void> refresh() => load(
    status: _statusFilter,
    teamId: _teamIdFilter,
    partTypeIds: _partTypeIdsFilter.isEmpty ? null : _partTypeIdsFilter,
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
        partTypeIds: _partTypeIdsFilter.isEmpty ? null : _partTypeIdsFilter,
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
    _partTypeIdsFilter = const <int>[];
    _closingSessions.clear();
    _sessions = const <SessionSummary>[];
    _error = null;
    _meta = null;
    _status = DashboardSessionsStatus.idle;
    notifyListeners();
  }

  bool _isLoadingMore = false;
}
