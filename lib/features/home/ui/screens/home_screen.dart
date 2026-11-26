import 'package:group_project_repo/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ShadTheme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('CampusConnect'), centerTitle: false),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Welcome Home!', style: AppTheme.headingLarge(context)),
            const SizedBox(height: 8),
            Text(
              'Your profile setup is complete.',
              style: AppTheme.body(context)
                  .copyWith(color: colorScheme.mutedForeground),
            ),
          ],
        ),
      ),
    );
  }
}
