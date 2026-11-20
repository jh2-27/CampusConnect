class EventParticipantModel {
  final String eventId;
  final String userId;

  EventParticipantModel({required this.eventId, required this.userId});

  factory EventParticipantModel.fromMap(Map<String, dynamic> map) {
    String requireString(String key) {
      final value = map[key];
      if (value == null || value.toString().trim().isEmpty) {
        throw FormatException(
          'Missing required field "$key" in event_participant',
        );
      }
      return value.toString();
    }

    return EventParticipantModel(
      eventId: requireString('eventId'),
      userId: requireString('userId'),
    );
  }

  Map<String, dynamic> toMap() {
    return {'eventId': eventId, 'userId': userId};
  }
}
