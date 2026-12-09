import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/components/buttons/app_button.dart';
import 'package:aaa/components/common/language_dropdown.dart';
import 'package:aaa/constants/app_enums.dart';
import 'package:aaa/generated/localization/app_localizations.dart';
import 'package:aaa/model/auth/auth_session.dart';
import 'package:aaa/model/user/user.dart';
import 'package:aaa/pages/auth/login_page.dart';
import 'package:aaa/store/auth/auth_store.dart';
import 'package:aaa/theme/app_theme.dart';
import 'package:aaa/utils/app_exception.dart';
import 'package:provider/provider.dart';

import '../../helpers/auth_fakes.dart';

Widget _app(AuthStore store, {bool showViewComponentsAction = true}) {
  return ChangeNotifierProvider<AuthStore>.value(
    value: store,
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: LoginPage(showViewComponentsAction: showViewComponentsAction),
    ),
  );
}

void _useLargeSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 2200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

AuthSession _session() {
  return const AuthSession(
    token: 'token-1',
    user: User(
      uuid: 'uuid-1',
      employeeCode: 'EMP-0001',
      name: 'Rina',
      role: UserRole.inspector,
      status: AccountStatus.active,
    ),
  );
}

void main() {
  testWidgets('keeps the language selector on the login screen', (
    tester,
  ) async {
    _useLargeSurface(tester);
    final store = AuthStore(
      api: FakeAuthApi(),
      storage: InMemorySessionStorage(),
    );
    await store.restoreSession();

    await tester.pumpWidget(_app(store));
    await tester.pumpAndSettle();

    expect(find.byType(LanguageDropdown), findsOneWidget);
    expect(find.text('PT TKG TAEKWANG INDONESIA'), findsOneWidget);
    expect(find.text('Digital AAA System'), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/images/logo/TKG/TKG_WHITE.png')),
      findsOneWidget,
    );
  });

  testWidgets('uses the localized employee-code placeholder', (tester) async {
    _useLargeSurface(tester);
    final store = AuthStore(
      api: FakeAuthApi(),
      storage: InMemorySessionStorage(),
    );
    await store.restoreSession();

    await tester.pumpWidget(_app(store));
    await tester.pumpAndSettle();

    expect(find.text('Contoh: TT12345678'), findsOneWidget);
    expect(find.text('inspector01@taekwang.co.id'), findsNothing);
  });

  testWidgets('validates empty credentials before calling the API', (
    tester,
  ) async {
    _useLargeSurface(tester);
    final api = FakeAuthApi();
    final store = AuthStore(api: api, storage: InMemorySessionStorage());
    await store.restoreSession();

    await tester.pumpWidget(_app(store));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AppButton));
    await tester.pump();

    expect(find.text('TT ID wajib diisi.'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
    expect(api.loginCalls, isEmpty);
  });

  testWidgets('submits trimmed credentials and authenticates', (tester) async {
    _useLargeSurface(tester);
    final api = FakeAuthApi()..loginResult = _session();
    final store = AuthStore(api: api, storage: InMemorySessionStorage());
    await store.restoreSession();

    await tester.pumpWidget(_app(store));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '  EMP-0001  ');
    await tester.enterText(find.byType(TextField).at(1), 'secret');
    await tester.tap(find.byType(AppButton));
    await tester.pumpAndSettle();

    expect(api.loginCalls.single.employeeCode, 'EMP-0001');
    expect(store.status, AuthStatus.authenticated);
  });

  testWidgets('shows the backend error message', (tester) async {
    _useLargeSurface(tester);
    final api = FakeAuthApi()
      ..loginError = const AppException(kind: AppExceptionKind.unauthorized);
    final store = AuthStore(api: api, storage: InMemorySessionStorage());
    await store.restoreSession();

    await tester.pumpWidget(_app(store));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'EMP-0001');
    await tester.enterText(find.byType(TextField).at(1), 'wrong');
    await tester.tap(find.byType(AppButton));
    await tester.pumpAndSettle();

    expect(
      find.text('Sesi Anda telah berakhir. Silakan masuk kembali.'),
      findsOneWidget,
    );
    expect(store.status, isNot(AuthStatus.authenticated));
  });

  testWidgets(
    'shows viewComponentsAction when enabled and settingsAction with icon',
    (tester) async {
      _useLargeSurface(tester);
      final store = AuthStore(
        api: FakeAuthApi(),
        storage: InMemorySessionStorage(),
      );
      await store.restoreSession();

      await tester.pumpWidget(_app(store, showViewComponentsAction: true));
      await tester.pumpAndSettle();

      expect(find.text('Lihat komponen UI'), findsOneWidget);
      expect(find.text('·'), findsOneWidget);
      expect(find.text('Pengaturan'), findsOneWidget);
      expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
    },
  );

  testWidgets('hides viewComponentsAction and separator when disabled', (
    tester,
  ) async {
    _useLargeSurface(tester);
    final store = AuthStore(
      api: FakeAuthApi(),
      storage: InMemorySessionStorage(),
    );
    await store.restoreSession();

    await tester.pumpWidget(_app(store, showViewComponentsAction: false));
    await tester.pumpAndSettle();

    expect(find.text('Lihat komponen UI'), findsNothing);
    expect(find.text('·'), findsNothing);
    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
  });
}
