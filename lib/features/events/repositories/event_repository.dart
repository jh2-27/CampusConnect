import 'dart:developer' as developer;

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

  Future<EventModel> createEvent(EventModel event) async {
    final docRef = _eventsRef.doc();
    final eventToSave = EventModel(
      eventId: docRef.id,
      title: event.title,
      description: event.description,
      organizerId: event.organizerId,
      facilityId: event.facilityId,
      startAt: event.startAt,
      eventType: event.eventType,
      maxParticipants: event.maxParticipants,
      status: event.status,
      createdAt: event.createdAt,
      eventDuration: event.eventDuration,
    );

    await docRef.set(eventToSave.toMap());
    return eventToSave;
  }

  Stream<List<EventModel>> watchDiscoverableEvents() {
    return _watchEvents(
      _eventsRef.where(
        'status',
        whereIn: [EventStatus.open.value, EventStatus.full.value],
      ),
    ).map((events) => events..sort((a, b) => a.startAt.compareTo(b.startAt)));
  }

  Stream<List<EventModel>> watchEventsByOrganizer(String organizerId) {
    return _watchEvents(
      _eventsRef.where('organizerId', isEqualTo: organizerId),
    );
  }

  Stream<List<EventModel>> _watchEvents(Query query) {
    return query.snapshots().map((snapshot) {
      final events = <EventModel>[];
      for (final doc in snapshot.docs) {
        try {
          final rawData = doc.data();
          if (rawData is! Map<String, dynamic>) {
            throw FormatException('Invalid data for event "${doc.id}".');
          }
          events.add(EventModel.fromMap(rawData, doc.id));
        } on FormatException catch (error, stackTrace) {
          developer.log(
            'Skipping malformed event ${doc.id}',
            name: 'EventRepository',
            error: error,
            stackTrace: stackTrace,
          );
        }
      }
      if (events.isEmpty && snapshot.docs.isNotEmpty) {
        throw const FormatException('None of the saved events could be read.');
      }
      return events;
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
