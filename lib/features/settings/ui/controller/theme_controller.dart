import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends ChangeNotifier {
  ThemeController._(this._preferences, this._mode, this._showNavigationLabels);

  static const _themeKey = 'themeMode';
  static const _navigationLabelsKey = 'showNavigationLabels';
  final SharedPreferencesAsync _preferences;
  ThemeMode _mode;
  bool _showNavigationLabels;
  bool _saving = false;

  ThemeMode get mode => _mode;
  bool get showNavigationLabels => _showNavigationLabels;
  bool get isSaving => _saving;

  static Future<ThemeController> load({
    SharedPreferencesAsync? preferences,
  }) async {
    preferences ??= SharedPreferencesAsync();
    String? saved;
    try {
      saved = await preferences.getString(_themeKey);
    } on Exception catch (error) {
      debugPrint('Could not load the saved theme: $error');
    }
    final mode = switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    var showNavigationLabels = true;
    try {
      showNavigationLabels =
          await preferences.getBool(_navigationLabelsKey) ?? true;
    } on Exception catch (error) {
      debugPrint(
        'Could not load the saved navigation label preference: $error',
      );
    }
    return ThemeController._(preferences, mode, showNavigationLabels);
  }

  Future<void> setMode(ThemeMode mode) async {
    if (mode == _mode) return;
    await _save(() async {
      await _preferences.setString(_themeKey, mode.name);
      _mode = mode;
    });
  }

  Future<void> setShowNavigationLabels(bool show) async {
    if (show == _showNavigationLabels) return;
    await _save(() async {
      await _preferences.setBool(_navigationLabelsKey, show);
      _showNavigationLabels = show;
    });
  }

  Future<void> _save(Future<void> Function() save) async {
    if (_saving) return;
    _saving = true;
    notifyListeners();
    try {
      await save();
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
