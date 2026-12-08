import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart' show CupertinoDatePicker;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/api/activity_log_api.dart';
import 'package:aaa/constants/app_enums.dart';
import 'package:aaa/generated/localization/app_localizations.dart';
import 'package:aaa/model/activity_log/activity_log_entry.dart';
import 'package:aaa/model/pagination.dart';
import 'package:aaa/pages/activity_log/activity_log_page.dart';
import 'package:aaa/store/activity_log/activity_logs_store.dart';
import 'package:aaa/theme/app_theme.dart';
import 'package:provider/provider.dart';

Widget _app(ActivityLogsStore store) {
  return ChangeNotifierProvider<ActivityLogsStore>.value(
    value: store,
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: ActivityLogPage()),
    ),
  );
}

ActivityLogEntry _entry(int id) {
  return ActivityLogEntry(
    id: id,
    action: ActivityLogAction.userCreated,
    actor: ActivityLogActor(id: 'admin-uuid', name: 'Admin Quality'),
    actorName: 'Admin Quality',
    subjectType: ActivityLogSubjectType.user,
    subjectId: 'user-$id',
    context: const <String, dynamic>{},
    createdAt: DateTime.parse('2026-11-23T07:30:00+00:00'),
  );
}

void _useLargeSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 2200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('renders backend activity values read-only', (tester) async {
    _useLargeSurface(tester);
    final store = ActivityLogsStore(
      api: FakeActivityLogApi(entries: <ActivityLogEntry>[_entry(1)]),
    );

    await tester.pumpWidget(_app(store));
    await tester.pumpAndSettle();

    expect(find.text('Log aktivitas'), findsWidgets);
    expect(find.text('Pengguna dibuat'), findsOneWidget);
    expect(find.text('Admin Quality'), findsOneWidget);
    expect(find.text('Pengguna · user-1'), findsOneWidget);
    expect(find.text('1 catatan'), findsOneWidget);
    expect(find.text('Muat lebih banyak'), findsNothing);
  });

  testWidgets('opens the filter sheet and applies a filter', (tester) async {
    _useLargeSurface(tester);
    final api = FakeActivityLogApi(entries: <ActivityLogEntry>[_entry(1)]);
    final store = ActivityLogsStore(api: api);

    await tester.pumpWidget(_app(store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    expect(find.text('Terapkan filter'), findsOneWidget);

    await tester.tap(find.text('Pengguna disetujui'));
    await tester.tap(find.text('Terapkan filter'));
    await tester.pumpAndSettle();

    expect(store.actions, <ActivityLogAction>[ActivityLogAction.userApproved]);
    expect(api.capturedActions, <List<ActivityLogAction>?>[
      null,
      <ActivityLogAction>[ActivityLogAction.userApproved],
    ]);
  });

  testWidgets('uses the Cupertino date picker for date bounds', (tester) async {
    _useLargeSurface(tester);
    final store = ActivityLogsStore(
      api: FakeActivityLogApi(entries: <ActivityLogEntry>[_entry(1)]),
    );

    await tester.pumpWidget(_app(store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();

    final dateField = find.ancestor(
      of: find.text('Tanggal mulai'),
      matching: find.byType(InkWell),
    );
    await tester.ensureVisible(dateField);
    await tester.pumpAndSettle();
    await tester.tap(dateField);
    await tester.pumpAndSettle();

    expect(find.byType(CupertinoDatePicker), findsOneWidget);
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terapkan filter'));
    await tester.pumpAndSettle();

    final now = DateTime.now();
    final expected =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    expect(store.dateFrom, expected);
  });

  testWidgets('loads the next page from the load-more action', (tester) async {
    _useLargeSurface(tester);
    final store = ActivityLogsStore(
      api: FakeActivityLogApi(
        entries: <ActivityLogEntry>[_entry(1), _entry(2)],
        pageSize: 1,
      ),
    );

    await tester.pumpWidget(_app(store));
    await tester.pumpAndSettle();

    expect(find.text('Muat lebih banyak'), findsOneWidget);
    await tester.tap(find.text('Muat lebih banyak'));
    await tester.pumpAndSettle();

    expect(find.text('Pengguna · user-2'), findsOneWidget);
    expect(find.text('Muat lebih banyak'), findsNothing);
  });

  testWidgets('shows the empty state when no entry matches', (tester) async {
    final store = ActivityLogsStore(api: FakeActivityLogApi());

    await tester.pumpWidget(_app(store));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada aktivitas'), findsOneWidget);
    expect(
      find.text('Tidak ada catatan yang cocok dengan filter saat ini.'),
      findsOneWidget,
    );
  });
}

/// In-memory [ActivityLogApi] substitute; no network is touched.
class FakeActivityLogApi extends ActivityLogApi {
  FakeActivityLogApi({
    List<ActivityLogEntry> entries = const <ActivityLogEntry>[],
    this.pageSize = 50,
  }) : _entries = List<ActivityLogEntry>.of(entries),
       super(Dio());

  final List<ActivityLogEntry> _entries;
  final int pageSize;
  final List<List<ActivityLogAction>?> capturedActions =
      <List<ActivityLogAction>?>[];

  @override
  Future<PagedList<ActivityLogEntry>> listActivityLogs({
    List<ActivityLogAction>? actions,
    List<String>? actorIds,
    ActivityLogSubjectType? subjectType,
    List<String>? subjectIds,
    String? dateFrom,
    String? dateTo,
    int page = 1,
  }) async {
    capturedActions.add(actions);
    final start = (page - 1) * pageSize;
    final end = (start + pageSize).clamp(0, _entries.length);
    final safeStart = start.clamp(0, _entries.length);
    final items = _entries.sublist(safeStart, end);
    final lastPage = (_entries.length / pageSize).ceil().clamp(1, 9999);
    return PagedList<ActivityLogEntry>(
      items: items,
      meta: PageMeta(
        currentPage: page,
        lastPage: lastPage,
        perPage: pageSize,
        total: _entries.length,
      ),
    );
  }
}
