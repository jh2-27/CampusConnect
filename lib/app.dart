import 'package:google_fonts/google_fonts.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:group_project_repo/core/theme/app_theme.dart';
import 'package:group_project_repo/features/auth/services/auth_service.dart';

class CampusConnectApp extends StatelessWidget {
  final AuthService authService;

  const CampusConnectApp({super.key, required this.authService});

  @override
  Widget build(BuildContext context) {
    return ShadcnApp(
      title: 'CampusConnect',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      surfaceBuilder: (context, child) {
        return ColoredBox(
          color: Theme.of(context).colorScheme.background,
          child: child,
        );
      },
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
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: AppTheme.body(context),
            ),
          );
        }

        final session = snapshot.data ?? AuthSession.unauthenticated;

        if (!session.isSignedIn) {
          return Column(
            children: [
              Text('Space Grotesk TEST', style: AppTheme.headingLarge(context)),

              Text(
                'Poppins TEST',
                style: GoogleFonts.poppins(
                  fontSize: 32,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          );
        }

        if (session.needsOnboarding || session.profile == null) {
          return Center(
            child: Text(
              'Onboarding Screen',
              style: AppTheme.headingLarge(context),
            ),
          );
        }

        return Center(
          child: Text(
            'Signed in as ${session.profile!.displayName}',
            style: AppTheme.headingMedium(context),
          ),
        );
      },
    );
  }
}
