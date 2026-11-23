import 'package:grr/utils/storage.dart';

/// In-memory [ThemeStorage] used by unit and widget tests.
class InMemoryThemeStorage implements ThemeStorage {
  InMemoryThemeStorage({this.storedThemeMode});

  String? storedThemeMode;
  bool failOnRead = false;
  bool failOnWrite = false;

  @override
  Future<String?> readThemeMode() async {
    if (failOnRead) {
      throw Exception('storage unavailable');
    }
    return storedThemeMode;
  }

  @override
  Future<void> writeThemeMode(String mode) async {
    if (failOnWrite) {
      throw Exception('storage unavailable');
    }
    storedThemeMode = mode;
  }
}
