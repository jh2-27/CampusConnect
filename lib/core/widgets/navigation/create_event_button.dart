import 'package:group_project_repo/core/routing/app_routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class CreateEventButton extends StatelessWidget {
  const CreateEventButton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return FloatingActionButton.extended(
      tooltip: 'Create an event',
      backgroundColor: colors.primary,
      foregroundColor: colors.primaryForeground,
      onPressed: () => Navigator.of(context).pushNamed(AppRoutes.createEvent),
      icon: const Icon(Icons.add),
      label: const Text('Create event'),
    );
  }
}
