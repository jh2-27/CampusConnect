import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:group_project_repo/core/constants/friend_constants.dart';

class FriendRequestModel {
  final String requestId;
  final String senderId;
  final String receiverId;
  final FriendshipStatus status;
  final DateTime? createdAt;
  final bool isRead;

  FriendRequestModel({
    required this.requestId,
    required this.senderId,
    required this.receiverId,
    required this.status,
    this.createdAt,
    this.isRead = false,
  });

  factory FriendRequestModel.fromMap(
    Map<String, dynamic> map,
    String documentId,
  ) {
    String requireString(String key) {
      final value = map[key];
      if (value == null || value.toString().trim().isEmpty) {
        throw FormatException(
          'Missing required field "$key" in friend_request "$documentId"',
        );
      }
      return value.toString();
    }

    final rawCreatedAt = map['createdAt'];
    DateTime? parsedCreatedAt;
    if (rawCreatedAt is Timestamp) {
      parsedCreatedAt = rawCreatedAt.toDate();
    } else if (rawCreatedAt is DateTime) {
      parsedCreatedAt = rawCreatedAt;
    }

    final resolvedId = (map['requestId']?.toString().trim().isNotEmpty == true)
        ? map['requestId'].toString()
        : documentId;

    final parsedStatus = FriendshipStatus.fromValue(requireString('status'));

    return FriendRequestModel(
      requestId: resolvedId,
      senderId: requireString('senderId'),
      receiverId: requireString('receiverId'),
      status: parsedStatus,
      createdAt: parsedCreatedAt,
      isRead: map['readAt'] != null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'requestId': requestId,
      'senderId': senderId,
      'receiverId': receiverId,
      'status': status.value,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
