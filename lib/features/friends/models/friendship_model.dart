import 'package:cloud_firestore/cloud_firestore.dart';

class FriendshipModel {
  final String friendshipId;
  final List<String> userIds;
  final DateTime? createdAt;

  FriendshipModel({
    required this.friendshipId,
    required this.userIds,
    this.createdAt,
  });

  factory FriendshipModel.fromMap(Map<String, dynamic> map, String documentId) {
    List<String> requireUserIds(String key) {
      final value = map[key];
      if (value is! List || value.isEmpty) {
        throw FormatException(
          'Missing or empty list "$key" in friendship "$documentId"',
        );
      }
      final ids = value
          .map((item) => item?.toString().trim() ?? '')
          .where((id) => id.isNotEmpty)
          .toList();
      if (ids.length != 2) {
        throw FormatException(
          'Invalid "$key" in friendship "$documentId": expected 2 user IDs only',
        );
      }
      return ids;
    }

    final rawCreatedAt = map['createdAt'];
    DateTime? parsedCreatedAt;
    if (rawCreatedAt is Timestamp) {
      parsedCreatedAt = rawCreatedAt.toDate();
    } else if (rawCreatedAt is DateTime) {
      parsedCreatedAt = rawCreatedAt;
    }

    final resolvedId =
        (map['friendshipId']?.toString().trim().isNotEmpty == true)
        ? map['friendshipId'].toString()
        : documentId;

    return FriendshipModel(
      friendshipId: resolvedId,
      userIds: requireUserIds('userIds'),
      createdAt: parsedCreatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'friendshipId': friendshipId,
      'userIds': userIds,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
