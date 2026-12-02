import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:group_project_repo/core/constants/event_constants.dart';
import 'package:group_project_repo/features/events/models/event_model.dart';
import 'package:group_project_repo/features/events/models/event_participant_model.dart';

class EventRepository {
  final FirebaseFirestore _firestore;

  EventRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _eventsRef => _firestore.collection('events');

  CollectionReference get _participantsRef =>
      _firestore.collection('event_participants');

  Future<String> createEvent(EventModel event) async {
    final docRef = _eventsRef.doc();
    final eventToSave = EventModel(
      eventId: event.eventId.trim().isNotEmpty ? event.eventId : docRef.id,
      title: event.title,
      description: event.description,
      organizerId: event.organizerId,
      facilityId: event.facilityId,
      startAt: event.startAt,
      eventType: event.eventType,
      maxParticipants: event.maxParticipants,
      status: event.status,
      eventDuration: event.eventDuration,
    );

    await docRef.set(eventToSave.toMap());
    return docRef.id;
  }

  Stream<List<EventModel>> watchOpenEvents() {
    return _watchEvents(
      _eventsRef
          .where('status', isEqualTo: EventStatus.open.value)
          .orderBy('startAt'),
    );
  }

  Stream<List<EventModel>> watchEventsByOrganizer(String organizerId) {
    return _watchEvents(
      _eventsRef.where('organizerId', isEqualTo: organizerId),
    );
  }

  Stream<List<EventModel>> _watchEvents(Query query) {
    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final rawData = doc.data();
        if (rawData is! Map<String, dynamic>) {
          throw FormatException(
            'Expected Map<String, dynamic> for event "${doc.id}", got ${rawData.runtimeType}',
          );
        }
        return EventModel.fromMap(rawData, doc.id);
      }).toList();
    });
  }

  Future<void> joinEvent({
    required String eventId,
    required String userId,
  }) async {
    final docId = '${eventId}_$userId';
    await _participantsRef
        .doc(docId)
        .set(EventParticipantModel(eventId: eventId, userId: userId).toMap());
  }
}
