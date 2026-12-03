import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rxdart/rxdart.dart';

import '../models/inbox_item.dart';

class NotificationRepository {
  NotificationRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;
  static const invites = 'event_invites';
  static const notices = 'event_notices';

  Query<Map<String, dynamic>> _received(String collection, String uid) =>
      _db.collection(collection).where('recipientId', isEqualTo: uid);

  DocumentReference<Map<String, dynamic>> _inboxState(String uid) =>
      _db.collection('notification_state').doc(uid);

  Stream<DateTime?> watchClearedAt(String uid) => _inboxState(uid)
      .snapshots(includeMetadataChanges: true)
      .where((snapshot) => !snapshot.metadata.hasPendingWrites)
      .map(
        (snapshot) => (snapshot.data()?['clearedAt'] as Timestamp?)?.toDate(),
      )
      .distinct();

  Future<void> clearInbox(String uid) =>
      _inboxState(uid).set({'clearedAt': FieldValue.serverTimestamp()});

  Stream<bool> watchUnreadSince(String uid, DateTime cutoff) =>
      Rx.combineLatest2(
        _watchCollectionUnreadSince(invites, uid, cutoff),
        _watchCollectionUnreadSince(notices, uid, cutoff),
        (invites, notices) => invites || notices,
      ).distinct();

  Stream<bool> _watchCollectionUnreadSince(
    String collection,
    String uid,
    DateTime cutoff,
  ) => _received(collection, uid)
      .where('createdAt', isGreaterThan: Timestamp.fromDate(cutoff))
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map(
        (snapshot) => snapshot.docs.any((doc) => doc.data()['readAt'] == null),
      );

  Stream<List<InboxItem>> watchInbox(String uid, int limit) =>
      Rx.combineLatest2(
        _watchItems(invites, uid, limit),
        _watchItems(notices, uid, limit),
        (invites, notices) =>
            [...invites, ...notices]..sort(InboxItem.newestFirst),
      );

  Stream<List<InboxItem>> _watchItems(
    String collection,
    String uid,
    int limit,
  ) => _received(collection, uid)
      .orderBy('createdAt', descending: true)
      .limit(limit)
      .snapshots()
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs)
            InboxItem(doc.id, collection == invites, doc.data()),
        ],
      );

  Stream<bool> watchUnread(String uid) => Rx.combineLatest2(
    _watchUnread(invites, uid),
    _watchUnread(notices, uid),
    (invites, notices) => invites || notices,
  ).distinct();

  Stream<bool> _watchUnread(String collection, String uid) =>
      _received(collection, uid)
          .where('readAt', isNull: true)
          .limit(1)
          .snapshots()
          .map((snapshot) => snapshot.docs.isNotEmpty);

  Future<void> markRead(InboxItem item) async {
    if (item.isRead) return;
    await _db.collection(item.isInvite ? invites : notices).doc(item.id).update(
      {'readAt': FieldValue.serverTimestamp()},
    );
  }
}
