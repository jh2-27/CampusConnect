import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:group_project_repo/core/theme/app_theme.dart';
import 'package:group_project_repo/features/auth/services/auth_service.dart';
import 'package:group_project_repo/features/auth/ui/screens/login_screen.dart';

class CampusConnectApp extends StatelessWidget {
  final AuthService authService;

  const CampusConnectApp({super.key, required this.authService});

  @override
  Widget build(BuildContext context) {
    return ShadApp(
      title: 'CampusConnect',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: _AuthGate(authService: authService),
    );
  }
}

class _AuthGate extends StatelessWidget {
  final AuthService authService;

  const _AuthGate({required this.authService});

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
          return LoginScreen(
            authService: authService,
            // Wire this once your sign-up screen is ready:
            // onSignUpTap: () { ... },
          );
        }

        if (session.needsOnboarding || session.profile == null) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Onboarding Screen',
                    style: AppTheme.headingLarge(context),
                  ),
                  ShadButton(
                    onPressed: authService.signOut,
                    child: Text('Log out'),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          body: Center(
            child: Text(
              'Signed in as ${session.profile!.displayName}',
              style: AppTheme.headingMedium(context),
            ),
          ),
        );
      },
    );
  }
}
