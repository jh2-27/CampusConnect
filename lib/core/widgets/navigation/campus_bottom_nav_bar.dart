import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show NavigationBar, NavigationBarTheme, NavigationDestination, Theme;
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../routing/signed_in_scope.dart';

class CampusBottomNavBar extends StatelessWidget {
  const CampusBottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = SignedInScope.of(context);
    final colors = ShadTheme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.labelMedium;

    Color foreground(Set<WidgetState> states) =>
        states.contains(WidgetState.selected)
        ? colors.foreground
        : colors.mutedForeground;

    return NavigationBarTheme(
      data: NavigationBarTheme.of(context).copyWith(
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(size: 24, color: foreground(states)),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => labelStyle?.copyWith(color: foreground(states)),
        ),
      ),
      child: ValueListenableBuilder(
        valueListenable: scope.tab,
        builder: (context, selected, _) => NavigationBar(
          selectedIndex: selected.index,
          onDestinationSelected: (index) =>
              SignedInScope.selectTab(context, CampusDestination.values[index]),
          backgroundColor: colors.background,
          indicatorColor: colors.muted,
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
