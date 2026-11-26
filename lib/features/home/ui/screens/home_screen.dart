import 'package:group_project_repo/core/theme/app_theme.dart';
import 'package:group_project_repo/features/home/ui/controller/home_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class HomeScreen extends StatelessWidget {
  final HomeController controller;

  const HomeScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ShadTheme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CampusConnect'),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              try {
                await controller.signOut();
              } catch (error) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Could not sign out: $error')),
                );
              }
            },
          ),
        ],
      ),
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
