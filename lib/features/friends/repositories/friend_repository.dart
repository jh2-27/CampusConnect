import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/friend_requests_model.dart';
import '../models/friendship_model.dart';

class FriendRepository {
  FriendRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  CollectionReference<Map<String, dynamic>> get _requests =>
      _firestore.collection('friend_requests');
  CollectionReference<Map<String, dynamic>> get _friends =>
      _firestore.collection('friendships');

  static String pairId(String first, String second) {
    final ids = [first, second]..sort();
    return ids.join('~');
  }

  Stream<List<FriendRequestModel>> watchRequests(
    String uid, {
    required bool incoming,
  }) => _requests
      .where(incoming ? 'receiverId' : 'senderId', isEqualTo: uid)
      .snapshots()
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs)
            FriendRequestModel.fromMap(doc.data(), doc.id),
        ],
      );

  Stream<List<FriendshipModel>> watchFriends(String uid) => _friends
      .where('userIds', arrayContains: uid)
      .snapshots()
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs)
            FriendshipModel.fromMap(doc.data(), doc.id),
        ],
      );

  Future<void> send(String sender, String recipient) async {
    if (sender == recipient) throw StateError('Choose another student.');
    final id = pairId(sender, recipient);
    final request = _requests.doc(id);
    await _firestore.runTransaction((transaction) async {
      if ((await transaction.get(_friends.doc(id))).exists) return;
      final existing = (await transaction.get(request)).data();
      if (existing?['status'] == 'pending') {
        if (existing?['senderId'] != sender) {
          throw StateError('This student already sent you a request.');
        }
        return;
      }
      transaction.set(request, {
        'requestId': id,
        'senderId': sender,
        'receiverId': recipient,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> markRequestRead(FriendRequestModel request) =>
      _firestore.runTransaction((transaction) async {
        final ref = _requests.doc(request.requestId);
        final current = (await transaction.get(ref)).data();
        final createdAt = request.createdAt;
        if (current == null ||
            current['senderId'] != request.senderId ||
            current['receiverId'] != request.receiverId ||
            current['status'] != 'pending' ||
            current['readAt'] != null ||
            (createdAt != null &&
                current['createdAt'] != Timestamp.fromDate(createdAt))) {
          return;
        }
        transaction.update(ref, {'readAt': FieldValue.serverTimestamp()});
      });

  Future<void> respond(String uid, FriendRequestModel request, String status) =>
      _firestore.runTransaction((transaction) async {
        final ref = _requests.doc(request.requestId);
        final current = (await transaction.get(ref)).data();
        if (current == null ||
            current['senderId'] != request.senderId ||
            current['receiverId'] != request.receiverId ||
            current['createdAt'] !=
                (request.createdAt == null
                    ? null
                    : Timestamp.fromDate(request.createdAt!))) {
          throw StateError('This request has changed. Please refresh.');
        }
        final withdraw = status == 'withdrawn';
        if (current[withdraw ? 'senderId' : 'receiverId'] != uid) {
          throw StateError('You cannot change this request.');
        }
        if (current['status'] == status) return;
        if (current['status'] != 'pending') {
          throw StateError('This request is no longer pending.');
        }
        if (status == 'accepted') {
          final pair = pairId(request.senderId, request.receiverId);
          final users = [request.senderId, request.receiverId]..sort();
          transaction.set(_friends.doc(pair), {
            'friendshipId': pair,
            'userIds': users,
            'requestId': ref.id,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
        transaction.update(ref, {'status': status});
      });

  CollectionReference<Map<String, dynamic>> _meetup(String eventId) =>
      _firestore
          .collection('meetup_connections')
          .doc(eventId)
          .collection('students');

  Stream<Set<String>> watchMeetupStudents(String eventId) =>
      _meetup(eventId)
          .snapshots()
          .map((snapshot) => snapshot.docs.map((doc) => doc.id).toSet());

  Future<void> setMeetupVisibility(String eventId, String uid, bool visible) {
    final ref = _meetup(eventId).doc(uid);
    return visible ? ref.set({'visible': true}) : ref.delete();
  }

  Future<void> remove(String uid, FriendshipModel friendship) {
    if (!friendship.userIds.contains(uid)) {
      throw StateError('You cannot remove this friendship.');
    }
    return _friends.doc(friendship.friendshipId).delete();
  }
}
