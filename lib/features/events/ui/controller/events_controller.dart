import 'package:group_project_repo/features/auth/services/auth_service.dart';

class EventsController {
  final AuthService authService;

  const EventsController({required this.authService});

  Future<void> signOut() => authService.signOut();
}
