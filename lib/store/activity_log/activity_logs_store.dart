import 'package:flutter/foundation.dart';

import '../../api/activity_log_api.dart';
import '../../constants/app_enums.dart';
import '../../model/activity_log/activity_log_entry.dart';
import '../../model/pagination.dart';
import '../../utils/app_exception.dart';

/// Explicit lifecycle of the Admin activity log list.
enum ActivityLogsStatus { idle, loading, success, error }

/// Coordinates the read-only activity log request and exposes typed state.
///
/// The store never decides authorization or derives audit rules; Laravel does.
/// It keeps the active filters and the pages already loaded so "load more" uses
/// the same query as the first page.
class ActivityLogsStore extends ChangeNotifier {
  // The API field stays private so pages cannot bypass the store.
  // ignore: prefer_initializing_formals
  ActivityLogsStore({required ActivityLogApi api}) : _api = api;

  final ActivityLogApi _api;

  ActivityLogsStatus _status = ActivityLogsStatus.idle;
  AppException? _error;
  List<ActivityLogEntry> _entries = const <ActivityLogEntry>[];
  PageMeta? _page;
  bool _isLoadingMore = false;
  int _requestId = 0;

  List<ActivityLogAction> _actions = const <ActivityLogAction>[];
  List<String> _actorIds = const <String>[];
  ActivityLogSubjectType? _subjectType;
  List<String> _subjectIds = const <String>[];
  String? _dateFrom;
  String? _dateTo;

  ActivityLogsStatus get status => _status;

  AppException? get error => _error;

  List<ActivityLogEntry> get entries => _entries;

  /// Page information of the loaded list, or `null` before the first load.
  PageMeta? get pageMeta => _page;

  /// Whether a page after the loaded one exists.
  bool get hasMore => _page?.hasMore ?? false;

  /// Whether the next page is being requested.
  bool get isLoadingMore => _isLoadingMore;

  /// Backend total, not the number of loaded rows.
  int get totalCount => _page?.total ?? _entries.length;

  List<ActivityLogAction> get actions => _actions;

  List<String> get actorIds => _actorIds;

  ActivityLogSubjectType? get subjectType => _subjectType;

  List<String> get subjectIds => _subjectIds;

  String? get dateFrom => _dateFrom;

  String? get dateTo => _dateTo;

  /// Number of active filters, shown on the filter trigger.
  int get activeFilterCount =>
      _actions.length +
      _actorIds.length +
      _subjectIds.length +
      (_subjectType == null ? 0 : 1) +
      (_dateFrom == null || _dateFrom!.isEmpty ? 0 : 1) +
      (_dateTo == null || _dateTo!.isEmpty ? 0 : 1);

  /// Loads the first page unless a request is already running or data is loaded.
  Future<void> ensureLoaded() {
    if (_status == ActivityLogsStatus.loading ||
        _status == ActivityLogsStatus.success) {
      return Future<void>.value();
    }
    return _load();
  }

  /// Reloads the first page with the current filters.
  Future<void> refresh() => _load();

  /// Replaces every filter and returns to page 1.
  ///
  /// All values are supplied together so a filter sheet can be applied atomically.
  /// Omitted values clear that filter.
  Future<void> setFilters({
    List<ActivityLogAction>? actions,
    List<String>? actorIds,
    ActivityLogSubjectType? subjectType,
    List<String>? subjectIds,
    String? dateFrom,
    String? dateTo,
  }) {
    _actions = List<ActivityLogAction>.unmodifiable(
      actions ?? const <ActivityLogAction>[],
    );
    _actorIds = List<String>.unmodifiable(actorIds ?? const <String>[]);
    _subjectType = subjectType;
    _subjectIds = List<String>.unmodifiable(subjectIds ?? const <String>[]);
    _dateFrom = dateFrom;
    _dateTo = dateTo;
    return _load();
  }

  /// Clears every filter and reloads the unfiltered list.
  Future<void> clearFilters() => setFilters();

  /// Loads the next page and appends it.
  ///
  /// A failure keeps the loaded rows and is rethrown so the page can show it.
  Future<void> loadMore() async {
    final meta = _page;
    if (_status != ActivityLogsStatus.success ||
        meta == null ||
        !meta.hasMore ||
        _isLoadingMore) {
      return;
    }

    final requestId = ++_requestId;
    _isLoadingMore = true;
    notifyListeners();

    try {
      final result = await _call(page: meta.currentPage + 1);
      if (requestId != _requestId) {
        return;
      }
      _entries = List<ActivityLogEntry>.unmodifiable([
        ..._entries,
        ...result.items,
      ]);
      _page = result.meta;
    } finally {
      _isLoadingMore = false;
      if (requestId == _requestId) {
        notifyListeners();
      }
    }
  }

  /// Resets every list and filter when the session ends.
  void clear() {
    _requestId++;
    _status = ActivityLogsStatus.idle;
    _error = null;
    _entries = const <ActivityLogEntry>[];
    _page = null;
    _isLoadingMore = false;
    _actions = const <ActivityLogAction>[];
    _actorIds = const <String>[];
    _subjectType = null;
    _subjectIds = const <String>[];
    _dateFrom = null;
    _dateTo = null;
    notifyListeners();
  }

  Future<void> _load() async {
    final requestId = ++_requestId;
    _status = ActivityLogsStatus.loading;
    _error = null;
    _isLoadingMore = false;
    notifyListeners();

    try {
      final result = await _call(page: 1);
      if (requestId != _requestId) {
        return;
      }
      _entries = result.items;
      _page = result.meta;
      _status = ActivityLogsStatus.success;
    } on AppException catch (error) {
      if (requestId != _requestId) {
        return;
      }
      _error = error;
      _status = ActivityLogsStatus.error;
    } finally {
      if (requestId == _requestId) {
        notifyListeners();
      }
    }
  }

  Future<PagedList<ActivityLogEntry>> _call({required int page}) {
    return _api.listActivityLogs(
      actions: _actions.isEmpty ? null : _actions,
      actorIds: _actorIds.isEmpty ? null : _actorIds,
      subjectType: _subjectType,
      subjectIds: _subjectIds.isEmpty ? null : _subjectIds,
      dateFrom: _dateFrom,
      dateTo: _dateTo,
      page: page,
    );
  }
}
