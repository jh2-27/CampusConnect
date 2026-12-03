import 'package:group_project_repo/core/theme/app_theme.dart';
import 'package:group_project_repo/core/widgets/navigation/campus_bottom_nav_bar.dart';
import 'package:group_project_repo/core/widgets/navigation/create_event_button.dart';
import 'package:group_project_repo/features/settings/ui/controller/theme_controller.dart';
import 'package:material_ui/material_ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.themeController});

  final ThemeController themeController;

  Future<void> _selectTheme(BuildContext context, ThemeMode? mode) async {
    if (mode == null) return;
    try {
      await themeController.setMode(mode);
    } on Exception {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save the theme. Try again.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      floatingActionButton: const CreateEventButton(),
      body: ListenableBuilder(
        listenable: themeController,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 88),
          children: [
            Text('Theme', style: AppTheme.headingSmall(context)),
            const SizedBox(height: 8),
            RadioGroup<ThemeMode>(
              groupValue: themeController.mode,
              onChanged: (mode) => _selectTheme(context, mode),
              child: Column(
                children: [
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.light,
                    title: const Text('Light'),
                    enabled: !themeController.isSaving,
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.dark,
                    title: const Text('Dark'),
                    enabled: !themeController.isSaving,
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.system,
                    title: const Text('System'),
                    subtitle: const Text('Follow your device appearance'),
                    enabled: !themeController.isSaving,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const CampusBottomNavBar(
        selectedDestination: CampusDestination.settings,
      ),
    );
  }
}
