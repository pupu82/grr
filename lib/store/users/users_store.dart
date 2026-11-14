import 'package:flutter/foundation.dart';

import '../../api/user_api.dart';
import '../../constants/app_enums.dart';
import '../../model/pagination.dart';
import '../../model/user/user.dart';
import '../../model/user/user_requests.dart';
import '../../model/user/user_with_temporary_password.dart';
import '../../utils/app_exception.dart';

/// Explicit lifecycle of the user list or a user request.
enum UsersStatus { idle, loading, success, error }

/// Coordinates the admin user-management requests and exposes typed state.
///
/// The store never validates business rules or decides access; Laravel remains
/// the authority. It keeps the current filters and every page the admin already
/// reached, so a create, update or delete does not jump back to page 1.
class UsersStore extends ChangeNotifier {
  // The API field stays private so pages cannot bypass the store.
  // ignore: prefer_initializing_formals
  UsersStore({required UserApi api}) : _api = api;

  final UserApi _api;

  /// Safety cap for reloads that collect several pages.
  static const int _maxPageRequests = 100;

  UsersStatus _status = UsersStatus.idle;
  AppException? _error;
  List<User> _users = const <User>[];
  PageMeta? _page;
  bool _isLoadingMore = false;
  int _requestId = 0;

  AccountStatus? _statusFilter;
  UserRole? _roleFilter;

  bool _isSaving = false;
  final Set<String> _busyUserIds = <String>{};

  UsersStatus get status => _status;

  AppException? get error => _error;

  List<User> get users => _users;

  /// Page information of the loaded list, or `null` before the first load.
  PageMeta? get pageMeta => _page;

  /// Whether a page after the loaded one exists.
  bool get hasMore => _page?.hasMore ?? false;

  /// Whether the next page is being requested.
  bool get isLoadingMore => _isLoadingMore;

  /// Backend total, not the number of loaded rows.
  int get totalCount => _page?.total ?? _users.length;

  AccountStatus? get statusFilter => _statusFilter;

  UserRole? get roleFilter => _roleFilter;

  /// Whether a create or update request is in flight.
  bool get isSaving => _isSaving;

  /// Whether an action for [userId] is in flight.
  bool isBusy(String userId) => _busyUserIds.contains(userId);

  /// Loads the first page unless the list is already loading or loaded.
  Future<void> ensureLoaded() {
    if (_status == UsersStatus.loading || _status == UsersStatus.success) {
      return Future<void>.value();
    }
    return _load();
  }

  /// Reloads the first page with the current filters.
  Future<void> refresh() => _load();

  /// Applies a status filter and returns to page 1.
  Future<void> setStatusFilter(AccountStatus? value) {
    if (_statusFilter == value) {
      return Future<void>.value();
    }
    _statusFilter = value;
    return _load();
  }

  /// Applies a role filter and returns to page 1.
  Future<void> setRoleFilter(UserRole? value) {
    if (_roleFilter == value) {
      return Future<void>.value();
    }
    _roleFilter = value;
    return _load();
  }

  /// Loads the next page and appends it.
  ///
  /// A failure keeps the loaded rows and is rethrown so the page can show it.
  Future<void> loadMore() async {
    final meta = _page;
    if (_status != UsersStatus.success ||
        meta == null ||
        !meta.hasMore ||
        _isLoadingMore) {
      return;
    }

    final requestId = ++_requestId;
    _isLoadingMore = true;
    notifyListeners();

    try {
      final result = await _api.listUsers(
        status: _statusFilter,
        role: _roleFilter,
        page: meta.currentPage + 1,
      );
      if (requestId != _requestId) {
        return;
      }
      _users = List<User>.unmodifiable(<User>[..._users, ...result.items]);
      _page = result.meta;
    } finally {
      _isLoadingMore = false;
      if (requestId == _requestId) {
        notifyListeners();
      }
    }
  }

  /// Creates an account and returns its one-time temporary password.
  Future<UserWithTemporaryPassword> createUser(
    CreateUserRequest request,
  ) async {
    _beginSave();
    try {
      final result = await _api.createUser(request);
      await _reloadReachedPages();
      return result;
    } finally {
      _endSave();
    }
  }

  /// Updates the display name and team of [userId].
  Future<User> updateUser(String userId, UpdateUserRequest request) async {
    _beginSave();
    try {
      final user = await _api.updateUser(userId, request);
      await _reloadReachedPages();
      return user;
    } finally {
      _endSave();
    }
  }

  /// Approves a pending account with the required team.
  Future<void> approveUser(String userId, ApproveUserRequest request) {
    return _runUserAction(userId, () async {
      await _api.approveUser(userId, request);
      await _reloadReachedPages();
    });
  }

  /// Generates a temporary password and returns it once.
  Future<UserWithTemporaryPassword> resetPassword(String userId) {
    return _runUserAction(userId, () async {
      final result = await _api.resetPassword(userId);
      await _reloadReachedPages();
      return result;
    });
  }

  /// Returns an inactive account to active.
  Future<void> reactivateUser(String userId, ReactivateUserRequest request) {
    return _runUserAction(userId, () async {
      await _api.reactivateUser(userId, request);
      await _reloadReachedPages();
    });
  }

  /// Sets an active account to inactive and revokes its tokens.
  Future<void> deactivateUser(String userId) {
    return _runUserAction(userId, () async {
      await _api.deactivateUser(userId);
      await _reloadReachedPages();
    });
  }

  /// Soft deletes [userId].
  Future<void> deleteUser(String userId) {
    return _runUserAction(userId, () async {
      await _api.deleteUser(userId);
      await _reloadReachedPages();
    });
  }

  /// Resets every list when the session ends.
  void clear() {
    _requestId++;
    _status = UsersStatus.idle;
    _error = null;
    _users = const <User>[];
    _page = null;
    _isLoadingMore = false;
    _statusFilter = null;
    _roleFilter = null;
    _isSaving = false;
    _busyUserIds.clear();
    notifyListeners();
  }

  Future<void> _load() => _loadPages(1);

  /// Reloads every page the admin already reached.
  Future<void> _reloadReachedPages() {
    final pages = _page?.currentPage ?? 1;
    return _loadPages(pages);
  }

  Future<void> _loadPages(int pages) async {
    final requestId = ++_requestId;
    _status = UsersStatus.loading;
    _error = null;
    _isLoadingMore = false;
    notifyListeners();

    try {
      final result = await _collectPages(pages: pages);
      if (requestId != _requestId) {
        return;
      }
      _users = result.items;
      _page = result.meta;
      _status = UsersStatus.success;
    } on AppException catch (error) {
      if (requestId != _requestId) {
        return;
      }
      _error = error;
      _status = UsersStatus.error;
    } finally {
      if (requestId == _requestId) {
        notifyListeners();
      }
    }
  }

  /// Fetches pages `1..pages`, or every page when [pages] is `null`.
  Future<PagedList<User>> _collectPages({int? pages}) async {
    final users = <User>[];
    var meta = const PageMeta(
      currentPage: 1,
      lastPage: 1,
      perPage: 0,
      total: 0,
    );

    for (var index = 0; index < _maxPageRequests; index++) {
      if (pages != null && index >= pages) {
        break;
      }
      final result = await _api.listUsers(
        status: _statusFilter,
        role: _roleFilter,
        page: index + 1,
      );
      users.addAll(result.items);
      meta = result.meta;
      if (!result.hasMore) {
        break;
      }
    }

    return PagedList<User>(items: List<User>.unmodifiable(users), meta: meta);
  }

  Future<T> _runUserAction<T>(
    String userId,
    Future<T> Function() action,
  ) async {
    if (!_busyUserIds.add(userId)) {
      throw const AppException(kind: AppExceptionKind.unknown);
    }
    notifyListeners();

    try {
      return await action();
    } finally {
      _busyUserIds.remove(userId);
      notifyListeners();
    }
  }

  void _beginSave() {
    if (_isSaving) {
      throw const AppException(kind: AppExceptionKind.unknown);
    }
    _isSaving = true;
    notifyListeners();
  }

  void _endSave() {
    _isSaving = false;
    notifyListeners();
  }
}
