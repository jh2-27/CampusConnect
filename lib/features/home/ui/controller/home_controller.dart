import 'package:group_project_repo/features/auth/services/auth_service.dart';

class HomeController {
  final AuthService authService;

  const HomeController({required this.authService});

  Future<void> signOut() => authService.signOut();
}
