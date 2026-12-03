import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'core/routing/app_routes.dart';
import 'core/routing/signed_in_scope.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/navigation/campus_bottom_nav_bar.dart';
import 'features/auth/services/auth_service.dart';
import 'features/auth/ui/screens/login_screen.dart';
import 'features/auth/ui/screens/onboarding_screen.dart';
import 'features/events/services/event_service.dart';
import 'features/events/ui/controller/events_controller.dart';
import 'features/events/ui/screens/create_event_screen.dart';
import 'features/events/ui/screens/events_screen.dart';
import 'features/facilities/ui/screens/facilities_tab_screen.dart';
import 'features/friends/services/friend_service.dart';
import 'features/friends/ui/screens/friends_tab_screen.dart';
import 'features/home/ui/controller/home_controller.dart';
import 'features/home/ui/screens/home_screen.dart';
import 'features/notifications/repositories/invite_repository.dart';
import 'features/notifications/repositories/notification_repository.dart';
import 'features/notifications/ui/notifications_screen.dart';
import 'features/profile/ui/screens/profile_screen.dart';
import 'features/settings/ui/controller/theme_controller.dart';
import 'features/settings/ui/screens/settings_screen.dart';

class CampusConnectApp extends StatefulWidget {
  const CampusConnectApp({
    super.key,
    required this.authService,
    required this.eventService,
    required this.themeController,
    required this.friends,
    required this.invites,
    required this.notifications,
  });

  final AuthService authService;
  final EventService eventService;
  final ThemeController themeController;
  final FriendService friends;
  final InviteRepository invites;
  final NotificationRepository notifications;

  @override
  State<CampusConnectApp> createState() => _CampusConnectAppState();
}

class _CampusConnectAppState extends State<CampusConnectApp> {
  late Stream<AuthSession> _sessions = widget.authService.watchAuthSession();

  @override
  Widget build(BuildContext context) => StreamBuilder<AuthSession>(
    stream: _sessions,
    builder: (context, snapshot) {
      final session = snapshot.data;
      if (session != null && session.isReady && !snapshot.hasError) {
        return _SignedInApp(
          key: ValueKey(session.uid),
          app: widget,
          session: session,
        );
      }
      final Widget home;
      if (snapshot.hasError) {
        home = Scaffold(
          body: Center(
            child: ShadButton(
              onPressed: () => setState(
                () => _sessions = widget.authService.watchAuthSession(),
              ),
              child: const Text('Retry sign-in'),
            ),
          ),
        );
      } else if (session == null) {
        home = const Scaffold(
          body: Center(child: SizedBox(width: 160, child: ShadProgress())),
        );
      } else if (!session.isSignedIn) {
        home = LoginScreen(authService: widget.authService);
      } else {
        home = OnboardingScreen(
          authService: widget.authService,
          userId: session.uid!,
          email: session.email ?? '',
        );
      }
      return ListenableBuilder(
        listenable: widget.themeController,
        builder: (context, _) => ShadApp(
          title: 'CampusConnect',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: widget.themeController.mode,
          home: home,
        ),
      );
    },
  );
}

class _SignedInApp extends StatefulWidget {
  const _SignedInApp({super.key, required this.app, required this.session});
  final CampusConnectApp app;
  final AuthSession session;

  @override
  State<_SignedInApp> createState() => _SignedInAppState();
}

class _SignedInAppState extends State<_SignedInApp> {
  late final _state = SignedInState(
    widget.session.uid!,
    widget.app.friends,
    widget.app.invites,
    widget.app.notifications,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_state.publish(widget.session.profile!));
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final session = widget.session;
    return ListenableBuilder(
      listenable: app.themeController,
      builder: (context, _) => ShadApp(
        title: 'CampusConnect',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: app.themeController.mode,
        builder: (context, child) => NavigationBarTheme(
          data: NavigationBarTheme.of(context).copyWith(
            labelBehavior: app.themeController.showNavigationLabels
                ? NavigationDestinationLabelBehavior.alwaysShow
                : NavigationDestinationLabelBehavior.alwaysHide,
          ),
          child: SignedInScope(
            _state,
            profile: session.profile!,
            onSignOut: app.authService.signOut,
            child: child!,
          ),
        ),
        home: _CampusTabs(app: app, state: _state),
        routes: {
          AppRoutes.createEvent: (_) => CreateEventScreen(
            eventService: app.eventService,
            authService: app.authService,
            organizerId: _state.userId,
          ),
          AppRoutes.profile: (_) => ProfileScreen(authService: app.authService),
          AppRoutes.settings: (_) =>
              SettingsScreen(themeController: app.themeController),
        },
      ),
    );
  }
}

class _CampusTabs extends StatefulWidget {
  const _CampusTabs({required this.app, required this.state});
  final CampusConnectApp app;
  final SignedInState state;

  @override
  State<_CampusTabs> createState() => _CampusTabsState();
}

class _CampusTabsState extends State<_CampusTabs> {
  final _visited = {CampusDestination.home};

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: widget.state.tab,
    builder: (context, selected, _) {
      _visited.add(selected);
      final app = widget.app;
      return Scaffold(
        body: IndexedStack(
          index: selected.index,
          children: [
            for (final tab in CampusDestination.values)
              if (!_visited.contains(tab))
                const SizedBox.shrink()
              else
                TickerMode(
                  enabled: tab == selected,
                  child: switch (tab) {
                    CampusDestination.home => HomeScreen(
                      controller: HomeController(
                        authService: app.authService,
                        eventService: app.eventService,
                        userId: widget.state.userId,
                      ),
                    ),
                    CampusDestination.events => EventsScreen(
                      controller: EventsController(
                        authService: app.authService,
                        eventService: app.eventService,
                      ),
                    ),
                    CampusDestination.facilities => const FacilitiesTabScreen(),
                    CampusDestination.friends => const FriendsTabScreen(),
                    CampusDestination.notifications => NotificationsScreen(
                      eventService: app.eventService,
                      authService: app.authService,
                    ),
                  },
                ),
          ],
        ),
        bottomNavigationBar: const CampusBottomNavBar(),
      );
    },
  );
}
