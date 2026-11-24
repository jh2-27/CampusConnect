import 'package:group_project_repo/core/constants/friend_constants.dart';
import 'package:group_project_repo/features/friends/models/friend_requests_model.dart';
import 'package:group_project_repo/features/friends/models/friendship_model.dart';
import 'package:group_project_repo/features/friends/repositories/friend_repository.dart';

class FriendService {
  final FriendRepository _friendRepository;

  FriendService({required FriendRepository friendRepository})
    : _friendRepository = friendRepository;

  Stream<List<FriendRequestModel>> watchIncomingRequests(String userId) {
    final cleanUserId = userId.trim();
    if (cleanUserId.isEmpty) {
      throw ArgumentError('userId cannot be empty');
    }
    return _friendRepository.watchIncomingRequests(cleanUserId);
  }

  Future<List<FriendshipModel>> getFriendshipsForUser(String userId) {
    final cleanUserId = userId.trim();
    if (cleanUserId.isEmpty) {
      throw ArgumentError('userId cannot be empty');
    }
    return _friendRepository.getFriendshipsForUser(cleanUserId);
  }

  Future<String> sendFriendRequest({
    required String senderId,
    required String receiverId,
  }) async {
    final cleanSenderId = senderId.trim();
    final cleanReceiverId = receiverId.trim();

    if (cleanSenderId.isEmpty) {
      throw ArgumentError('senderId cannot be empty');
    }
    if (cleanReceiverId.isEmpty) {
      throw ArgumentError('receiverId cannot be empty');
    }
    if (cleanSenderId == cleanReceiverId) {
      throw ArgumentError('Cannot send a friend request to yourself');
    }

    final request = FriendRequestModel(
      requestId: '',
      senderId: cleanSenderId,
      receiverId: cleanReceiverId,
      status: FriendshipStatus.pending,
      createdAt: DateTime.now(),
    );

    return _friendRepository.createFriendRequest(request);
  }

  Future<String> acceptFriendRequest({
    required FriendRequestModel request,
  }) async {
    if (request.requestId.trim().isEmpty) {
      throw ArgumentError('request.requestId cannot be empty');
    }
    if (request.status == FriendshipStatus.accepted) {
      throw StateError(
        'Friend request "${request.requestId}" is already accepted',
      );
    }

    await _friendRepository.updateFriendRequestStatus(
      requestId: request.requestId,
      status: FriendshipStatus.accepted,
    );

    final friendship = FriendshipModel(
      friendshipId: '',
      userIds: [request.senderId, request.receiverId],
      createdAt: DateTime.now(),
    );

    return _friendRepository.createFriendship(friendship);
  }

  Future<void> declineFriendRequest({required String requestId}) async {
    final cleanRequestId = requestId.trim();
    if (cleanRequestId.isEmpty) {
      throw ArgumentError('requestId cannot be empty');
    }

    await _friendRepository.updateFriendRequestStatus(
      requestId: cleanRequestId,
      status: FriendshipStatus.declined,
    );
  }
}
