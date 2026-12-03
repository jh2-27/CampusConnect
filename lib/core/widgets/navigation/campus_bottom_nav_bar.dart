import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show NavigationBar, NavigationDestination;
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../routing/signed_in_scope.dart';

enum CampusDestination { home, events, facilities, friends, notifications }

class CampusBottomNavBar extends StatelessWidget {
  const CampusBottomNavBar({super.key});

  static void select(BuildContext context, CampusDestination destination) {
    final scope = SignedInScope.maybeOf(context);
    if (scope == null) return;
    scope.tab.value = destination;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final scope = SignedInScope.of(context);
    final theme = ShadTheme.of(context);
    return ValueListenableBuilder(
      valueListenable: scope.tab,
      builder: (context, selected, _) => NavigationBar(
        selectedIndex: selected.index,
        onDestinationSelected: (index) =>
            select(context, CampusDestination.values[index]),
        backgroundColor: theme.colorScheme.background,
        indicatorColor: theme.colorScheme.muted,
        elevation: 0,
        height: 72,
        destinations: const [
          NavigationDestination(icon: Icon(LucideIcons.house), label: 'Home'),
          NavigationDestination(
            icon: Icon(LucideIcons.calendarRange),
            label: 'Events',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.buildingComplex),
            label: 'Facilities',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.userRoundGroup),
            label: 'Friends',
          ),
          NavigationDestination(
            icon: _NotificationsIcon(),
            label: 'Notifications',
          ),
        ],
      ),
    );
  }
}

class _NotificationsIcon extends StatelessWidget {
  const _NotificationsIcon();

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return ValueListenableBuilder(
      valueListenable: SignedInScope.of(context).unread,
      builder: (context, unread, _) => Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(LucideIcons.bell),
          if (unread)
            Positioned(
              top: -1,
              right: -1,
              child: Semantics(
                label: 'Unread notifications',
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.destructive,
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox.square(dimension: 8),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
