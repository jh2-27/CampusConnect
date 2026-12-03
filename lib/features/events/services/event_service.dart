import 'package:group_project_repo/core/constants/event_constants.dart';
import 'package:group_project_repo/features/events/models/event_model.dart';
import 'package:group_project_repo/features/events/repositories/event_repository.dart';
import 'package:group_project_repo/features/facilities/models/facility_model.dart';
import 'package:group_project_repo/features/facilities/repositories/facility_repository.dart';

class EventService {
  final EventRepository _eventRepository;
  final FacilityRepository _facilityRepository;

  EventService({
    required this._eventRepository,
    required this._facilityRepository,
  });

  Stream<List<EventModel>> watchDiscoverableEvents() {
    return _eventRepository.watchDiscoverableEvents();
  }

  Stream<List<EventModel>> watchEventsByOrganizer(String organizerId) {
    return _eventRepository.watchEventsByOrganizer(organizerId);
  }

  Future<String?> getEventLocation(String facilityId) async {
    return (await getEventFacility(facilityId))?.name;
  }

  Future<FacilityModel?> getEventFacility(String facilityId) =>
      _facilityRepository.getFacilityById(facilityId);

  Future<List<FacilityModel>> getActiveFacilities() async {
    final facilities = await _facilityRepository.getAllFacilities();
    return facilities..sort((a, b) => a.name.compareTo(b.name));
  }

  Future<EventModel> createEvent({
    required String title,
    required String description,
    required String organizerId,
    required String facilityId,
    required DateTime startAt,
    required EventType eventType,
    required int maxParticipants,
    required int eventDuration,
    EventStatus status = EventStatus.open,
  }) async {
    final cleanTitle = title.trim();
    final cleanDescription = description.trim();
    final cleanOrganizerId = organizerId.trim();
    final cleanFacilityId = facilityId.trim();

    if (cleanTitle.isEmpty) {
      throw ArgumentError('Event title cannot be empty');
    }
    if (cleanDescription.isEmpty) {
      throw ArgumentError('Event description cannot be empty');
    }
    if (cleanOrganizerId.isEmpty) {
      throw ArgumentError('organizerId cannot be empty');
    }
    if (cleanFacilityId.isEmpty) {
      throw ArgumentError('facilityId cannot be empty');
    }
    if (maxParticipants <= 0) {
      throw ArgumentError('maxParticipants must be greater than 0');
    }
    if (eventDuration <= 0) {
      throw ArgumentError('eventDuration must be greater than 0');
    }

    final facility = await _facilityRepository.getFacilityById(cleanFacilityId);
    if (facility == null) {
      throw StateError('Facility "$cleanFacilityId" does not exist');
    }
    if (!facility.isActive) {
      throw StateError('Facility "${facility.name}" is currently inactive');
    }
    if (!startAt.isAfter(DateTime.now())) {
      throw ArgumentError('Choose a date and time in the future.');
    }

    final event = EventModel(
      eventId: '',
      title: cleanTitle,
      description: cleanDescription,
      organizerId: cleanOrganizerId,
      facilityId: cleanFacilityId,
      startAt: startAt,
      eventType: eventType,
      maxParticipants: maxParticipants,
      status: status,
      createdAt: DateTime.now(),
      eventDuration: eventDuration,
    );

    return _eventRepository.createEvent(event);
  }

  Future<void> joinEvent({
    required EventModel event,
    required String userId,
    int? currentParticipantCount,
  }) async {
    final cleanUserId = userId.trim();
    if (cleanUserId.isEmpty) {
      throw ArgumentError('userId cannot be empty');
    }

    if (event.status != EventStatus.open) {
      throw StateError(
        'Cannot join event "${event.title}" because status is "${event.status.value}"',
      );
    }

    if (currentParticipantCount != null &&
        currentParticipantCount >= event.maxParticipants) {
      throw StateError('Event "${event.title}" is already full');
    }

    await _eventRepository.joinEvent(
      eventId: event.eventId,
      userId: cleanUserId,
    );
  }
}
