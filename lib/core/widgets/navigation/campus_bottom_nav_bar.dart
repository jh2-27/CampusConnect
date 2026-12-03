import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show NavigationBar, NavigationDestination;
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:group_project_repo/core/routing/app_routes.dart';

/// The destinations displayed by [CampusBottomNavBar].
enum CampusDestination { home, events, facilities, friends, settings }

/// Material navigation bar
class CampusBottomNavBar extends StatelessWidget {
  const CampusBottomNavBar({
    super.key,
    this.selectedDestination = CampusDestination.home,
  });

  final CampusDestination selectedDestination;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return NavigationBar(
      selectedIndex: selectedDestination.index,
      onDestinationSelected: (index) {
        final destination = CampusDestination.values[index];
        if (destination == selectedDestination) return;

        final navigator = Navigator.of(context);
        final routeName = switch (destination) {
          CampusDestination.home => AppRoutes.home,
          CampusDestination.events => AppRoutes.events,
          CampusDestination.facilities => AppRoutes.facilities,
          CampusDestination.friends => AppRoutes.friends,
          CampusDestination.settings => AppRoutes.settings,
        };
        navigator.pushNamed(routeName);
      },
      backgroundColor: theme.colorScheme.background,
      indicatorColor: theme.colorScheme.muted,
      elevation: 0,
      height: 72,
      destinations: const [
        NavigationDestination(
          icon: Icon(LucideIcons.house),
          selectedIcon: Icon(LucideIcons.house),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(LucideIcons.calendarRange),
          selectedIcon: Icon(LucideIcons.calendarRange),
          label: 'Events',
        ),
        NavigationDestination(
          icon: Icon(LucideIcons.buildingComplex),
          selectedIcon: Icon(LucideIcons.buildingComplex),
          label: 'Facilities',
        ),
        NavigationDestination(
          icon: Icon(LucideIcons.userRoundGroup),
          selectedIcon: Icon(LucideIcons.userRoundGroup),
          label: 'Friends',
        ),
        NavigationDestination(
          icon: Icon(LucideIcons.settings),
          selectedIcon: Icon(LucideIcons.settings),
          label: 'Settings',
        ),
      ],
    );
  }
}
