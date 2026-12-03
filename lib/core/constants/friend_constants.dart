enum FriendshipStatus {
  pending('pending'),
  accepted('accepted'),
  declined('declined'),
  withdrawn('withdrawn');

  final String value;
  const FriendshipStatus(this.value);

  static FriendshipStatus fromValue(String raw) {
    return FriendshipStatus.values.firstWhere(
      (status) => status.value == raw,
      orElse: () => throw FormatException('Unknown FriendshipStatus "$raw"'),
    );
  }
}
