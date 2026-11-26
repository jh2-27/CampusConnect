import 'package:group_project_repo/core/theme/app_theme.dart';
import 'package:group_project_repo/core/widgets/navigation/campus_app_bar.dart';
import 'package:group_project_repo/core/widgets/navigation/campus_bottom_nav_bar.dart';
import 'package:group_project_repo/features/home/ui/controller/home_controller.dart';
import 'package:group_project_repo/features/profile/ui/screens/profile_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class HomeScreen extends StatelessWidget {
  final HomeController controller;

  const HomeScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ShadTheme.of(context).colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          CampusAppBar(
            onProfilePressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    ProfileScreen(authService: controller.authService),
              ),
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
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
          ),
        ],
      ),
      bottomNavigationBar: const CampusBottomNavBar(),
    );
  }
}
