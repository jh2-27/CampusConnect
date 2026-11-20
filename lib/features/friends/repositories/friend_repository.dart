import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:group_project_repo/core/constants/friend_constants.dart';
import 'package:group_project_repo/features/friends/models/friend_requests_model.dart';
import 'package:group_project_repo/features/friends/models/friendship_model.dart';

class FriendRepository {
  final FirebaseFirestore _firestore;

  FriendRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _requestsRef =>
      _firestore.collection('friend_requests');

  CollectionReference get _friendshipsRef =>
      _firestore.collection('friendships');

  Map<String, dynamic> _readDocData(DocumentSnapshot doc, String entityName) {
    final rawData = doc.data();
    if (rawData is! Map<String, dynamic>) {
      throw FormatException(
        'Expected Map<String, dynamic> for $entityName "${doc.id}", got ${rawData.runtimeType}',
      );
    }
    return rawData;
  }

  Future<String> createFriendRequest(FriendRequestModel request) async {
    final docRef = _requestsRef.doc();
    final requestToSave = FriendRequestModel(
      requestId: request.requestId.trim().isNotEmpty
          ? request.requestId
          : docRef.id,
      senderId: request.senderId,
      receiverId: request.receiverId,
      status: request.status,
      createdAt: request.createdAt,
    );

    await docRef.set(requestToSave.toMap());
    return docRef.id;
  }

  Future<void> updateFriendRequestStatus({
    required String requestId,
    required FriendshipStatus status,
  }) async {
    if (requestId.trim().isEmpty) {
      throw ArgumentError('requestId cannot be empty');
    }
    if (status.value.trim().isEmpty) {
      throw ArgumentError('status cannot be empty');
    }

    await _requestsRef.doc(requestId).update({'status': status.value});
  }

  Stream<List<FriendRequestModel>> watchIncomingRequests(String userId) {
    return _requestsRef
        .where('receiverId', isEqualTo: userId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => FriendRequestModel.fromMap(
                  _readDocData(doc, 'friend_request'),
                  doc.id,
                ),
              )
              .toList(),
        );
  }

  Future<String> createFriendship(FriendshipModel friendship) async {
    final docRef = _friendshipsRef.doc();
    final friendshipToSave = FriendshipModel(
      friendshipId: friendship.friendshipId.trim().isNotEmpty
          ? friendship.friendshipId
          : docRef.id,
      userIds: friendship.userIds,
      createdAt: friendship.createdAt,
    );

    await docRef.set(friendshipToSave.toMap());
    return docRef.id;
  }

  Future<List<FriendshipModel>> getFriendshipsForUser(String userId) async {
    if (userId.trim().isEmpty) {
      throw ArgumentError('userId cannot be empty');
    }

    final snapshot = await _friendshipsRef
        .where('userIds', arrayContains: userId)
        .get();

    return snapshot.docs
        .map(
          (doc) =>
              FriendshipModel.fromMap(_readDocData(doc, 'friendship'), doc.id),
        )
        .toList();
  }
}
