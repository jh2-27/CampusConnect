import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../notifications/repositories/invite_repository.dart';
import '../../notifications/repositories/notification_repository.dart';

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

  Stream<List<EventModel>> watchEventsJoinedBy(String userId) =>
      _watchEvents(_eventsRef.where('participantIds', arrayContains: userId));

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

      final inviteRef = _firestore
          .collection(NotificationRepository.invites)
          .doc(InviteRepository.inviteId(eventId, userId));
      final invite = (await transaction.get(inviteRef)).data();
      if (invite?['status'] == 'pending') {
        transaction.update(inviteRef, {'status': 'accepted'});
      }

      final participants = [...event.participantIds, userId];
      transaction.update(ref, {
        'participantIds': participants,
        if (participants.length == event.maxParticipants)
          'status': EventStatus.full.value,
      });
      transaction.set(_schedules.doc(userId), {
        'eventIds': FieldValue.arrayUnion([eventId]),
        'updatedEventId': eventId,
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

  Future<void> updateEventDetails(
    String eventId,
    String organizerId, {
    required DateTime start,
    required String description,
    DateTime? originalStart,
    String? originalDescription,
  }) {
    final ref = _eventsRef.doc(eventId);
    return _firestore.runTransaction((transaction) async {
      final stored = (await transaction.get(ref)).data();
      if (stored == null) {
        throw StateError('This event is no longer available.');
      }
      final event = EventModel.fromMap(stored, ref.id);
      if (event.organizerId != organizerId) {
        throw StateError('Only the organizer can manage this event.');
      }
      if ((originalStart != null &&
              !originalStart.isAtSameMomentAs(event.startAt)) ||
          (originalDescription != null &&
              originalDescription != event.description)) {
        throw StateError(
          'This event changed. Reopen the editor and try again.',
        );
      }
      if (event.status == EventStatus.cancelled ||
          !event.startAt.isAfter(DateTime.now())) {
        throw StateError('This event can no longer be edited.');
      }
      final cleanDescription = description.trim();
      final descriptionChanged = cleanDescription != event.description;
      final timeChanged = !start.isAtSameMomentAs(event.startAt);
      if (!descriptionChanged && !timeChanged) return;
      if (timeChanged) {
        if (!start.isAfter(DateTime.now())) {
          throw StateError('Choose a date and time in the future.');
        }
        await _checkStartTime(transaction, organizerId, eventId, start);
      }
      if (event.participantCount > 499) {
        throw StateError(
          'This event has too many attendees to notify in one update.',
        );
      }
      final revision = (stored['revision'] as int? ?? 0) + 1;
      final nextStart = Timestamp.fromDate(start);
      transaction.update(ref, {
        'startAt': nextStart,
        'description': cleanDescription,
        'revision': revision,
      });
      for (final recipient in event.participantIds) {
        final notice = _firestore
            .collection(NotificationRepository.notices)
            .doc('$eventId~$revision~$recipient');
        transaction.set(notice, {
          'eventId': eventId,
          'eventTitle': event.title,
          'organizerId': organizerId,
          'recipientId': recipient,
          'revision': revision,
          'descriptionChanged': descriptionChanged,
          'previousStart': timeChanged
              ? Timestamp.fromDate(event.startAt)
              : null,
          'newStart': timeChanged ? nextStart : null,
          'createdAt': FieldValue.serverTimestamp(),
          'readAt': null,
        });
      }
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
      'updatedEventId': eventId,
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
