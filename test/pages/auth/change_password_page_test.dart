import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grr/components/buttons/app_button.dart';
import 'package:grr/constants/app_enums.dart';
import 'package:grr/generated/localization/app_localizations.dart';
import 'package:grr/model/auth/auth_session.dart';
import 'package:grr/model/user/user.dart';
import 'package:grr/pages/auth/change_password_page.dart';
import 'package:grr/router/app_router.dart';
import 'package:grr/store/auth/auth_store.dart';
import 'package:grr/theme/app_theme.dart';
import 'package:grr/utils/app_exception.dart';
import 'package:provider/provider.dart';

import '../../helpers/auth_fakes.dart';

Widget _app(
  AuthStore store, {
  Widget home = const ChangePasswordPage(forced: true),
}) {
  return ChangeNotifierProvider<AuthStore>.value(
    value: store,
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
}

void _useLargeSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 2200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

const _user = User(
  uuid: 'uuid-1',
  employeeCode: 'EMP-0001',
  name: 'Rina',
  role: UserRole.inspector,
  status: AccountStatus.active,
  mustChangePassword: true,
);

Future<AuthStore> _store(FakeAuthApi api) async {
  final storage = InMemorySessionStorage()
    ..storedSession = const AuthSession(token: 'token-1', user: _user);
  final store = AuthStore(api: api, storage: storage);
  await store.restoreSession();
  return store;
}

Future<void> _fill(
  WidgetTester tester, {
  required String current,
  required String password,
  required String confirmation,
}) async {
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), current);
  await tester.enterText(fields.at(1), password);
  await tester.enterText(fields.at(2), confirmation);
  await tester.pump();
}

void main() {
  testWidgets('validates the password rules before calling the API', (
    tester,
  ) async {
    _useLargeSurface(tester);
    final api = FakeAuthApi();
    final store = await _store(api);

    await tester.pumpWidget(_app(store));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AppButton));
    await tester.pump();

    expect(find.text('Kata sandi saat ini wajib diisi.'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
    expect(api.changePasswordCalls, isEmpty);

    await _fill(
      tester,
      current: 'temporary',
      password: 'short',
      confirmation: 'short',
    );
    await tester.tap(find.byType(AppButton));
    await tester.pump();

    expect(find.text('Kata sandi minimal 8 karakter.'), findsWidgets);
    expect(api.changePasswordCalls, isEmpty);

    await _fill(
      tester,
      current: 'temporary',
      password: 'temporary',
      confirmation: 'temporary',
    );
    await tester.tap(find.byType(AppButton));
    await tester.pump();

    expect(
      find.text('Kata sandi baru harus berbeda dari kata sandi saat ini.'),
      findsOneWidget,
    );
    expect(api.changePasswordCalls, isEmpty);
  });

  testWidgets('submits a valid change and clears the mandatory flag', (
    tester,
  ) async {
    _useLargeSurface(tester);
    final api = FakeAuthApi();
    final store = await _store(api);

    await tester.pumpWidget(_app(store));
    await tester.pumpAndSettle();
    await _fill(
      tester,
      current: 'temporary',
      password: 'new-secret',
      confirmation: 'new-secret',
    );
    await tester.tap(find.byType(AppButton));
    await tester.pumpAndSettle();

    expect(api.changePasswordCalls, hasLength(1));
    expect(api.changePasswordCalls.single.currentPassword, 'temporary');
    expect(store.mustChangePassword, isFalse);
    expect(find.text('Kata sandi diubah'), findsOneWidget);
  });

  testWidgets('shows the backend field error under the current password', (
    tester,
  ) async {
    _useLargeSurface(tester);
    final api = FakeAuthApi()
      ..changePasswordError = const AppException(
        kind: AppExceptionKind.validation,
        fieldErrors: <String, String>{
          'current_password': 'Kata sandi saat ini salah.',
        },
      );
    final store = await _store(api);

    await tester.pumpWidget(_app(store));
    await tester.pumpAndSettle();
    await _fill(
      tester,
      current: 'wrong',
      password: 'new-secret',
      confirmation: 'new-secret',
    );
    await tester.tap(find.byType(AppButton));
    await tester.pumpAndSettle();

    expect(find.text('Kata sandi saat ini salah.'), findsOneWidget);
    expect(store.mustChangePassword, isTrue);
  });

  testWidgets('the gate blocks the dashboard while a change is required', (
    tester,
  ) async {
    _useLargeSurface(tester);
    final store = await _store(FakeAuthApi());

    await tester.pumpWidget(_app(store, home: const AuthGate()));
    await tester.pumpAndSettle();

    expect(find.byType(ChangePasswordPage), findsOneWidget);
    expect(find.text('Kata sandi harus diubah'), findsOneWidget);
  });
}
