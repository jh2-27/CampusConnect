import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:group_project_repo/core/constants/event_constants.dart';
import 'package:group_project_repo/features/events/models/event_model.dart';
import 'package:group_project_repo/features/events/models/event_participant_model.dart';

class EventRepository {
  final FirebaseFirestore _firestore;

  EventRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _eventsRef =>
      _firestore.collection('events');

  CollectionReference get _participantsRef =>
      _firestore.collection('event_participants');

  CollectionReference<Map<String, dynamic>> get _schedules =>
      _firestore.collection('event_schedules');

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

  Future<void> joinEvent({required String eventId, required String userId}) {
    final ref = _eventsRef.doc(eventId);
    return _firestore.runTransaction((transaction) async {
      final event = await _readEvent(transaction, ref);
      if (event.organizerId == userId) {
        throw StateError('You organize this event.');
      }
      if (event.participantIds.contains(userId)) {
        throw StateError('You already joined this event.');
      }
      if (event.status != EventStatus.open ||
          event.participantCount >= event.maxParticipants) {
        throw StateError('This event is no longer open for joining.');
      }
      if (!event.startAt.isAfter(DateTime.now())) {
        throw StateError('This event has already started.');
      }
      await _checkStartTime(transaction, userId, eventId, event.startAt);

      final participants = [...event.participantIds, userId];
      transaction.update(ref, {
        'participantIds': participants,
        if (participants.length == event.maxParticipants)
          'status': EventStatus.full.value,
      });
      transaction.set(_schedules.doc(userId), {
        'eventIds': FieldValue.arrayUnion([eventId]),
      }, SetOptions(merge: true));
      transaction.set(
        _participantsRef.doc('${eventId}_$userId'),
        EventParticipantModel(eventId: eventId, userId: userId).toMap(),
      );
    });
  }

  Stream<EventModel?> watchEvent(String eventId) =>
      _eventsRef.doc(eventId).snapshots().map((doc) {
        final data = doc.data();
        return data == null ? null : EventModel.fromMap(data, doc.id);
      });

  Future<void> rescheduleEvent(
    String eventId,
    String organizerId,
    DateTime start,
  ) {
    final ref = _eventsRef.doc(eventId);
    return _firestore.runTransaction((transaction) async {
      final event = await _readEvent(
        transaction,
        ref,
        organizerId: organizerId,
      );
      if (!start.isAfter(DateTime.now())) {
        throw StateError('Choose a date and time in the future.');
      }
      for (final userId in event.participantIds) {
        await _checkStartTime(transaction, userId, eventId, start);
      }
      transaction.update(ref, {'startAt': Timestamp.fromDate(start)});
    });
  }

  Future<void> removeParticipant(
    String eventId,
    String organizerId,
    String userId,
  ) => _removeParticipant(eventId, userId, organizerId: organizerId);

  Future<void> leaveEvent(String eventId, String userId) =>
      _removeParticipant(eventId, userId);

  Future<void> _removeParticipant(
    String eventId,
    String userId, {
    String? organizerId,
  }) {
    final ref = _eventsRef.doc(eventId);
    return _firestore.runTransaction((transaction) async {
      final event = await _readEvent(
        transaction,
        ref,
        organizerId: organizerId,
      );
      if (!event.participantIds.contains(userId)) return;
      _removeMembership(transaction, eventId, userId);
      transaction.update(ref, {
        'participantIds': FieldValue.arrayRemove([userId]),
        if (event.status == EventStatus.full &&
            event.participantCount - 1 < event.maxParticipants)
          'status': EventStatus.open.value,
      });
    });
  }

  Future<void> deleteEvent(String eventId, String organizerId) {
    final ref = _eventsRef.doc(eventId);
    return _firestore.runTransaction((transaction) async {
      final event = await _readEvent(
        transaction,
        ref,
        organizerId: organizerId,
      );
      for (final userId in event.participantIds) {
        _removeMembership(transaction, eventId, userId);
      }
      transaction.delete(ref);
    });
  }

  void _removeMembership(
    Transaction transaction,
    String eventId,
    String userId,
  ) {
    transaction.set(_schedules.doc(userId), {
      'eventIds': FieldValue.arrayRemove([eventId]),
    }, SetOptions(merge: true));
    transaction.delete(_participantsRef.doc('${eventId}_$userId'));
  }

  Future<EventModel> _readEvent(
    Transaction transaction,
    DocumentReference<Map<String, dynamic>> ref, {
    String? organizerId,
  }) async {
    final data = (await transaction.get(ref)).data();
    if (data == null) throw StateError('This event is no longer available.');
    final event = EventModel.fromMap(data, ref.id);
    if (organizerId != null && event.organizerId != organizerId) {
      throw StateError('Only the organizer can manage this event.');
    }
    return event;
  }

  Future<void> _checkStartTime(
    Transaction transaction,
    String userId,
    String eventId,
    DateTime start,
  ) async {
    final schedule = await transaction.get(_schedules.doc(userId));
    final joinedIds = schedule.data()?['eventIds'] as List? ?? const [];
    for (final joinedId in joinedIds.whereType<String>()) {
      if (joinedId == eventId) continue;
      final data = (await transaction.get(_eventsRef.doc(joinedId))).data();
      if (data == null || data['status'] == EventStatus.cancelled.value) {
        continue;
      }
      final joinedStart = data['startAt'];
      if (joinedStart is Timestamp &&
          joinedStart.millisecondsSinceEpoch ~/ 60000 ==
              start.millisecondsSinceEpoch ~/ 60000) {
        throw StateError(
          'The selected time conflicts with another joined event.',
        );
      }
    }
  }
}
