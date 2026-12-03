import 'package:flutter/foundation.dart';
import 'package:group_project_repo/core/constants/event_constants.dart';
import 'package:group_project_repo/features/events/models/event_model.dart';
import 'package:group_project_repo/features/events/services/event_service.dart';
import 'package:group_project_repo/features/facilities/models/facility_model.dart';

class CreateEventController extends ChangeNotifier {
  CreateEventController(this._eventService, {required this.organizerId});

  final EventService _eventService;
  final String organizerId;
  bool _disposed = false;
  bool isSubmitting = false;
  String? error;

  Future<List<FacilityModel>> loadFacilities() =>
      _eventService.getActiveFacilities();

  Future<EventModel?> submit({
    required String title,
    required String description,
    required String facilityId,
    required EventType eventType,
    required DateTime startAt,
    required int duration,
    required int capacity,
  }) async {
    if (isSubmitting) return null;
    isSubmitting = true;
    error = null;
    notifyListeners();
    try {
      return await _eventService.createEvent(
        title: title,
        description: description,
        organizerId: organizerId,
        facilityId: facilityId,
        eventType: eventType,
        startAt: startAt,
        eventDuration: duration,
        maxParticipants: capacity,
      );
    } on ArgumentError catch (exception) {
      error = exception.message.toString();
    } on StateError catch (exception) {
      error = exception.message;
    } catch (_) {
      error = 'Could not create the event. Please try again.';
    } finally {
      isSubmitting = false;
      if (!_disposed) notifyListeners();
    }
    return null;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
