import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ChangeNotifier {
  ThemeController._(this._preferences, this._mode);

  static const _key = 'themeMode';
  final SharedPreferencesAsync _preferences;
  ThemeMode _mode;
  bool _saving = false;

  ThemeMode get mode => _mode;
  bool get isSaving => _saving;

  static Future<ThemeController> load() async {
    final preferences = SharedPreferencesAsync();
    String? saved;
    try {
      saved = await preferences.getString(_key);
    } on Exception catch (error) {
      debugPrint('Could not load the saved theme: $error');
    }
    final mode = switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    return ThemeController._(preferences, mode);
  }

  Future<void> setMode(ThemeMode mode) async {
    if (_saving || mode == _mode) return;
    _saving = true;
    notifyListeners();
    try {
      await _preferences.setString(_key, mode.name);
      _mode = mode;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
