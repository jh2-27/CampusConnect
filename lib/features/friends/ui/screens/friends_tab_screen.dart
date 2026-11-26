import 'package:group_project_repo/core/theme/app_theme.dart';
import 'package:group_project_repo/core/widgets/navigation/campus_bottom_nav_bar.dart';
import 'package:material_ui/material_ui.dart';

class FriendsTabScreen extends StatelessWidget {
  const FriendsTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to Home',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('CampusConnect'),
      ),
      body: Center(
        child: Text('Friends page', style: AppTheme.headingLarge(context)),
      ),
      bottomNavigationBar: const CampusBottomNavBar(
        selectedDestination: CampusDestination.friends,
      ),
    );
  }
}
