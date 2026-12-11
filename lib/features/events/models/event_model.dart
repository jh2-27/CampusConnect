import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:group_project_repo/core/constants/event_constants.dart';

enum EventAvailability { open, full, inProgress, ended, cancelled }

class EventModel {
  final String eventId;
  final String title;
  final String description;
  final String organizerId;
  final String facilityId;
  final DateTime startAt;
  final EventType eventType;
  final int maxParticipants;
  final EventStatus status;
  final DateTime? createdAt;
  final int eventDuration;
  final List<String> participantIds;

  int get participantCount => participantIds.length;
  DateTime get endAt => startAt.add(Duration(minutes: eventDuration));

  EventAvailability availabilityAt(DateTime now) {
    if (status == EventStatus.cancelled) return EventAvailability.cancelled;
    if (status == EventStatus.completed || !endAt.isAfter(now)) {
      return EventAvailability.ended;
    }
    if (!startAt.isAfter(now)) return EventAvailability.inProgress;
    if (status == EventStatus.full || participantCount >= maxParticipants) {
      return EventAvailability.full;
    }
    return EventAvailability.open;
  }

  EventModel({
    required this.eventId,
    required this.title,
    required this.description,
    required this.organizerId,
    required this.facilityId,
    required this.startAt,
    required this.eventType,
    required this.maxParticipants,
    required this.status,
    this.createdAt,
    required this.eventDuration,
    this.participantIds = const [],
  });

  factory EventModel.fromMap(Map<String, dynamic> map, String documentId) {
    String requireString(String key) {
      final value = map[key];
      if (value == null || value.toString().trim().isEmpty) {
        throw FormatException(
          'Missing required field "$key" in event "$documentId"',
        );
      }
      return value.toString();
    }

    int requireInt(String key) {
      final value = map[key];
      if (value is int) return value;
      if (value is num) return value.toInt();
      throw FormatException(
        'Missing or invalid int field "$key" in event "$documentId"',
      );
    }

    DateTime requireDateTime(String key) {
      final value = map[key];
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      throw FormatException(
        'Missing or invalid date field "$key" in event "$documentId"',
      );
    }

    final rawCreatedAt = map['createdAt'];
    DateTime? parsedCreatedAt;
    if (rawCreatedAt is Timestamp) {
      parsedCreatedAt = rawCreatedAt.toDate();
    } else if (rawCreatedAt is DateTime) {
      parsedCreatedAt = rawCreatedAt;
    }

    final parsedType = EventType.fromValue(requireString('eventType'));
    final parsedStatus = EventStatus.fromValue(requireString('status'));
    final rawParticipants = map['participantIds'];
    if (rawParticipants != null && rawParticipants is! List) {
      throw FormatException('Invalid participantIds in event "$documentId"');
    }

    final resolvedId = (map['eventId']?.toString().trim().isNotEmpty == true)
        ? map['eventId'].toString()
        : documentId;

    return EventModel(
      eventId: resolvedId,
      title: requireString('title'),
      description: (map['description'] ?? '').toString(),
      organizerId: requireString('organizerId'),
      facilityId: requireString('facilityId'),
      startAt: requireDateTime('startAt'),
      eventType: parsedType,
      maxParticipants: requireInt('maxParticipants'),
      status: parsedStatus,
      createdAt: parsedCreatedAt,
      eventDuration: requireInt('eventDuration'),
      participantIds: List.unmodifiable(
        (rawParticipants as List? ?? const [])
            .whereType<String>()
            .where((id) => id != map['organizerId'])
            .toSet(),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'eventId': eventId,
      'title': title,
      'description': description,
      'organizerId': organizerId,
      'facilityId': facilityId,
      'startAt': Timestamp.fromDate(startAt),
      'eventType': eventType.value,
      'maxParticipants': maxParticipants,
      'status': status.value,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
      'eventDuration': eventDuration,
      'participantIds': participantIds,
    };
  }
}
