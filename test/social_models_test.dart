import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:group_project_repo/features/friends/models/student_profile.dart';
import 'package:group_project_repo/features/friends/repositories/friend_repository.dart';
import 'package:group_project_repo/features/notifications/models/inbox_item.dart';
import 'package:group_project_repo/features/notifications/repositories/invite_repository.dart';

void main() {
  test('normalizes usernames and excludes invalid document paths', () {
    expect(
      StudentProfile.normalizeUsername('  @CampusFriend  '),
      'campusfriend',
    );
    expect(StudentProfile.isValidUsername('a/b'), isFalse);
    expect(StudentProfile.isValidUsername('@'), isFalse);
    expect(StudentProfile.isValidUsername('..'), isFalse);
    expect(StudentProfile.isValidUsername('CampusFriend'), isTrue);
  });

  test('pair and invitation keys are stable across retries', () {
    expect(
      FriendRepository.pairId('bob', 'ada'),
      FriendRepository.pairId('ada', 'bob'),
    );
    expect(InviteRepository.inviteId('meetup', 'ada'), 'meetup~ada');
  });

  test('reading an invite does not change its response', () {
    final time = Timestamp.fromDate(DateTime.utc(2026, 12, 3));
    final item = InboxItem('meetup~ada', true, {
      'eventId': 'meetup',
      'eventTitle': 'Badminton',
      'organizerId': 'bob',
      'status': 'pending',
      'createdAt': time,
      'readAt': time,
    });
    expect(item.isRead, isTrue);
    expect(item.pendingInvite, isTrue);
  });
}
