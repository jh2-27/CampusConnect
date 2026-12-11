import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:group_project_repo/core/constants/event_constants.dart';
import 'package:group_project_repo/core/constants/friend_constants.dart';
import 'package:group_project_repo/core/routing/app_routes.dart';
import 'package:group_project_repo/core/routing/signed_in_scope.dart';
import 'package:group_project_repo/core/widgets/navigation/campus_app_bar.dart';
import 'package:group_project_repo/core/widgets/navigation/campus_bottom_nav_bar.dart';
import 'package:group_project_repo/core/widgets/navigation/campus_tabs.dart';
import 'package:group_project_repo/features/auth/models/user_model.dart';
import 'package:group_project_repo/features/auth/services/auth_service.dart';
import 'package:group_project_repo/features/events/models/event_model.dart';
import 'package:group_project_repo/features/events/services/event_service.dart';
import 'package:group_project_repo/features/events/ui/screens/create_event_screen.dart';
import 'package:group_project_repo/features/events/ui/screens/event_details_screen.dart';
import 'package:group_project_repo/features/facilities/models/facility_model.dart';
import 'package:group_project_repo/features/facilities/ui/screens/facility_details_screen.dart';
import 'package:group_project_repo/features/friends/models/friend_requests_model.dart';
import 'package:group_project_repo/features/friends/models/friend_profile_details.dart';
import 'package:group_project_repo/features/friends/models/friendship_model.dart';
import 'package:group_project_repo/features/friends/models/student_profile.dart';
import 'package:group_project_repo/features/friends/services/friend_service.dart';
import 'package:group_project_repo/features/friends/ui/screens/friends_tab_screen.dart';
import 'package:group_project_repo/features/notifications/models/inbox_item.dart';
import 'package:group_project_repo/features/notifications/repositories/invite_repository.dart';
import 'package:group_project_repo/features/notifications/repositories/notification_repository.dart';
import 'package:group_project_repo/features/notifications/ui/notifications_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  test('event availability uses inclusive start and end times', () {
    final start = DateTime(2026, 12, 3, 10);
    const tick = Duration(microseconds: 1);
    final event = _detailEvent(start);
    expect(event.availabilityAt(start.subtract(tick)), EventAvailability.open);
    expect(event.availabilityAt(start), EventAvailability.inProgress);
    expect(event.availabilityAt(start.add(tick)), EventAvailability.inProgress);
    expect(
      event.availabilityAt(event.endAt.subtract(tick)),
      EventAvailability.inProgress,
    );
    expect(event.availabilityAt(event.endAt), EventAvailability.ended);
    expect(
      event.availabilityAt(event.endAt.add(tick)),
      EventAvailability.ended,
    );

    final full = _detailEvent(start, status: EventStatus.full);
    expect(full.availabilityAt(start.subtract(tick)), EventAvailability.full);
    expect(full.availabilityAt(start), EventAvailability.inProgress);
    expect(full.availabilityAt(event.endAt), EventAvailability.ended);
    expect(
      _detailEvent(
        start,
        participants: ['student'],
      ).availabilityAt(start.subtract(tick)),
      EventAvailability.full,
    );
    expect(
      _detailEvent(
        start,
        status: EventStatus.completed,
      ).availabilityAt(start.subtract(tick)),
      EventAvailability.ended,
    );
    expect(
      _detailEvent(
        start,
        status: EventStatus.cancelled,
      ).availabilityAt(event.endAt),
      EventAvailability.cancelled,
    );
  });

  testWidgets('an ended event stored as open explains why joining is closed', (
    tester,
  ) async {
    final events = _Events();
    await _mountNavigation(tester, ThemeMode.dark, eventService: events);
    final start = tester.binding.clock.now().subtract(const Duration(days: 1));
    await _openEventDetails(tester, events, _detailEvent(start));

    expect(find.text('Ended'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Event ended'), 180);
    expect(find.text('Ended'), findsOneWidget);
    expect(find.text('Open'), findsNothing);
    expect(find.text('Join event'), findsNothing);
  });

  testWidgets('event detail follows a rescheduled start and end on screen', (
    tester,
  ) async {
    final events = _Events();
    await _mountNavigation(tester, ThemeMode.light, eventService: events);
    final oldStart = tester.binding.clock.now().add(const Duration(minutes: 2));
    final start = oldStart.add(const Duration(minutes: 3));
    await _openEventDetails(tester, events, _detailEvent(oldStart));
    final join = find.widgetWithText(ShadButton, 'Join event');
    await tester.scrollUntilVisible(join, 180);
    events.detailUpdates.add(_detailEvent(start));
    await tester.pump();

    await tester.pump(oldStart.difference(tester.binding.clock.now()));
    expect(tester.widget<ShadButton>(join).onPressed, isNotNull);
    await tester.pump(start.difference(tester.binding.clock.now()));
    expect(join, findsNothing);
    final closed = find.textContaining('Joining closed. This event started at');
    expect(closed, findsOneWidget);
    expect(find.text('In progress'), findsOneWidget);
    await tester.pump(const Duration(hours: 1));
    expect(closed, findsNothing);
    expect(find.text('Event ended'), findsOneWidget);
  });

  testWidgets('event detail refreshes after resuming past the cutoff', (
    tester,
  ) async {
    final events = _Events();
    await _mountNavigation(tester, ThemeMode.light, eventService: events);
    final start = tester.binding.clock.now().add(const Duration(minutes: 5));
    var elapsedWhileInactive = Duration.zero;
    await _openEventDetails(
      tester,
      events,
      _detailEvent(start),
      now: () => tester.binding.clock.now().add(elapsedWhileInactive),
    );
    await tester.scrollUntilVisible(find.text('Join event'), 180);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    elapsedWhileInactive = const Duration(hours: 2);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text('Join event'), findsNothing);
    expect(find.text('Event ended'), findsOneWidget);
  });

  testWidgets('failed join across the start leaves the cutoff visible', (
    tester,
  ) async {
    final response = Completer<void>();
    final events = _Events(joinResponse: response.future);
    await _mountNavigation(tester, ThemeMode.light, eventService: events);
    final start = tester.binding.clock.now().add(const Duration(minutes: 2));
    await _openEventDetails(tester, events, _detailEvent(start));
    final join = find.text('Join event');
    await tester.scrollUntilVisible(join, 180);
    await tester.drag(find.byType(ListView), const Offset(0, -160));
    await tester.pumpAndSettle();
    await tester.tap(join);
    expect(events.joinedEventId, 'detail-event');
    await tester.pump(start.difference(tester.binding.clock.now()));
    response.completeError(StateError('This event has already started.'));
    await tester.pumpAndSettle();
    expect(find.text('This event has already started.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(join, findsNothing);
    expect(find.textContaining('Joining closed.'), findsOneWidget);
  });

  testWidgets(
    'attendees can leave during the event and connect after it ends',
    (tester) async {
      final events = _Events();
      await _mountNavigation(tester, ThemeMode.light, eventService: events);
      final start = tester.binding.clock.now().subtract(
        const Duration(minutes: 5),
      );
      await _openEventDetails(
        tester,
        events,
        _detailEvent(start, participants: ['student']),
      );
      final leave = find.text('Leave event');
      await tester.scrollUntilVisible(leave, 180);
      await tester.drag(find.byType(ListView), const Offset(0, -160));
      await tester.pumpAndSettle();
      await tester.tap(leave);
      await tester.pumpAndSettle();
      expect(
        find.text('You’ll be removed from the participant list.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await tester.pump(
        start
            .add(const Duration(hours: 1))
            .difference(tester.binding.clock.now()),
      );
      expect(leave, findsNothing);
      await tester.scrollUntilVisible(
        find.text('Connect after the meetup'),
        140,
      );
      expect(find.text('Connect after the meetup'), findsOneWidget);
    },
  );

  testWidgets('organizers keep their existing event management controls', (
    tester,
  ) async {
    final events = _Events();
    await _mountNavigation(tester, ThemeMode.light, eventService: events);
    final start = tester.binding.clock.now().add(const Duration(minutes: 2));
    await _openEventDetails(
      tester,
      events,
      _detailEvent(start, organizerId: 'student'),
    );
    final edit = find.widgetWithText(ShadButton, 'Edit details');
    await tester.scrollUntilVisible(find.text('Delete event'), 180);
    expect(tester.widget<ShadButton>(edit).onPressed, isNotNull);
    expect(find.text('Invite friends'), findsOneWidget);
    await tester.pump(start.difference(tester.binding.clock.now()));
    expect(tester.widget<ShadButton>(edit).onPressed, isNull);
    expect(find.text('Invite friends'), findsNothing);
    expect(find.text('Delete event'), findsOneWidget);
    expect(find.text('Join event'), findsNothing);
  });

  testWidgets('creating from a facility saves its ID and returns to it', (
    tester,
  ) async {
    final events = _Events();
    await _mountNavigation(tester, ThemeMode.light, eventService: events);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));

    void openFacility({required bool active}) {
      unawaited(
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => FacilityDetailsScreen(
              facility: _gym(active: active),
              authService: _Auth(),
              eventService: events,
            ),
          ),
        ),
      );
    }

    openFacility(active: false);
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();

    openFacility(active: true);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    final picker = find.byWidgetPredicate(
      (widget) => widget is DropdownButtonFormField<FacilityModel>,
    );
    expect(find.text('Campus gym'), findsOneWidget);
    expect(picker, findsNothing);
    expect(events.facilityLoads, 0);

    final inputs = find.byType(TextFormField);
    await tester.enterText(inputs.at(0), 'Campus practice');
    await tester.enterText(inputs.at(1), 'Bring a racket');
    await tester.tap(find.text('Event type'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(EventType.sports.value).last);
    await tester.pumpAndSettle();

    final start = find.text('Choose start date and time');
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pumpAndSettle();
    final dateDialog = find.byType(DatePickerDialog);
    final strings = MaterialLocalizations.of(tester.element(dateDialog));
    await tester.tap(find.byTooltip(strings.inputDateModeButtonLabel));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(of: dateDialog, matching: find.byType(TextField)),
      strings.formatCompactDate(DateTime.now().add(const Duration(days: 2))),
    );
    await tester.tap(find.text(strings.okButtonLabel));
    await tester.pumpAndSettle();
    await tester.tap(find.text(strings.okButtonLabel));
    await tester.pumpAndSettle();

    for (final (index, value) in [(2, '60'), (3, '8')]) {
      await tester.ensureVisible(inputs.at(index));
      await tester.enterText(inputs.at(index), value);
    }
    final submit = find.widgetWithText(ShadButton, 'Create event');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(events.createdFacilityId, 'gym');
    expect(find.text('Event Detail'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Explore events here'), findsOneWidget);

    unawaited(navigator.pushNamed<void>(AppRoutes.createEvent));
    await tester.pumpAndSettle();
    expect(picker, findsOneWidget);
    expect(events.facilityLoads, 1);
  });

  testWidgets('facility events filter by facility and preserve the Back path', (
    tester,
  ) async {
    await _mountNavigation(tester, ThemeMode.light);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Facilities'));
    await tester.pumpAndSettle();

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => FacilityDetailsScreen(
            facility: FacilityModel(
              facilityId: 'gym',
              name: 'Campus gym',
              description: 'Indoor courts',
              location: 'Main campus',
              facilityType: 'Gym',
              isActive: true,
            ),
            authService: _Auth(),
            eventService: _Events(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Explore events here'));
    await tester.pumpAndSettle();

    expect(find.text('Events at Campus gym'), findsOneWidget);
    expect(find.text('Badminton 0'), findsOneWidget);
    expect(find.text('Outdoor soccer'), findsNothing);
    expect(_selectedIndex(tester), CampusDestination.facilities.index);

    await tester.tap(find.text('Badminton 0'));
    await tester.pumpAndSettle();
    expect(find.text('Event Detail'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Events at Campus gym'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Explore events here'), findsOneWidget);
  });

  testWidgets('the tab shell retains event search and scroll position', (
    tester,
  ) async {
    await _mountNavigation(tester, ThemeMode.dark, useCampusTabs: true);
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.text('Create event'), findsOneWidget);

    final eventsTab = find.widgetWithText(NavigationDestination, 'Events');
    await tester.tap(eventsTab);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Badminton');
    await tester.pumpAndSettle();

    final scrollable = find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    );
    await tester.drag(scrollable, const Offset(0, -400));
    await tester.pumpAndSettle();
    final offset = tester.state<ScrollableState>(scrollable).position.pixels;
    expect(offset, greaterThan(0));

    await tester.tap(find.widgetWithText(NavigationDestination, 'Friends'));
    await tester.pumpAndSettle();
    expect(find.text('Create event'), findsNothing);

    await tester.tap(eventsTab);
    await tester.pumpAndSettle();
    final position = tester.state<ScrollableState>(scrollable).position;
    expect(position.pixels, offset);
    position.jumpTo(0);
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      'Badminton',
    );
    expect(find.text('Create event'), findsOneWidget);
  });

  testWidgets('the header centers the logo and shares the friend search', (
    tester,
  ) async {
    await _mountNavigation(tester, ThemeMode.dark);

    final menu = _label('Open account menu');
    final addFriend = _label('Add friend');
    expect(tester.getCenter(find.byType(SvgPicture)).dx, closeTo(180, 1));
    expect(tester.getCenter(menu).dx, lessThan(180));
    expect(tester.getCenter(addFriend).dx, greaterThan(180));

    await tester.tap(menu);
    await tester.pumpAndSettle();
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(tester.getTopLeft(find.byType(ShadSheet)).dx, closeTo(0, 1));

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Settings page'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Home content'), findsOneWidget);

    await tester.tap(menu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile page'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(addFriend);
    await tester.pumpAndSettle();
    expect(find.text('@username'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Home content'), findsOneWidget);

    await tester.tap(find.text('Friends'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Find friends'));
    await tester.pumpAndSettle();
    expect(find.text('@username'), findsOneWidget);
    expect(find.byType(ShadInputFormField), findsOneWidget);
  });

  testWidgets(
    'the account sheet shows the student and pins sign out to the bottom',
    (tester) async {
      var signOuts = 0;
      await _mountNavigation(
        tester,
        ThemeMode.light,
        onSignOut: () async {
          signOuts++;
        },
      );
      await tester.tap(_label('Open account menu'));
      await tester.pumpAndSettle();

      final sheet = find.byType(ShadSheet);
      final avatar = find.descendant(
        of: sheet,
        matching: find.byType(ShadAvatar),
      );
      final firstName = find.text('Student');
      final username = find.text('@student');
      final signOut = find.text('Sign out');
      expect(avatar, findsOneWidget);
      expect(find.text('Account'), findsNothing);
      expect(find.text('Student Example'), findsNothing);
      expect(
        tester.getCenter(avatar).dx,
        lessThan(tester.getCenter(firstName).dx),
      );
      expect(
        tester.getCenter(username).dy,
        greaterThan(tester.getCenter(firstName).dy),
      );
      expect(
        tester.getBottomLeft(sheet).dy - tester.getBottomLeft(signOut).dy,
        lessThan(64),
      );

      await tester.tap(signOut);
      await tester.pumpAndSettle();
      expect(signOuts, 1);
      expect(sheet, findsNothing);
    },
  );

  testWidgets('a friend card opens socials and removal refreshes the list', (
    tester,
  ) async {
    final friends = _Friends(
      friendship: FriendshipModel(
        friendshipId: 'friend~student',
        userIds: ['student', 'friend'],
      ),
    );
    await _mountNavigation(tester, ThemeMode.light, friends: friends);

    // The search sheet can be the only subscriber before the Friends tab mounts.
    await tester.tap(_label('Add friend'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'friend');
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(ShadSheet),
        matching: find.text('Friends'),
      ),
      findsOneWidget,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Friends'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Friend Tester'));
    await tester.pumpAndSettle();
    expect(find.byType(ShadSheet), findsOneWidget);
    expect(find.text('I play badminton.'), findsOneWidget);
    expect(find.text('GitHub'), findsOneWidget);
    expect(find.text('friend-dev'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Remove friend'));
    await tester.pumpAndSettle();
    _expectSignOutColors(tester, 'Remove');
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Friend Tester'), findsNothing);
    expect(
      find.text('Your accepted friends will appear here.'),
      findsOneWidget,
    );
  });

  testWidgets('an incoming friend request opens the correct Friends section', (
    tester,
  ) async {
    final friends = _Friends(
      requests: [
        FriendRequestModel(
          requestId: 'friend~student',
          senderId: 'friend',
          receiverId: 'student',
          status: FriendshipStatus.pending,
          createdAt: DateTime.utc(2026, 12, 3),
        ),
      ],
    );
    await _mountNavigation(tester, ThemeMode.light, friends: friends);
    expect(_label('Unread notifications'), findsOneWidget);

    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Friend request'), findsOneWidget);
    await tester.tap(find.text('Friend Tester'));
    await tester.pumpAndSettle();

    expect(_selectedIndex(tester), CampusDestination.friends.index);
    expect(find.text('Incoming'), findsOneWidget);
    expect(find.text('Accept'), findsOneWidget);
    _expectSignOutColors(tester, 'Decline');
    expect(_label('Unread notifications'), findsNothing);

    await tester.tap(find.text('Decline'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Friend request'), findsNothing);
    expect(find.text('Badminton'), findsOneWidget);
  });

  testWidgets(
    'clearing notifications hides existing items and keeps pending requests',
    (tester) async {
      final friends = _Friends(
        requests: [
          FriendRequestModel(
            requestId: 'friend~student',
            senderId: 'friend',
            receiverId: 'student',
            status: FriendshipStatus.pending,
            createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
          ),
        ],
      );
      await _mountNavigation(tester, ThemeMode.light, friends: friends);
      await tester.tap(find.text('Notifications'));
      await tester.pumpAndSettle();
      expect(find.text('Friend request'), findsOneWidget);
      expect(find.text('Badminton'), findsOneWidget);
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      _expectSignOutColors(tester, 'Cancel');
      await tester.tap(
        find.descendant(
          of: find.byType(ShadDialog),
          matching: find.text('Clear'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Friend request'), findsNothing);
      expect(find.text('Badminton'), findsNothing);
      expect(_label('Unread notifications'), findsNothing);

      await tester.tap(find.text('Friends'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Requests'));
      await tester.pumpAndSettle();
      expect(find.text('Accept'), findsOneWidget);

      friends.requests = [
        ...friends.requests,
        FriendRequestModel(
          requestId: 'other~student',
          senderId: 'other',
          receiverId: 'student',
          status: FriendshipStatus.pending,
          createdAt: DateTime.now().add(const Duration(seconds: 5)),
        ),
      ];
      friends.requestChanges.add(friends.requests);
      await tester.pumpAndSettle();
      expect(_label('Unread notifications'), findsOneWidget);
      await tester.tap(find.text('Notifications'));
      await tester.pumpAndSettle();
      expect(find.text('Friend request'), findsOneWidget);
    },
  );

  testWidgets(
    'opening an invitation clears the tab badge and preserves the active tab',
    (tester) async {
      final notifications = await _mountNavigation(tester, ThemeMode.light);
      notifications.unread.add(true);
      await tester.pumpAndSettle();
      expect(_label('Unread notifications'), findsOneWidget);

      await tester.tap(find.text('Notifications'));
      await tester.pumpAndSettle();
      expect(_selectedIndex(tester), CampusDestination.notifications.index);
      expect(find.text('Badminton'), findsOneWidget);

      await tester.tap(find.text('Badminton'));
      await tester.pumpAndSettle();
      expect(find.text('Badminton'), findsOneWidget);
      final join = find.widgetWithText(ShadButton, 'Join event');
      final decline = find.widgetWithText(ShadButton, 'Decline invitation');
      await tester.scrollUntilVisible(decline, 180);
      _expectSignOutColors(tester, 'Decline invitation');
      expect(tester.getSize(decline).width, tester.getSize(join).width);
      final theme = ShadTheme.of(tester.element(join));
      expect(
        tester.widget<ShadButton>(decline).decoration?.border?.radius,
        theme.primaryButtonTheme.decoration?.border?.radius ?? theme.radius,
      );
      expect(
        tester.getTopLeft(decline).dy,
        greaterThan(tester.getBottomLeft(join).dy),
      );
      expect(
        tester.widget<ShadButton>(decline).variant,
        ShadButtonVariant.destructive,
      );
      expect(_selectedIndex(tester), CampusDestination.notifications.index);
      expect(_label('Unread notifications'), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Badminton'), findsOneWidget);
      expect(_selectedIndex(tester), CampusDestination.notifications.index);

      await tester.tap(find.text('Badminton'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(NavigationDestination, 'Notifications'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Event Detail'), findsNothing);
      expect(find.text('Badminton'), findsOneWidget);
    },
  );
}

EventModel _detailEvent(
  DateTime start, {
  EventStatus status = EventStatus.open,
  String organizerId = 'organizer',
  List<String> participants = const [],
}) => EventModel(
  eventId: 'detail-event',
  title: 'Campus workout',
  description: 'Meet at the gym.',
  organizerId: organizerId,
  facilityId: 'gym',
  startAt: start,
  eventType: EventType.fitness,
  maxParticipants: 1,
  status: status,
  eventDuration: 60,
  participantIds: participants,
);

Future<void> _openEventDetails(
  WidgetTester tester,
  _Events events,
  EventModel event, {
  DateTime Function()? now,
}) async {
  addTearDown(events.detailUpdates.close);
  unawaited(
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute<void>(
            builder: (_) => EventDetailsScreen(
              event: event,
              eventService: events,
              authService: _Auth(),
              now: now ?? tester.binding.clock.now,
            ),
          ),
        ),
  );
  await tester.pumpAndSettle();
}

void _expectSignOutColors(WidgetTester tester, String label) {
  final finder = find.widgetWithText(ShadButton, label);
  final button = tester.widget<ShadButton>(finder);
  final theme = ShadTheme.of(tester.element(finder));
  expect(button.foregroundColor, theme.colorScheme.destructive);
  expect(
    button.backgroundColor,
    theme.ghostButtonTheme.backgroundColor ?? Colors.transparent,
  );
}

Finder _label(String label) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.label == label,
);

int _selectedIndex(WidgetTester tester) =>
    tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

Future<_Notifications> _mountNavigation(
  WidgetTester tester,
  ThemeMode mode, {
  Future<void> Function()? onSignOut,
  _Friends? friends,
  bool useCampusTabs = false,
  _Events? eventService,
}) async {
  tester.view.physicalSize = const Size(360, 720);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final profile = UserModel(
    userId: 'student',
    displayName: 'Student Example',
    username: 'student',
    email: 'student@example.test',
    programName: 'Development',
  );
  final notifications = _Notifications();
  final friendService = friends ?? _Friends();
  final scope = SignedInState(
    'student',
    friendService,
    _Invites(),
    notifications,
  );
  final auth = _Auth();
  final events = eventService ?? _Events();
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    scope.dispose();
    await notifications.unread.close();
    await notifications.cleared.close();
    await friendService.changes.close();
    await friendService.requestChanges.close();
  });
  await tester.pumpWidget(
    ShadApp(
      theme: ShadThemeData(
        brightness: Brightness.light,
        colorScheme: const ShadZincColorScheme.light(),
        textTheme: ShadTextTheme(family: 'Ahem'),
      ),
      darkTheme: ShadThemeData(
        brightness: Brightness.dark,
        colorScheme: const ShadZincColorScheme.dark(),
        textTheme: ShadTextTheme(family: 'Ahem'),
      ),
      themeMode: mode,
      builder: (context, child) => SignedInScope(
        scope,
        profile: profile,
        onSignOut: onSignOut ?? () async {},
        child: child!,
      ),
      routes: {
        AppRoutes.createEvent: (context) => CreateEventScreen(
          eventService: events,
          authService: auth,
          organizerId: scope.userId,
          facility: ModalRoute.settingsOf(context)?.arguments as FacilityModel?,
        ),
        AppRoutes.profile: (_) => const Scaffold(body: Text('Profile page')),
        AppRoutes.settings: (_) => const Scaffold(body: Text('Settings page')),
      },
      home: useCampusTabs
          ? CampusTabs(authService: auth, eventService: events, state: scope)
          : Scaffold(
              bottomNavigationBar: const CampusBottomNavBar(),
              body: ValueListenableBuilder(
                valueListenable: scope.tab,
                builder: (context, destination, _) => switch (destination) {
                  CampusDestination.friends => const FriendsTabScreen(),
                  CampusDestination.notifications => NotificationsScreen(
                    eventService: events,
                    authService: auth,
                  ),
                  _ => const CustomScrollView(
                    slivers: [
                      CampusAppBar(),
                      SliverToBoxAdapter(child: Text('Home content')),
                    ],
                  ),
                },
              ),
            ),
    ),
  );
  await tester.pumpAndSettle();
  return notifications;
}

class _Friends implements FriendService {
  _Friends({this.friendship, this.requests = const []});

  List<FriendRequestModel> requests;
  final requestChanges = StreamController<List<FriendRequestModel>>.broadcast();

  FriendshipModel? friendship;
  final changes = StreamController<List<FriendshipModel>>.broadcast();
  static const _profile = StudentProfile(
    userId: 'friend',
    username: 'friend',
    displayName: 'Friend Tester',
  );

  @override
  Stream<List<FriendRequestModel>> watchRequests(
    String uid, {
    required bool incoming,
  }) async* {
    yield incoming ? requests : const [];
    if (incoming) yield* requestChanges.stream;
  }

  @override
  Future<void> markRequestRead(FriendRequestModel request) async {
    requests = [
      for (final item in requests)
        if (item.requestId != request.requestId)
          item
        else
          FriendRequestModel(
            requestId: item.requestId,
            senderId: item.senderId,
            receiverId: item.receiverId,
            status: item.status,
            createdAt: item.createdAt,
            isRead: true,
          ),
    ];
    requestChanges.add(requests);
  }

  @override
  Future<void> decline(String uid, FriendRequestModel request) async {
    requests = requests
        .where((item) => item.requestId != request.requestId)
        .toList();
    requestChanges.add(requests);
  }

  @override
  Stream<List<FriendshipModel>> watchFriends(String uid) async* {
    yield [?friendship];
    yield* changes.stream;
  }

  @override
  Stream<Set<String>> watchMeetupStudents(String eventId) =>
      Stream.value(const {});

  @override
  Future<StudentProfile?> findByUsername(String username) async => _profile;

  @override
  Future<StudentProfile?> getStudent(String uid) async => _profile;

  @override
  Future<FriendProfileDetails> getFriendDetails(String uid) async =>
      const FriendProfileDetails(
        bio: 'I play badminton.',
        socials: {'github': 'friend-dev'},
      );

  @override
  Future<void> remove(String uid, FriendshipModel item) async {
    friendship = null;
    changes.add(const []);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Invites implements InviteRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Notifications implements NotificationRepository {
  final unread = StreamController<bool>.broadcast();
  final cleared = StreamController<DateTime?>.broadcast();

  @override
  Stream<DateTime?> watchClearedAt(String uid) async* {
    yield null;
    yield* cleared.stream;
  }

  @override
  Future<void> clearInbox(String uid) async => cleared.add(DateTime.now());

  @override
  Stream<bool> watchUnreadSince(String uid, DateTime cutoff) =>
      Stream.value(false);

  @override
  Stream<bool> watchUnread(String uid) async* {
    yield false;
    yield* unread.stream;
  }

  @override
  Stream<List<InboxItem>> watchInbox(String uid, int limit) => Stream.value([
    InboxItem('invitation', true, {
      'eventId': 'badminton',
      'eventTitle': 'Badminton',
      'organizerId': 'organizer',
      'status': 'pending',
    }),
  ]);

  @override
  Future<void> markRead(InboxItem item) async => unread.add(false);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Auth implements AuthService {
  @override
  String get currentUserId => 'student';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Events implements EventService {
  _Events({this.joinResponse});

  int facilityLoads = 0;
  String? createdFacilityId;
  final detailUpdates = StreamController<EventModel?>.broadcast();
  final Future<void>? joinResponse;
  String? joinedEventId;

  @override
  Future<void> joinEvent(String eventId, String userId) async {
    joinedEventId = eventId;
    await joinResponse;
  }

  @override
  Future<List<FacilityModel>> getActiveFacilities() async {
    facilityLoads++;
    return [_gym(active: true)];
  }

  @override
  Future<EventModel> createEvent({
    required String title,
    required String description,
    required String organizerId,
    required String facilityId,
    required EventType eventType,
    required DateTime startAt,
    required int maxParticipants,
    required int eventDuration,
    EventStatus status = EventStatus.open,
  }) async {
    createdFacilityId = facilityId;
    return _event('new-event', title, facilityId: facilityId);
  }

  @override
  Stream<List<EventModel>> watchEventsByOrganizer(String uid) =>
      Stream.value(const []);

  @override
  Stream<List<EventModel>> watchDiscoverableEvents() => Stream.value([
    _event('soccer', 'Outdoor soccer', facilityId: 'field'),
    for (var index = 0; index < 12; index++)
      _event('badminton-$index', 'Badminton $index'),
  ]);

  @override
  Stream<EventModel?> watchEvent(String eventId) => eventId == 'detail-event'
      ? detailUpdates.stream
      : Stream.value(_event(eventId, 'Badminton'));

  EventModel _event(
    String eventId,
    String title, {
    String facilityId = 'gym',
  }) => EventModel(
    eventId: eventId,
    title: title,
    description: 'Bring a racket',
    organizerId: 'organizer',
    facilityId: facilityId,
    startAt: DateTime.now().add(const Duration(days: 1)),
    eventType: EventType.sports,
    maxParticipants: 4,
    status: EventStatus.open,
    eventDuration: 60,
  );

  @override
  Future<FacilityModel?> getEventFacility(String facilityId) async => null;

  @override
  Future<String?> getDisplayName(String userId) async => 'Organizer';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

FacilityModel _gym({required bool active}) => FacilityModel(
  facilityId: 'gym',
  name: 'Campus gym',
  description: 'Indoor courts',
  location: 'Main campus',
  facilityType: 'Gym',
  isActive: active,
);
