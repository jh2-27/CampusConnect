enum EventType {
  study('study'),
  sports('sports'),
  social('social'),
  gaming('gaming'),
  club('club'),
  fitness('fitness');

  final String value;
  const EventType(this.value);

  static EventType fromValue(String raw) {
    return EventType.values.firstWhere(
      (e) => e.value == raw,
      orElse: () => throw FormatException('Unknown EventType "$raw"'),
    );
  }
}

enum EventStatus {
  open('open'),
  full('full'),
  cancelled('cancelled'),
  completed('completed');

  final String value;
  const EventStatus(this.value);

  static EventStatus fromValue(String raw) {
    return EventStatus.values.firstWhere(
      (e) => e.value == raw,
      orElse: () => throw FormatException('Unknown EventStatus "$raw"'),
    );
  }
}
