import 'model_json.dart';

/// One page of a Laravel paginated list response.
///
/// The contract fixes the page size on the server, so the client only sends
/// `page` and reads `meta`. A missing or unparseable `meta` object is treated
/// as a single page so an unexpected shape cannot crash the app.
class PageMeta {
  const PageMeta({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  factory PageMeta.fromJson(Object? value, {required int itemCount}) {
    final json = asJsonMap(value);
    final currentPage = json == null ? null : readInt(json, 'current_page');
    final lastPage = json == null ? null : readInt(json, 'last_page');
    final perPage = json == null ? null : readInt(json, 'per_page');
    final total = json == null ? null : readInt(json, 'total');

    return PageMeta(
      currentPage: currentPage ?? 1,
      lastPage: lastPage ?? currentPage ?? 1,
      perPage: perPage ?? itemCount,
      total: total ?? itemCount,
    );
  }

  /// Page that was returned, starting at 1.
  final int currentPage;

  /// Last page the server will serve.
  final int lastPage;

  /// Page size fixed by the server.
  final int perPage;

  /// Total number of records across every page.
  final int total;

  /// Whether a page after [currentPage] exists.
  bool get hasMore => currentPage < lastPage;
}

/// The items of one page together with its [PageMeta].
class PagedList<T> {
  const PagedList({required this.items, required this.meta});

  final List<T> items;
  final PageMeta meta;

  /// Whether a page after [meta] exists.
  bool get hasMore => meta.hasMore;
}
