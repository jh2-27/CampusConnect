import 'package:group_project_repo/core/routing/app_routes.dart';
import 'package:group_project_repo/features/auth/ui/screens/onboarding_screen.dart';
import 'package:group_project_repo/features/home/ui/screens/home_screen.dart';
import 'package:group_project_repo/features/home/ui/controller/home_controller.dart';
import 'package:group_project_repo/features/events/ui/screens/events_screen.dart';
import 'package:group_project_repo/features/events/ui/screens/create_event_screen.dart';
import 'package:group_project_repo/features/events/services/event_service.dart';
import 'package:group_project_repo/features/facilities/ui/screens/facilities_tab_screen.dart';
import 'package:group_project_repo/features/friends/ui/screens/friends_tab_screen.dart';
import 'package:group_project_repo/features/settings/ui/controller/theme_controller.dart';
import 'package:group_project_repo/features/settings/ui/screens/settings_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:group_project_repo/core/theme/app_theme.dart';
import 'package:group_project_repo/features/auth/services/auth_service.dart';
import 'package:group_project_repo/features/auth/ui/screens/login_screen.dart';
import 'package:group_project_repo/features/events/ui/controller/events_controller.dart';

class CampusConnectApp extends StatelessWidget {
  final AuthService authService;
  final EventService eventService;
  final ThemeController themeController;

  const CampusConnectApp({
    super.key,
    required this.authService,
    required this.eventService,
    required this.themeController,
  });

  Widget _buildHome(AuthSession session) {
    return HomeScreen(
      key: ValueKey(session.uid),
      controller: HomeController(
        authService: authService,
        eventService: eventService,
        userId: session.uid!,
      ),
      profileImageUrl: session.profile?.photoUrl,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      child: _AuthGate(authService: authService, builder: _buildHome),
      builder: (context, home) => _buildApp(home!),
    );
  }

  Widget _buildApp(Widget home) {
    return ShadApp(
      title: 'CampusConnect',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeController.mode,
      routes: {
        AppRoutes.login: (_) => LoginScreen(authService: authService),
        AppRoutes.home: (_) =>
            _AuthGate(authService: authService, builder: _buildHome),
        AppRoutes.events: (_) => _AuthGate(
          authService: authService,
          builder: (session) => EventsScreen(
            controller: EventsController(
              authService: authService,
              eventService: eventService,
            ),
            profileImageUrl: session.profile?.photoUrl,
          ),
        ),
        AppRoutes.createEvent: (_) => _AuthGate(
          authService: authService,
          builder: (session) => CreateEventScreen(
            key: ValueKey(session.uid),
            eventService: eventService,
            authService: authService,
            organizerId: session.uid!,
          ),
        ),
        AppRoutes.facilities: (_) => _AuthGate(
          authService: authService,
          builder: (session) => FacilitiesTabScreen(
            authService: authService,
            profileImageUrl: session.profile?.photoUrl,
          ),
        ),
        AppRoutes.friends: (_) => const FriendsTabScreen(),
        AppRoutes.settings: (_) =>
            SettingsScreen(themeController: themeController),
      },
      home: home,
    );
  }
}

class _AuthGate extends StatelessWidget {
  final AuthService authService;
  final Widget Function(AuthSession) builder;

  const _AuthGate({required this.authService, required this.builder});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthSession>(
      stream: authService.watchAuthSession(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return Scaffold(
            body: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.6,
                ),
                child: const SizedBox(height: 4, child: ShadProgress()),
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: AppTheme.body(context),
              ),
            ),
          );
        }

        final session = snapshot.data ?? AuthSession.unauthenticated;

        if (!session.isSignedIn) {
          return LoginScreen(authService: authService);
        }

        if (session.needsOnboarding || session.profile == null) {
          final userId = session.uid ?? session.profile?.userId ?? '';
          final email = session.email;

          return OnboardingScreen(
            authService: authService,
            userId: userId,
            email: email ?? "",
          );
        }

        return builder(session);
      },
    );
  }
}
