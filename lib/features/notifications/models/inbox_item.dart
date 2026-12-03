import 'package:cloud_firestore/cloud_firestore.dart';

import '../../friends/models/friend_requests_model.dart';

class InboxItem {
  InboxItem(this.id, this.isInvite, Map<String, dynamic> data)
    : friendRequest = null,
      eventId = data['eventId'] as String,
      title = data['eventTitle'] as String,
      senderId = data['organizerId'] as String,
      status = data['status'] as String?,
      createdAt = (data['createdAt'] as Timestamp?)?.toDate(),
      isRead = data['readAt'] != null,
      previousStart = (data['previousStart'] as Timestamp?)?.toDate(),
      newStart = (data['newStart'] as Timestamp?)?.toDate(),
      descriptionChanged = data['descriptionChanged'] == true;

  InboxItem.request(FriendRequestModel request)
    : id = request.requestId,
      friendRequest = request,
      isInvite = false,
      eventId = null,
      title = 'Incoming friend request',
      senderId = request.senderId,
      status = request.status.value,
      createdAt = request.createdAt,
      isRead = request.isRead,
      previousStart = null,
      newStart = null,
      descriptionChanged = false;

  static int newestFirst(InboxItem a, InboxItem b) {
    final byDate = (b.createdAt?.millisecondsSinceEpoch ?? 0).compareTo(
      a.createdAt?.millisecondsSinceEpoch ?? 0,
    );
    return byDate == 0 ? a.id.compareTo(b.id) : byDate;
  }

  final FriendRequestModel? friendRequest;
  final String id;
  final bool isInvite;
  final String? eventId;
  final String title;
  final String senderId;
  final String? status;
  final DateTime? createdAt;
  final bool isRead;
  final DateTime? previousStart;
  final DateTime? newStart;
  final bool descriptionChanged;

  bool get pendingInvite => isInvite && status == 'pending';
}
