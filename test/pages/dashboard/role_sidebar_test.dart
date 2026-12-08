import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/constants/app_enums.dart';
import 'package:aaa/generated/localization/app_localizations.dart';
import 'package:aaa/model/user/user.dart';
import 'package:aaa/pages/dashboard/role_sidebar.dart';
import 'package:aaa/store/master_data/master_data_store.dart';
import 'package:aaa/theme/app_theme.dart';

Widget _app({
  required UserRole? role,
  required VoidCallback? onOpenActivityLogs,
  String name = 'User',
  MasterDataSection? selectedSection,
  ValueChanged<MasterDataSection>? onSelectMasterData,
  VoidCallback? onLogout,
  ThemeData? theme,
}) {
  return MaterialApp(
    theme: theme ?? AppTheme.light(),
    locale: const Locale('id'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      appBar: AppBar(title: const Text('Test')),
      drawer: RoleSidebar(
        user: User(
          uuid: 'user-uuid',
          employeeCode: 'EMP-1',
          name: name,
          role: role,
        ),
        selectedSection: selectedSection,
        onSelectMasterData: onSelectMasterData,
        onOpenUsers: null,
        onOpenActivityLogs: onOpenActivityLogs,
        onCreateSession: null,
        onOpenSettings: () {},
        onRefresh: () {},
        onLogout: onLogout,
      ),
      body: const SizedBox.shrink(),
    ),
  );
}

Future<void> _openDrawer(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.menu));
  await tester.pumpAndSettle();
}

Color _menuIconBackground(WidgetTester tester, String label) {
  final tile = tester.widget<ListTile>(find.widgetWithText(ListTile, label));
  final leading = tile.leading! as Container;
  return (leading.decoration! as BoxDecoration).color!;
}

void main() {
  testWidgets('shows the activity log menu for an admin with access', (
    tester,
  ) async {
    var opened = 0;

    await tester.pumpWidget(
      _app(role: UserRole.admin, onOpenActivityLogs: () => opened++),
    );
    await _openDrawer(tester);

    expect(find.text('Log aktivitas'), findsOneWidget);

    await tester.tap(find.text('Log aktivitas'));
    await tester.pumpAndSettle();

    expect(opened, 1);
  });

  testWidgets('hides the activity log menu when no callback is supplied', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(role: UserRole.admin, onOpenActivityLogs: null),
    );
    await _openDrawer(tester);

    expect(find.text('Log aktivitas'), findsNothing);
  });

  testWidgets('hides the activity log menu for an inspector', (tester) async {
    await tester.pumpWidget(
      _app(
        role: UserRole.inspector,
        onOpenActivityLogs: () => fail('Inspector must not see the log menu'),
      ),
    );
    await _openDrawer(tester);

    expect(find.text('Log aktivitas'), findsNothing);
  });

  testWidgets('shows the account identity in the polished header', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(role: UserRole.admin, onOpenActivityLogs: () {}, name: 'Rina'),
    );
    await _openDrawer(tester);

    expect(find.text('Rina'), findsOneWidget);
    expect(find.textContaining('EMP-1'), findsOneWidget);

    final logoutTile = tester.widget<ListTile>(
      find.widgetWithText(ListTile, 'Keluar'),
    );
    expect(logoutTile.enabled, isFalse);
  });

  testWidgets('uses localized section labels without forcing uppercase', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(role: UserRole.admin, onOpenActivityLogs: () {}),
    );
    await _openDrawer(tester);

    expect(find.text('Administrasi'), findsOneWidget);
    expect(find.text('Umum'), findsOneWidget);
    expect(find.text('ADMINISTRASI'), findsNothing);
  });

  testWidgets('marks the selected master data section and keeps its callback', (
    tester,
  ) async {
    final selectedSections = <MasterDataSection>[];

    await tester.pumpWidget(
      _app(
        role: UserRole.admin,
        onOpenActivityLogs: () {},
        selectedSection: MasterDataSection.plants,
        onSelectMasterData: selectedSections.add,
      ),
    );
    await _openDrawer(tester);

    final plantTile = find.widgetWithText(ListTile, 'Plant');
    expect(plantTile, findsOneWidget);
    expect(tester.widget<ListTile>(plantTile).selected, isTrue);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    await tester.tap(plantTile);
    await tester.pumpAndSettle();

    expect(selectedSections, const <MasterDataSection>[
      MasterDataSection.plants,
    ]);
  });

  testWidgets('swaps light sidebar and menu icon backgrounds', (tester) async {
    await tester.pumpWidget(
      _app(role: UserRole.inspector, onOpenActivityLogs: null),
    );
    await _openDrawer(tester);

    final drawer = tester.widget<Drawer>(find.byType(Drawer));
    expect(drawer.backgroundColor, AppPalette.light.surfaceRaised);
    expect(_menuIconBackground(tester, 'Pengaturan'), AppPalette.light.surface);
  });

  testWidgets('keeps the dark sidebar background on the theme default', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        role: UserRole.inspector,
        onOpenActivityLogs: null,
        theme: AppTheme.dark(),
      ),
    );
    await _openDrawer(tester);

    final drawer = tester.widget<Drawer>(find.byType(Drawer));
    expect(drawer.backgroundColor, isNull);
    expect(
      _menuIconBackground(tester, 'Pengaturan'),
      AppPalette.dark.surfaceRaised.withValues(alpha: 0.7),
    );
  });
}
