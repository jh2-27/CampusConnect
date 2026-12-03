import 'package:flutter_test/flutter_test.dart';
import 'package:group_project_repo/features/settings/ui/controller/theme_controller.dart';
import 'package:group_project_repo/features/settings/ui/screens/settings_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('navigation labels default on and the settings toggle persists', (
    tester,
  ) async {
    final preferences = _MemoryPreferences();
    final controller = await ThemeController.load(preferences: preferences);
    addTearDown(controller.dispose);
    expect(controller.showNavigationLabels, isTrue);

    await tester.pumpWidget(
      ShadApp(
        theme: ShadThemeData(
          brightness: Brightness.light,
          colorScheme: const ShadZincColorScheme.light(),
          textTheme: ShadTextTheme(family: 'Ahem'),
        ),
        home: SettingsScreen(themeController: controller),
      ),
    );
    final label = find.text('Show navigation labels');
    final toggle = find.byType(ShadSwitch);
    expect(tester.widget<ShadSwitch>(toggle).value, isTrue);

    await tester.tap(label);
    await tester.pumpAndSettle();
    expect(tester.widget<ShadSwitch>(toggle).value, isFalse);
    final restored = await ThemeController.load(preferences: preferences);
    addTearDown(restored.dispose);
    expect(restored.showNavigationLabels, isFalse);
    expect(restored.mode, ThemeMode.dark);

    await tester.tap(label);
    await tester.pumpAndSettle();
    expect(tester.widget<ShadSwitch>(toggle).value, isTrue);
    final restoredAgain = await ThemeController.load(preferences: preferences);
    addTearDown(restoredAgain.dispose);
    expect(restoredAgain.showNavigationLabels, isTrue);
  });
}

class _MemoryPreferences implements SharedPreferencesAsync {
  final _values = <String, Object>{'themeMode': 'dark'};

  @override
  Future<bool?> getBool(String key) async => _values[key] as bool?;

  @override
  Future<String?> getString(String key) async => _values[key] as String?;

  @override
  Future<void> setBool(String key, bool value) async {
    _values[key] = value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
