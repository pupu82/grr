import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aaa/components/common/language_dropdown.dart';
import 'package:aaa/generated/localization/app_localizations.dart';
import 'package:aaa/pages/auth/register_page.dart';
import 'package:aaa/store/auth/auth_store.dart';
import 'package:aaa/theme/app_theme.dart';
import 'package:provider/provider.dart';

import '../../helpers/auth_fakes.dart';

Widget _app(AuthStore store) {
  return ChangeNotifierProvider<AuthStore>.value(
    value: store,
    child: MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const RegisterPage(),
    ),
  );
}

void main() {
  testWidgets('keeps the language selector on the register screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final store = AuthStore(
      api: FakeAuthApi(),
      storage: InMemorySessionStorage(),
    );
    await store.restoreSession();

    await tester.pumpWidget(_app(store));
    await tester.pumpAndSettle();

    expect(find.byType(LanguageDropdown), findsOneWidget);
  });
}
