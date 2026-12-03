import '../../auth/models/user_model.dart';
import '../../auth/repositories/user_repository.dart';
import '../models/friend_requests_model.dart';
import '../models/friendship_model.dart';
import '../models/student_profile.dart';
import '../models/friend_profile_details.dart';
import '../repositories/friend_repository.dart';

class FriendService {
  FriendService(this._friends, this._users);

  final FriendRepository _friends;
  final UserRepository _users;

  Stream<List<FriendRequestModel>> watchRequests(
    String uid, {
    required bool incoming,
  }) => _friends.watchRequests(uid, incoming: incoming);

  Stream<List<FriendshipModel>> watchFriends(String uid) =>
      _friends.watchFriends(uid);

  Future<StudentProfile?> findByUsername(String username) =>
      _users.findStudentByUsername(username);

  Future<StudentProfile?> getStudent(String uid) => _users.getStudent(uid);

  Future<FriendProfileDetails> getFriendDetails(String uid) =>
      _users.getFriendDetails(uid);

  Future<void> publishProfile(UserModel profile, {String? username}) =>
      _users.publishStudent(profile, username: username);

  Future<void> markRequestRead(FriendRequestModel request) =>
      _friends.markRequestRead(request);

  Future<void> send(String uid, String recipient) =>
      _friends.send(uid, recipient);
  Future<void> accept(String uid, FriendRequestModel request) =>
      _friends.respond(uid, request, 'accepted');
  Future<void> decline(String uid, FriendRequestModel request) =>
      _friends.respond(uid, request, 'declined');
  Future<void> withdraw(String uid, FriendRequestModel request) =>
      _friends.respond(uid, request, 'withdrawn');
  Stream<Set<String>> watchMeetupStudents(String eventId) =>
      _friends.watchMeetupStudents(eventId);

  Future<void> setMeetupVisibility(String eventId, String uid, bool visible) =>
      _friends.setMeetupVisibility(eventId, uid, visible);

  Future<void> remove(String uid, FriendshipModel friendship) =>
      _friends.remove(uid, friendship);
}
