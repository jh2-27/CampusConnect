import 'package:cloud_firestore/cloud_firestore.dart';

class InviteRepository {
  InviteRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;
  CollectionReference<Map<String, dynamic>> get _invites =>
      _db.collection('event_invites');

  static String inviteId(String eventId, String recipientId) =>
      '$eventId~$recipientId';

  Stream<Set<String>> watchInvited(String eventId, String organizerId) =>
      _invites
          .where('eventId', isEqualTo: eventId)
          .where('organizerId', isEqualTo: organizerId)
          .snapshots()
          .map(
            (snapshot) => {
              for (final doc in snapshot.docs)
                doc.data()['recipientId'] as String,
            },
          );

  Future<void> send(
    String eventId,
    String organizerId,
    String recipientId,
    String friendshipId,
  ) => _db.runTransaction((transaction) async {
    final event = (await transaction.get(_db.collection('events').doc(eventId)))
        .data();
    if (event == null ||
        event['organizerId'] != organizerId ||
        event['status'] != 'open' ||
        !(event['startAt'] as Timestamp).toDate().isAfter(DateTime.now())) {
      throw StateError('This event is no longer open for invitations.');
    }
    final members = event['participantIds'] as List? ?? const [];
    if (members.contains(recipientId)) {
      throw StateError('This student already joined.');
    }
    final id = inviteId(eventId, recipientId);
    final ref = _invites.doc(id);
    if ((await transaction.get(ref)).exists) return;
    final friend = _db.collection('friendships').doc(friendshipId);
    final friendship = (await transaction.get(friend)).data();
    final users = friendship?['userIds'] as List? ?? const [];
    if (users.length != 2 ||
        !users.contains(organizerId) ||
        !users.contains(recipientId)) {
      throw StateError('Only confirmed friends can be invited.');
    }
    transaction.set(ref, {
      'eventId': eventId,
      'eventTitle': event['title'],
      'organizerId': organizerId,
      'recipientId': recipientId,
      'status': 'pending',
      'readAt': null,
      'createdAt': FieldValue.serverTimestamp(),
      'friendshipId': friend.id,
    });
  });

  Future<void> decline(String eventId, String recipientId) =>
      _db.runTransaction((transaction) async {
        final ref = _invites.doc(inviteId(eventId, recipientId));
        final invite = (await transaction.get(ref)).data();
        if (invite?['status'] == 'declined') return;
        if (invite == null ||
            invite['recipientId'] != recipientId ||
            invite['status'] != 'pending') {
          throw StateError('This invitation is no longer pending.');
        }
        transaction.update(ref, {'status': 'declined'});
      });
}
