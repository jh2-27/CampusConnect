import '../../../core/constants/friend_constants.dart';
import 'friend_requests_model.dart';
import 'friendship_model.dart';

class FriendConnections {
  const FriendConnections(this.incoming, this.sent, this.friends);

  final List<FriendRequestModel> incoming;
  final List<FriendRequestModel> sent;
  final List<FriendshipModel> friends;

  FriendshipModel? friendshipWith(String uid) => friends
      .where((friendship) => friendship.userIds.contains(uid))
      .firstOrNull;

  FriendRequestModel? pendingFrom(String uid) => incoming
      .where(
        (request) =>
            request.senderId == uid &&
            request.status == FriendshipStatus.pending,
      )
      .firstOrNull;

  FriendRequestModel? pendingTo(String uid) => sent
      .where(
        (request) =>
            request.receiverId == uid &&
            request.status == FriendshipStatus.pending,
      )
      .firstOrNull;
}
