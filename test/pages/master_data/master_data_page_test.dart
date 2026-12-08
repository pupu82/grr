import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/api/master_data_api.dart';
import 'package:aaa/constants/app_enums.dart';
import 'package:aaa/generated/localization/app_localizations.dart';
import 'package:aaa/model/master_data/line.dart';
import 'package:aaa/model/master_data/part_type.dart';
import 'package:aaa/model/master_data/plant.dart';
import 'package:aaa/model/master_data/sample.dart';
import 'package:aaa/model/master_data/team.dart';
import 'package:aaa/model/pagination.dart';
import 'package:aaa/pages/master_data/master_data_item_card.dart';
import 'package:aaa/pages/master_data/master_data_page.dart';
import 'package:aaa/store/master_data/master_data_store.dart';
import 'package:aaa/theme/app_theme.dart';
import 'package:aaa/utils/app_exception.dart';
import 'package:provider/provider.dart';

import '../../helpers/master_data_fakes.dart';

Widget _app(MasterDataStore store, {bool readOnly = false}) {
  return ChangeNotifierProvider<MasterDataStore>.value(
    value: store,
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: MasterDataPage(readOnly: readOnly)),
    ),
  );
}

void _useLargeSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 2200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _openFilters(WidgetTester tester, String section) async {
  await tester.tap(find.byTooltip('Filter · $section'));
  await tester.pumpAndSettle();
  expect(find.text('Filter · $section'), findsOneWidget);
}

/// Keeps multi-value requests in the in-memory fake instead of issuing HTTP.
class _RecordingApi extends FakeMasterDataApi {
  _RecordingApi({super.plants, super.lines, super.partTypes, super.teams});

  @override
  Future<PagedList<Plant>> listPlantsWithFilters(
    MasterDataListFilters filters,
  ) {
    return listPlants(
      search: _first(filters.search),
      code: _first(filters.code),
      isActive: _first(filters.isActive),
      page: filters.page,
    );
  }

  @override
  Future<PagedList<Line>> listLinesWithFilters(MasterDataListFilters filters) {
    return listLines(
      search: _first(filters.search),
      code: _first(filters.code),
      isActive: _first(filters.isActive),
      plantIds: filters.plantIds,
      page: filters.page,
    );
  }

  @override
  Future<PagedList<PartType>> listPartTypesWithFilters(
    MasterDataListFilters filters,
  ) {
    return listPartTypes(
      search: _first(filters.search),
      name: _first(filters.name),
      page: filters.page,
    );
  }

  @override
  Future<PagedList<Team>> listTeamsWithFilters(MasterDataListFilters filters) {
    return listTeams(
      search: _first(filters.search),
      name: _first(filters.name),
      plantIds: filters.plantIds,
      page: filters.page,
    );
  }

  @override
  Future<PagedList<Sample>> listSamplesWithFilters(
    MasterDataListFilters filters,
  ) {
    return listSamples(
      search: _first(filters.search),
      code: _first(filters.code),
      answerKey: _first(filters.answerKey),
      partTypeIds: filters.partTypeIds,
      page: filters.page,
    );
  }
}

T? _first<T>(List<T>? values) =>
    values == null || values.isEmpty ? null : values.first;

FakeMasterDataApi _api() {
  return _RecordingApi(
    plants: const [
      Plant(id: 1, code: 'PLT-01', name: 'Plant A'),
      Plant(id: 2, code: 'PLT-02', name: 'Warehouse A', isActive: false),
    ],
    lines: const [
      Line(
        id: 8,
        plantId: 1,
        code: 'LN-01',
        name: 'Assembly 1',
        plant: Plant(id: 1, code: 'PLT-01', name: 'Plant A'),
      ),
      Line(
        id: 9,
        plantId: 2,
        code: 'LN-02',
        name: 'Assembly 2',
        isActive: false,
        plant: Plant(id: 2, code: 'PLT-02', name: 'Warehouse A'),
      ),
    ],
    partTypes: const [PartType(id: 3, name: 'Bracket')],
    teams: const [
      Team(
        id: 4,
        name: 'Line A',
        plantId: 1,
        plant: Plant(id: 1, code: 'PLT-01', name: 'Plant A'),
      ),
    ],
  );
}

void main() {
  testWidgets('renders the plant list with backend values', (tester) async {
    _useLargeSurface(tester);

    await tester.pumpWidget(_app(MasterDataStore(api: _api())));
    await tester.pumpAndSettle();

    // The section label appears in the segmented control and the list header.
    expect(find.text('Plant'), findsWidgets);
    expect(find.text('Plant A'), findsOneWidget);
    expect(find.text('PLT-01'), findsOneWidget);
    expect(find.text('Warehouse A'), findsOneWidget);
    expect(find.text('2 data'), findsOneWidget);
    // The status cards use these labels; the collapsed filter chips do not.
    expect(find.text('Aktif'), findsOneWidget);
    expect(find.text('Tidak aktif'), findsOneWidget);
    expect(find.text('Tambah plant'), findsOneWidget);
  });

  testWidgets('loads the next page from the load-more action', (tester) async {
    _useLargeSurface(tester);
    final api = FakeMasterDataApi(
      pageSize: 1,
      plants: const [
        Plant(id: 1, code: 'PLT-01', name: 'Plant A'),
        Plant(id: 2, code: 'PLT-02', name: 'Warehouse A'),
      ],
    );

    await tester.pumpWidget(_app(MasterDataStore(api: api)));
    await tester.pumpAndSettle();

    expect(find.text('2 data'), findsOneWidget);
    expect(find.text('Warehouse A'), findsNothing);
    expect(find.text('Muat lebih banyak'), findsOneWidget);

    await tester.tap(find.text('Muat lebih banyak'));
    await tester.pumpAndSettle();

    expect(find.text('Warehouse A'), findsOneWidget);
    expect(find.text('Muat lebih banyak'), findsNothing);
  });

  testWidgets('shows the empty state with an add action', (tester) async {
    _useLargeSurface(tester);

    await tester.pumpWidget(_app(MasterDataStore(api: FakeMasterDataApi())));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada data'), findsOneWidget);
    expect(
      find.text('Tambahkan plant untuk mulai mengelola data master.'),
      findsOneWidget,
    );
    // The header button and the state-card action share the label.
    expect(find.text('Tambah plant'), findsNWidgets(2));
  });

  testWidgets('shows a retry state when the request fails', (tester) async {
    _useLargeSurface(tester);
    final api = _api()
      ..listError = const AppException(kind: AppExceptionKind.network);

    await tester.pumpWidget(_app(MasterDataStore(api: api)));
    await tester.pumpAndSettle();

    expect(find.text('Gagal memuat master data'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });

  testWidgets('switches to teams and keeps the plant relation', (tester) async {
    _useLargeSurface(tester);

    await tester.pumpWidget(_app(MasterDataStore(api: _api())));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tim').first);
    await tester.pumpAndSettle();

    expect(find.text('Line A'), findsOneWidget);
    expect(find.text('Plant: Plant A'), findsOneWidget);
  });

  testWidgets('renders the line list with the plant relation', (tester) async {
    _useLargeSurface(tester);

    await tester.pumpWidget(_app(MasterDataStore(api: _api())));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lini produksi').first);
    await tester.pumpAndSettle();

    expect(find.text('Assembly 1'), findsOneWidget);
    expect(find.text('LN-01'), findsOneWidget);
    expect(find.text('Assembly 2'), findsOneWidget);
    expect(find.text('Plant A'), findsOneWidget);
    expect(find.text('Warehouse A'), findsOneWidget);
    expect(find.text('2 data'), findsOneWidget);
    expect(find.text('Tambah lini produksi'), findsOneWidget);
  });

  testWidgets('filters lines by code and plant', (tester) async {
    _useLargeSurface(tester);
    final api = _api();

    await tester.pumpWidget(_app(MasterDataStore(api: api)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lini produksi').first);
    await tester.pumpAndSettle();
    await _openFilters(tester, 'Lini produksi');

    expect(find.text('Filter plant'), findsOneWidget);
    expect(find.text('Assembly 1'), findsOneWidget);
    expect(find.text('Assembly 2'), findsOneWidget);

    final codeField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField &&
          widget.decoration?.hintText == 'Kode lini produksi',
    );
    await tester.enterText(codeField, 'LN-02');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(api.lineCodeFilters.last, 'LN-02');
    expect(find.text('Assembly 1'), findsNothing);
    expect(find.text('Assembly 2'), findsOneWidget);

    // The chip behind the sheet also carries the plant name.
    await tester.tap(find.text('Warehouse A').last);
    await tester.pumpAndSettle();

    expect(api.linePlantFilters.last, <int>[2]);
    expect(find.text('Assembly 2'), findsOneWidget);
  });

  testWidgets('validates the line form before sending', (tester) async {
    _useLargeSurface(tester);

    await tester.pumpWidget(_app(MasterDataStore(api: _api())));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lini produksi').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah lini produksi'));
    await tester.pumpAndSettle();

    expect(find.text('Kode'), findsOneWidget);
    expect(find.text('Nama'), findsOneWidget);

    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Kode wajib diisi.'), findsOneWidget);
    expect(find.text('Nama wajib diisi.'), findsOneWidget);
    expect(find.text('Pilih plant.'), findsOneWidget);
  });

  testWidgets('filters teams from the plant filter chips', (tester) async {
    _useLargeSurface(tester);
    final api = _RecordingApi(
      plants: const [
        Plant(id: 1, code: 'PLT-01', name: 'Plant A'),
        Plant(id: 2, code: 'PLT-02', name: 'Warehouse A'),
      ],
      teams: const [
        Team(
          id: 4,
          name: 'Line A',
          plantId: 1,
          plant: Plant(id: 1, code: 'PLT-01', name: 'Plant A'),
        ),
        Team(
          id: 5,
          name: 'Line B',
          plantId: 2,
          plant: Plant(id: 2, code: 'PLT-02', name: 'Warehouse A'),
        ),
      ],
    );

    await tester.pumpWidget(_app(MasterDataStore(api: api)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tim').first);
    await tester.pumpAndSettle();
    await _openFilters(tester, 'Tim');

    expect(find.text('Filter plant'), findsOneWidget);
    expect(find.text('Line A'), findsOneWidget);
    expect(find.text('Line B'), findsOneWidget);

    await tester.tap(find.text('Warehouse A'));
    await tester.pumpAndSettle();

    expect(api.teamPlantFilters.last, <int>[2]);
    expect(find.text('Line A'), findsNothing);
    expect(find.text('Line B'), findsOneWidget);

    // A second plant widens the filter instead of replacing the first.
    await tester.tap(find.text('Plant A'));
    await tester.pumpAndSettle();

    expect(api.teamPlantFilters.last, <int>[2, 1]);
    expect(find.text('Line A'), findsOneWidget);
    expect(find.text('Line B'), findsOneWidget);

    // Tapping the checked option again removes only that id.
    await tester.tap(find.text('Warehouse A'));
    await tester.pumpAndSettle();

    expect(api.teamPlantFilters.last, <int>[1]);
    expect(find.text('Line A'), findsOneWidget);
    expect(find.text('Line B'), findsNothing);
  });

  testWidgets('filters samples from the part type filter chips', (
    tester,
  ) async {
    _useLargeSurface(tester);
    final api = FakeMasterDataApi(
      partTypes: const [
        PartType(id: 3, name: 'Bracket'),
        PartType(id: 4, name: 'Upper'),
      ],
      samples: const [
        Sample(id: 1, code: 'SMP-01', partTypeId: 3),
        Sample(id: 2, code: 'SMP-02', partTypeId: 4),
      ],
    );

    await tester.pumpWidget(_app(MasterDataStore(api: api)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sampel').first);
    await tester.pumpAndSettle();
    await _openFilters(tester, 'Sampel');

    expect(find.text('Filter tipe part'), findsOneWidget);
    expect(find.text('SMP-01'), findsOneWidget);
    expect(find.text('SMP-02'), findsOneWidget);

    await tester.tap(find.text('Upper'));
    await tester.pumpAndSettle();

    expect(api.samplePartTypeFilters.last, <int>[4]);
    expect(find.text('SMP-01'), findsNothing);
    expect(find.text('SMP-02'), findsOneWidget);
  });

  testWidgets('wraps text-only filter chips with a fixed gap', (tester) async {
    _useLargeSurface(tester);

    await tester.pumpWidget(_app(MasterDataStore(api: _api())));
    await tester.pumpAndSettle();
    await _openFilters(tester, 'Plant');

    expect(find.byType(Checkbox), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Wrap &&
            widget.alignment == WrapAlignment.start &&
            widget.spacing == AppSpacing.sm &&
            widget.runSpacing == AppSpacing.sm,
      ),
      findsOneWidget,
    );
  });

  testWidgets('keeps the active badge attached to the filter icon', (
    tester,
  ) async {
    _useLargeSurface(tester);

    await tester.pumpWidget(_app(MasterDataStore(api: _api())));
    await tester.pumpAndSettle();

    final codeField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField && widget.decoration?.hintText == 'Kode plant',
    );
    expect(codeField, findsNothing);

    await _openFilters(tester, 'Plant');
    expect(codeField, findsOneWidget);

    await tester.enterText(codeField, 'PLT-02');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();

    expect(codeField, findsNothing);
    expect(find.text('1'), findsOneWidget);

    // The badge must sit on the icon's top-right corner, not on the opposite
    // edge of the 48 px trigger.
    final iconRect = tester.getRect(find.byIcon(Icons.tune_rounded));
    final badgeRect = tester.getRect(find.text('1'));
    expect(badgeRect.center.dx, closeTo(iconRect.right, 8));
    expect(badgeRect.center.dy, closeTo(iconRect.top, 8));
  });

  testWidgets('clears the search from inside the text field', (tester) async {
    _useLargeSurface(tester);
    final api = _api();

    await tester.pumpWidget(_app(MasterDataStore(api: api)));
    await tester.pumpAndSettle();

    final searchField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField &&
          widget.decoration?.hintText == 'Cari data master',
    );
    expect(searchField, findsOneWidget);
    expect(find.byIcon(Icons.close_rounded), findsNothing);

    await tester.enterText(searchField, 'PLT');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(api.plantSearches.last, 'PLT');
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(searchField).controller!.text, isEmpty);
    expect(api.plantSearches.last, isNull);
    expect(find.byIcon(Icons.close_rounded), findsNothing);
  });

  testWidgets('filters plants by code and active state', (tester) async {
    _useLargeSurface(tester);
    final api = _api();

    await tester.pumpWidget(_app(MasterDataStore(api: api)));
    await tester.pumpAndSettle();
    await _openFilters(tester, 'Plant');

    final codeField = find.byWidgetPredicate(
      (widget) =>
          widget is TextField && widget.decoration?.hintText == 'Kode plant',
    );
    await tester.enterText(codeField, 'PLT-02');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(api.plantCodeFilters.last, 'PLT-02');
    expect(find.text('Plant A'), findsNothing);
    expect(find.text('Warehouse A'), findsOneWidget);

    // The same label also appears on the status card behind the sheet, which
    // comes first in the widget tree.
    await tester.tap(find.text('Tidak aktif').last);
    await tester.pumpAndSettle();

    expect(api.plantActiveFilters.last, isFalse);
    expect(find.text('Warehouse A'), findsOneWidget);
  });

  testWidgets('confirms before deleting a record', (tester) async {
    _useLargeSurface(tester);

    await tester.pumpWidget(_app(MasterDataStore(api: _api())));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.more_vert_rounded).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(find.text('Hapus data master?'), findsOneWidget);
    expect(
      find.text('"Plant A" akan dihapus. Tindakan ini tidak dapat dibatalkan.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(find.text('Plant A'), findsNothing);
    expect(find.text('Data master dihapus.'), findsOneWidget);
  });

  testWidgets('validates the create form before sending', (tester) async {
    _useLargeSurface(tester);

    await tester.pumpWidget(_app(MasterDataStore(api: _api())));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tambah plant'));
    await tester.pumpAndSettle();

    expect(find.text('Kode'), findsOneWidget);
    expect(find.text('Nama'), findsOneWidget);

    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Kode wajib diisi.'), findsOneWidget);
    expect(find.text('Nama wajib diisi.'), findsOneWidget);
  });

  testWidgets('read-only page hides add, edit and delete actions', (
    tester,
  ) async {
    _useLargeSurface(tester);
    final store = MasterDataStore(api: _api());

    await tester.pumpWidget(_app(store, readOnly: true));
    await tester.pumpAndSettle();

    expect(find.text('Tambah plant'), findsNothing);
    expect(find.text('Ubah'), findsNothing);
    expect(find.text('Hapus'), findsNothing);
    // Reads, search and filters remain available.
    expect(find.text('Plant A'), findsOneWidget);
    expect(find.byTooltip('Filter · Plant'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.hintText == 'Cari data master',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(Icons.more_vert_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('Ubah'), findsNothing);
    expect(find.text('Hapus'), findsNothing);
  });

  testWidgets('read-only page keeps the sample history callback', (
    tester,
  ) async {
    _useLargeSurface(tester);
    final api = _api()
      ..samples = const <Sample>[
        Sample(id: 1, code: 'SMP-01', partTypeId: 3, answerKey: Verdict.good),
      ];

    await tester.pumpWidget(_app(MasterDataStore(api: api), readOnly: true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sampel').first);
    await tester.pumpAndSettle();

    final card = tester.widget<MasterDataItemCard>(
      find.byWidgetPredicate(
        (widget) => widget is MasterDataItemCard && widget.title == 'SMP-01',
      ),
    );
    expect(card.onHistory, isNotNull);
    expect(card.onEdit, isNull);
    expect(card.onDelete, isNull);
  });

  testWidgets('active-state filter accepts several values', (tester) async {
    _useLargeSurface(tester);
    final store = MasterDataStore(api: _api());

    await tester.pumpWidget(_app(store));
    await tester.pumpAndSettle();
    await _openFilters(tester, 'Plant');

    await tester.tap(find.text('Aktif').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tidak aktif').last);
    await tester.pumpAndSettle();

    expect(store.plantIsActiveFilters, <bool>[true, false]);
    expect(store.plantIsActiveFilter, isTrue);

    await tester.tap(find.text('Semua').last);
    await tester.pumpAndSettle();
    expect(store.plantIsActiveFilters, isEmpty);
  });
}
