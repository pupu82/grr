import 'package:flutter/material.dart';

import '../../utils/storage.dart';

/// Owns the application theme preference.
///
/// The device setting is the default. An explicit user choice is persisted and
/// restored at startup; a corrupt preference falls back to [ThemeMode.system].
class ThemeStore extends ChangeNotifier {
  ThemeStore({required this._storage});

  final ThemeStorage _storage;

  static const ThemeMode defaultMode = ThemeMode.system;

  ThemeMode _mode = defaultMode;

  /// Active theme mode.
  ThemeMode get mode => _mode;

  /// Reads the saved preference, falling back to the system setting.
  Future<void> restore() async {
    String? storedMode;
    try {
      storedMode = await _storage.readThemeMode();
    } on Exception catch (error) {
      // A broken preference must never block startup.
      debugPrint('[theme] Failed to read saved theme: $error');
    }

    _mode = _parse(storedMode) ?? defaultMode;
    notifyListeners();
  }

  /// Applies [mode] and persists it.
  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _mode) {
      return;
    }

    _mode = mode;
    notifyListeners();

    try {
      await _storage.writeThemeMode(_storageValue(mode));
    } on Exception catch (error) {
      debugPrint('[theme] Failed to persist theme: $error');
    }
  }

  static ThemeMode? _parse(String? value) {
    return switch (value?.trim().toLowerCase()) {
      'system' => ThemeMode.system,
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => null,
    };
  }

  static String _storageValue(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => 'system',
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
    };
  }
}
