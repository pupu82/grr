import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grr/generated/localization/app_localizations.dart';
import 'package:grr/model/master_data/part_type.dart';
import 'package:grr/model/master_data/plant.dart';
import 'package:grr/model/master_data/team.dart';
import 'package:grr/pages/master_data/master_data_page.dart';
import 'package:grr/store/master_data/master_data_store.dart';
import 'package:grr/theme/app_theme.dart';
import 'package:grr/utils/app_exception.dart';
import 'package:provider/provider.dart';

import '../../helpers/master_data_fakes.dart';

Widget _app(MasterDataStore store) {
  return ChangeNotifierProvider<MasterDataStore>.value(
    value: store,
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: MasterDataPage()),
    ),
  );
}

void _useLargeSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 2200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

FakeMasterDataApi _api() {
  return FakeMasterDataApi(
    plants: const [
      Plant(id: 1, code: 'PLT-01', name: 'Plant A'),
      Plant(id: 2, code: 'PLT-02', name: 'Warehouse A', isActive: false),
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
}
