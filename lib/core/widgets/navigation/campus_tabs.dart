import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../features/auth/services/auth_service.dart';
import '../../../features/events/services/event_service.dart';
import '../../../features/events/ui/controller/events_controller.dart';
import '../../../features/events/ui/screens/events_screen.dart';
import '../../../features/facilities/ui/screens/facilities_tab_screen.dart';
import '../../../features/friends/ui/screens/friends_tab_screen.dart';
import '../../../features/home/ui/controller/home_controller.dart';
import '../../../features/home/ui/screens/home_screen.dart';
import '../../../features/notifications/ui/notifications_screen.dart';
import '../../routing/signed_in_scope.dart';
import 'campus_bottom_nav_bar.dart';
import 'create_event_button.dart';

class CampusTabs extends StatefulWidget {
  const CampusTabs({
    super.key,
    required this.authService,
    required this.eventService,
    required this.state,
  });
  final AuthService authService;
  final EventService eventService;
  final SignedInState state;

  @override
  State<CampusTabs> createState() => _CampusTabsState();
}

class _CampusTabsState extends State<CampusTabs> {
  final _visited = {CampusDestination.home};
  late final _homeController = HomeController(
    authService: widget.authService,
    eventService: widget.eventService,
    userId: widget.state.userId,
  );
  late final _eventsController = EventsController(
    authService: widget.authService,
    eventService: widget.eventService,
  );

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: widget.state.tab,
    builder: (context, selected, _) {
      _visited.add(selected);
      return Scaffold(
        backgroundColor: ShadTheme.of(context).colorScheme.background,
        floatingActionButton: switch (selected) {
          CampusDestination.home ||
          CampusDestination.events ||
          CampusDestination.facilities => const CreateEventButton(),
          CampusDestination.friends || CampusDestination.notifications => null,
        },
        body: IndexedStack(
          index: selected.index,
          children: [
            for (final tab in CampusDestination.values)
              if (!_visited.contains(tab))
                const SizedBox.shrink()
              else
                TickerMode(
                  enabled: tab == selected,
                  child: ExcludeFocus(
                    excluding: tab != selected,
                    child: switch (tab) {
                      CampusDestination.home => HomeScreen(
                        controller: _homeController,
                      ),
                      CampusDestination.events => EventsScreen(
                        controller: _eventsController,
                      ),
                      CampusDestination.facilities => FacilitiesTabScreen(
                        authService: widget.authService,
                        eventService: widget.eventService,
                      ),
                      CampusDestination.friends => const FriendsTabScreen(),
                      CampusDestination.notifications => NotificationsScreen(
                        eventService: widget.eventService,
                        authService: widget.authService,
                      ),
                    },
                  ),
                ),
          ],
        ),
        bottomNavigationBar: const CampusBottomNavBar(),
      );
    },
  );
}
