import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grr/generated/localization/app_localizations.dart';
import 'package:grr/pages/settings/settings_page.dart';
import 'package:grr/store/locale/locale_store.dart';
import 'package:grr/store/theme/theme_store.dart';
import 'package:grr/theme/app_theme.dart';
import 'package:provider/provider.dart';

import '../../helpers/locale_fakes.dart';
import '../../helpers/theme_fakes.dart';

Widget _app(LocaleStore store, {ThemeStore? themeStore}) {
  final resolvedThemeStore =
      themeStore ?? ThemeStore(storage: InMemoryThemeStorage());

  return MultiProvider(
    providers: [
      ChangeNotifierProvider<LocaleStore>.value(value: store),
      ChangeNotifierProvider<ThemeStore>.value(value: resolvedThemeStore),
    ],
    child: const _LocalizedApp(),
  );
}

class _LocalizedApp extends StatelessWidget {
  const _LocalizedApp();

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleStore>().locale;
    final themeMode = context.watch<ThemeStore>().mode;

    return MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const SettingsPage(),
    );
  }
}

void main() {
  testWidgets('marks the active language and lists every option', (
    tester,
  ) async {
    final store = LocaleStore(storage: InMemoryLocaleStorage());
    await store.restore();

    await tester.pumpWidget(_app(store));
    await tester.pumpAndSettle();

    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.text('Bahasa Indonesia'), findsOneWidget);
    expect(find.text('English (US)'), findsOneWidget);
    expect(find.text('한국어'), findsOneWidget);
    expect(find.text('Tampilan'), findsOneWidget);
    expect(find.text('Ikuti sistem'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsNWidgets(2));
  });

  testWidgets('switches language and persists the selection', (tester) async {
    final storage = InMemoryLocaleStorage();
    final store = LocaleStore(storage: storage);
    await store.restore();

    await tester.pumpWidget(_app(store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('English (US)'));
    await tester.pumpAndSettle();

    expect(store.locale, const Locale('en'));
    expect(storage.storedLanguageCode, 'en');
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsNWidgets(2));
  });

  testWidgets('selects and persists the interface theme', (tester) async {
    final themeStorage = InMemoryThemeStorage();
    final themeStore = ThemeStore(storage: themeStorage);
    await themeStore.restore();

    await tester.pumpWidget(
      _app(
        LocaleStore(storage: InMemoryLocaleStorage()),
        themeStore: themeStore,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ikuti sistem'), findsOneWidget);
    expect(find.text('Terang'), findsOneWidget);
    expect(find.text('Gelap'), findsOneWidget);

    await tester.tap(find.text('Gelap'));
    await tester.pumpAndSettle();

    expect(themeStore.mode, ThemeMode.dark);
    expect(themeStorage.storedThemeMode, 'dark');
    expect(
      Theme.of(tester.element(find.byType(SettingsPage))).brightness,
      Brightness.dark,
    );
  });
}
