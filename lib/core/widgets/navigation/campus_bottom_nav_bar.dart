import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show Icons, NavigationBar, NavigationDestination;
import 'package:shadcn_ui/shadcn_ui.dart';

/// The destinations displayed by [CampusBottomNavBar].
enum CampusDestination { home, events, facilities, friends }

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
      backgroundColor: theme.colorScheme.background,
      indicatorColor: theme.colorScheme.muted,
      elevation: 0,
      height: 72,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.event_outlined),
          selectedIcon: Icon(Icons.event),
          label: 'Events',
        ),
        NavigationDestination(
          icon: Icon(Icons.apartment_outlined),
          selectedIcon: Icon(Icons.apartment),
          label: 'Facilities',
        ),
        NavigationDestination(
          icon: Icon(Icons.groups_outlined),
          selectedIcon: Icon(Icons.groups),
          label: 'Friends',
        ),
      ],
    );
  }
}
