import 'package:group_project_repo/features/auth/services/auth_service.dart';
import 'package:group_project_repo/features/events/models/event_model.dart';
import 'package:group_project_repo/features/events/services/event_service.dart';

class EventDetailsController {
  EventDetailsController(this._eventService, this._authService, this.eventId);

  final EventService _eventService;
  final AuthService _authService;
  final String eventId;
  final _names = <String, Future<String?>>{};

  String? get userId => _authService.currentUserId;

  String get _signedInUser {
    final id = userId;
    if (id == null) throw StateError('Sign in to continue.');
    return id;
  }

  Stream<EventModel?> watchEvent() => _eventService.watchEvent(eventId);

  Future<String?> displayName(String id) =>
      _names.putIfAbsent(id, () => _eventService.getDisplayName(id));

  Future<void> join() => _eventService.joinEvent(eventId, _signedInUser);

  Future<void> leave() => _eventService.leaveEvent(eventId, _signedInUser);

  Future<void> edit(EventModel original, DateTime start, String description) =>
      _eventService.updateEventDetails(
        eventId,
        _signedInUser,
        start: start,
        description: description,
        original: original,
      );

  Future<void> removeParticipant(String id) =>
      _eventService.removeParticipant(eventId, _signedInUser, id);

  Future<void> delete() => _eventService.deleteEvent(eventId, _signedInUser);
}
