import 'package:group_project_repo/features/auth/services/auth_service.dart';
import 'package:group_project_repo/features/events/models/event_model.dart';
import 'package:group_project_repo/features/events/services/event_service.dart';

class EventsController {
  final AuthService authService;
  final EventService eventService;

  const EventsController({
    required this.authService,
    required this.eventService,
  });

  Stream<List<EventModel>> watchEvents() =>
      eventService.watchDiscoverableEvents();

  Future<void> signOut() => authService.signOut();
}
