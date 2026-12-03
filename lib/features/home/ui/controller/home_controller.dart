import 'package:group_project_repo/features/auth/services/auth_service.dart';
import 'package:group_project_repo/features/events/models/event_model.dart';
import 'package:group_project_repo/features/events/services/event_service.dart';

class HomeController {
  final AuthService authService;
  final EventService eventService;
  final String userId;

  const HomeController({
    required this.authService,
    required this.eventService,
    required this.userId,
  });

  Stream<List<EventModel>> watchMyEvents() =>
      eventService.watchEventsByOrganizer(userId);

  Stream<List<EventModel>> watchJoinedEvents() =>
      eventService.watchEventsJoinedBy(userId);

  Future<void> signOut() => authService.signOut();
}
