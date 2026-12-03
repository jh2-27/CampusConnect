import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show ScaffoldMessenger, SnackBar;
import 'package:rxdart/rxdart.dart';

import '../constants/friend_constants.dart';
import '../../features/friends/models/friend_connections.dart';
import '../../features/friends/models/friend_requests_model.dart';
import '../../features/notifications/models/inbox_item.dart';
import '../../features/auth/models/user_model.dart';
import '../../features/friends/services/friend_service.dart';
import '../../features/notifications/repositories/invite_repository.dart';
import '../../features/notifications/repositories/notification_repository.dart';
import '../widgets/navigation/campus_bottom_nav_bar.dart';

class SignedInScope extends InheritedWidget {
  const SignedInScope(
    this.state, {
    super.key,
    required this.profile,
    required this.onSignOut,
    required super.child,
  });

  final SignedInState state;
  final UserModel profile;
  final Future<void> Function() onSignOut;

  static SignedInState? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SignedInScope>()?.state;

  static SignedInState of(BuildContext context) => maybeOf(context)!;

  static UserModel profileOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SignedInScope>()!.profile;

  static Future<void> signOut(BuildContext context) async {
    final scope = context.dependOnInheritedWidgetOfExactType<SignedInScope>()!;
    try {
      await scope.onSignOut();
      if (context.mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not sign out. Try again.')),
        );
      }
    }
  }

  @override
  bool updateShouldNotify(SignedInScope oldWidget) =>
      state != oldWidget.state || profile != oldWidget.profile;
}

enum FriendsSection { friends, requests }

class SignedInState {
  SignedInState(this.userId, this.friends, this.invites, this.notifications) {
    _incomingSubscription = _incomingRequests.connect();
    _unreadSubscription = Rx.combineLatest2(
      notifications.watchUnread(userId).onErrorReturn(false),
      _incomingRequests
          .map(
            (requests) => requests.any(
              (request) =>
                  request.status == FriendshipStatus.pending && !request.isRead,
            ),
          )
          .onErrorReturn(false),
      (events, requests) => events || requests,
    ).listen((value) => unread.value = value);
  }

  final String userId;
  final FriendService friends;
  final InviteRepository invites;
  final NotificationRepository notifications;
  late final _incomingRequests = friends
      .watchRequests(userId, incoming: true)
      .publishReplay(maxSize: 1);
  late final StreamSubscription<List<FriendRequestModel>> _incomingSubscription;

  StreamSubscription<FriendConnections>? _connectionsSubscription;
  late final Stream<FriendConnections> connections = _connectFriends();

  Stream<FriendConnections> _connectFriends() {
    final stream = Rx.combineLatest3(
      _incomingRequests,
      friends.watchRequests(userId, incoming: false),
      friends.watchFriends(userId),
      FriendConnections.new,
    ).publishReplay(maxSize: 1);
    // Keep the Firestore listeners alive when the friend search sheet closes.
    _connectionsSubscription = stream.connect();
    return stream;
  }

  Stream<List<InboxItem>> watchInbox(int limit) => Rx.combineLatest2(
    notifications.watchInbox(userId, limit),
    _incomingRequests,
    (events, requests) => [
      ...events,
      for (final request in requests)
        if (request.status == FriendshipStatus.pending)
          InboxItem.request(request),
    ]..sort(InboxItem.newestFirst),
  );

  Future<void> markInboxItemRead(InboxItem item) {
    final request = item.friendRequest;
    if (request != null) {
      return item.isRead ? Future.value() : friends.markRequestRead(request);
    }
    return notifications.markRead(item);
  }

  final friendsSection = ValueNotifier(FriendsSection.friends);
  final unread = ValueNotifier(false);
  final tab = ValueNotifier(CampusDestination.home);
  final profileError = ValueNotifier<String?>(null);
  late final StreamSubscription<bool> _unreadSubscription;
  bool _disposed = false;

  Future<bool> publish(UserModel profile, {String? username}) async {
    try {
      await friends.publishProfile(profile, username: username);
      if (!_disposed) profileError.value = null;
      return true;
    } catch (error) {
      if (!_disposed) {
        profileError.value = error is StateError
            ? error.message
            : 'Could not publish your student profile. Try again.';
      }
      return false;
    }
  }

  void dispose() {
    _disposed = true;
    unawaited(_unreadSubscription.cancel());
    unawaited(_connectionsSubscription?.cancel());
    unawaited(_incomingSubscription.cancel());
    unread.dispose();
    friendsSection.dispose();
    tab.dispose();
    profileError.dispose();
  }
}
