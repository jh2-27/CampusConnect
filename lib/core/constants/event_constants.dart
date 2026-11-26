enum EventType {
  study('Study'),
  sports('Sports'),
  social('Social'),
  gaming('Gaming'),
  club('Club'),
  fitness('Fitness');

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
