import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grr/store/theme/theme_store.dart';

import '../../helpers/theme_fakes.dart';

void main() {
  group('ThemeStore', () {
    test('defaults to the system theme', () async {
      final store = ThemeStore(storage: InMemoryThemeStorage());
      await store.restore();

      expect(store.mode, ThemeMode.system);
    });

    test('restores a saved theme mode', () async {
      final storage = InMemoryThemeStorage(storedThemeMode: 'dark');
      final store = ThemeStore(storage: storage);
      await store.restore();

      expect(store.mode, ThemeMode.dark);
    });

    test('falls back to system for an unsupported stored value', () async {
      final storage = InMemoryThemeStorage(storedThemeMode: 'sepia');
      final store = ThemeStore(storage: storage);
      await store.restore();

      expect(store.mode, ThemeMode.system);
    });

    test('falls back to system when the storage cannot be read', () async {
      final storage = InMemoryThemeStorage()..failOnRead = true;
      final store = ThemeStore(storage: storage);
      await store.restore();

      expect(store.mode, ThemeMode.system);
    });

    test('applies and persists a supported mode', () async {
      final storage = InMemoryThemeStorage();
      final store = ThemeStore(storage: storage);
      await store.restore();

      await store.setThemeMode(ThemeMode.light);

      expect(store.mode, ThemeMode.light);
      expect(storage.storedThemeMode, 'light');
    });

    test('keeps the selection when persistence fails', () async {
      final storage = InMemoryThemeStorage()..failOnWrite = true;
      final store = ThemeStore(storage: storage);
      await store.restore();

      await store.setThemeMode(ThemeMode.dark);

      expect(store.mode, ThemeMode.dark);
    });
  });
}
