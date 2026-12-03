import 'package:cloud_firestore/cloud_firestore.dart';

class InboxItem {
  InboxItem(this.id, this.isInvite, Map<String, dynamic> data)
    : eventId = data['eventId'] as String,
      title = data['eventTitle'] as String,
      senderId = data['organizerId'] as String,
      status = data['status'] as String?,
      createdAt = (data['createdAt'] as Timestamp?)?.toDate(),
      isRead = data['readAt'] != null,
      previousStart = (data['previousStart'] as Timestamp?)?.toDate(),
      newStart = (data['newStart'] as Timestamp?)?.toDate(),
      descriptionChanged = data['descriptionChanged'] == true;

  final String id;
  final bool isInvite;
  final String eventId;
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
