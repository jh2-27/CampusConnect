import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:group_project_repo/core/theme/app_theme.dart';
import 'package:group_project_repo/features/auth/services/auth_service.dart';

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
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('qgyw', style: AppTheme.headingLarge(context)),
            const SizedBox(height: 16),

            Text(
              'Welcome to CampusConnect!',
              style: AppTheme.headingMedium(context),
            ),
            const SizedBox(height: 12),

            Text(
              'Connect with classmates, discover events, '
              'and stay updated on campus.',
              textAlign: TextAlign.center,
              style: AppTheme.body(context),
            ),
            const SizedBox(height: 16),

            Text('Typography test - Poppins', style: AppTheme.caption(context)),
          ],
        ),
      ),
    );
  }
}
