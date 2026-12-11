import 'dart:async';

import 'package:group_project_repo/core/widgets/navigation/create_event_button.dart';

import '../../../../core/routing/signed_in_scope.dart';
import '../../../notifications/models/inbox_item.dart';
import '../widgets/edit_event_sheet.dart';
import '../widgets/invite_friends_sheet.dart';
import '../widgets/meetup_connections.dart';

import 'package:group_project_repo/features/auth/services/auth_service.dart';
import 'package:group_project_repo/features/facilities/models/facility_model.dart';
import 'package:group_project_repo/features/facilities/ui/widgets/facility_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/constants/event_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/navigation/campus_bottom_nav_bar.dart';
import '../../models/event_model.dart';
import '../../services/event_service.dart';
import '../controller/event_details_controller.dart';
import '../widgets/event_card.dart';

class EventDetailsScreen extends StatefulWidget {
  const EventDetailsScreen({
    super.key,
    this.event,
    this.eventId,
    this.invitation,
    required this.eventService,
    required this.authService,
    this.facility,
    this.now = DateTime.now,
  });

  final EventModel? event;
  final String? eventId;
  final InboxItem? invitation;
  final EventService eventService;
  final AuthService authService;
  final FacilityModel? facility;
  final DateTime Function() now;

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  late final _controller = EventDetailsController(
    widget.eventService,
    widget.authService,
    widget.event?.eventId ?? widget.eventId!,
  );
  late final _events = _controller.watchEvent();
  bool _saving = false;
  bool _declinedInvite = false;
  final _facilities = <String, Future<FacilityModel?>>{};
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  late final AppLifecycleListener _lifecycle;
  Timer? _availabilityTimer;
  DateTime? _refreshAt;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refreshAvailability);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _availabilityTimer?.cancel();
    super.dispose();
  }

  void _refreshAvailability() {
    if (!mounted) return;
    setState(() {
      _availabilityTimer?.cancel();
      _refreshAt = null;
    });
  }

  void _scheduleAvailabilityRefresh(DateTime? boundary, DateTime now) {
    if (_refreshAt == boundary) return;
    _availabilityTimer?.cancel();
    _refreshAt = boundary;
    _availabilityTimer = boundary == null
        ? null
        : Timer(boundary.difference(now), _refreshAvailability);
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return ScaffoldMessenger(
      key: _messenger,
      child: Scaffold(
        appBar: AppBar(
          leading: const BackButton(),
          title: const Text('Event Detail'),
        ),
        floatingActionButton: const CreateEventButton(),
        backgroundColor: colors.background,
        body: StreamBuilder<EventModel?>(
          stream: _events,
          initialData: widget.event,
          builder: (context, snapshot) {
            final now = widget.now();
            final event = snapshot.hasError ? null : snapshot.data;
            DateTime? boundary;
            if (event != null) {
              if (event.startAt.isAfter(now)) {
                boundary = event.startAt;
              } else if (event.endAt.isAfter(now)) {
                boundary = event.endAt;
              }
            }
            _scheduleAvailabilityRefresh(boundary, now);
            if (snapshot.hasError) {
              return const Center(child: Text('Could not load the event.'));
            }
            if (event == null &&
                snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: SizedBox(width: 140, child: ShadProgress()),
              );
            }
            if (event == null) {
              return const Center(
                child: Text('This event is no longer available.'),
              );
            }
            return _buildDetails(event, now);
          },
        ),
        bottomNavigationBar: const CampusBottomNavBar(),
      ),
    );
  }

  Widget _buildDetails(EventModel event, DateTime now) {
    final theme = ShadTheme.of(context);
    final colors = theme.colorScheme;
    final userId = _controller.userId;
    final isOrganizer = userId == event.organizerId;
    final joined = event.participantIds.contains(userId);
    final availability = event.availabilityAt(now);
    final isUpcoming = event.startAt.isAfter(now);
    final ended = !event.endAt.isAfter(now);
    final signedIn = SignedInScope.maybeOf(context);
    final facilityPreview = widget.facility?.facilityId == event.facilityId
        ? widget.facility
        : null;
    return FutureBuilder<FacilityModel?>(
      future: facilityPreview != null
          ? null
          : _facilities.putIfAbsent(
              event.facilityId,
              () => widget.eventService.getEventFacility(event.facilityId),
            ),
      initialData: facilityPreview,
      builder: (context, snapshot) {
        final facility = snapshot.data;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 88),
          children: [
            _EventSummary(
              event: event,
              facility: facility,
              availability: availability,
            ),
            const SizedBox(height: 24),
            Text(
              'About this activity',
              style: AppTheme.headingSmall(
                context,
              ).copyWith(color: colors.foreground, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              event.description.isEmpty
                  ? 'No description has been added for this activity yet.'
                  : event.description,
              style: AppTheme.body(context).copyWith(
                color: colors.foreground.withValues(alpha: 0.75),
                height: 1.6,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Event information',
              style: AppTheme.headingSmall(
                context,
              ).copyWith(color: colors.foreground, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            _InformationTile(
              icon: Icons.calendar_month_outlined,
              title: 'Date and time',
              value: _formatDateTime(event.startAt),
            ),
            const SizedBox(height: 10),
            _InformationTile(
              icon: Icons.location_on_outlined,
              title: 'Facility',
              value:
                  facility?.name ??
                  (snapshot.connectionState == ConnectionState.waiting
                      ? 'Loading…'
                      : 'Unavailable'),
            ),
            const SizedBox(height: 10),
            FutureBuilder<String?>(
              future: _controller.displayName(event.organizerId),
              builder: (context, name) => _InformationTile(
                icon: Icons.person_outline,
                title: 'Organizer',
                value:
                    name.data ??
                    (name.connectionState == ConnectionState.waiting
                        ? 'Loading…'
                        : 'Unavailable'),
              ),
            ),
            const SizedBox(height: 10),
            _InformationTile(
              icon: Icons.timer_outlined,
              title: 'Duration',
              value: _formatDuration(event.eventDuration),
            ),
            const SizedBox(height: 10),
            _InformationTile(
              icon: Icons.groups_outlined,
              title: 'Group size',
              value:
                  '${event.participantCount}/${event.maxParticipants} joined',
            ),
            const SizedBox(height: 10),
            _InformationTile(
              icon: Icons.check_circle_outline_rounded,
              title: 'Availability',
              value: availability.label,
            ),
            const SizedBox(height: 20),
            if (isOrganizer) ...[
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  ShadButton.outline(
                    onPressed: !_saving && isUpcoming
                        ? () => showShadSheet<void>(
                            context: context,
                            builder: (_) => EditEventSheet(
                              event: event,
                              onSave: (start, description) =>
                                  _controller.edit(event, start, description),
                            ),
                          )
                        : null,
                    child: const Text('Edit details'),
                  ),
                  if (signedIn != null &&
                      event.status == EventStatus.open &&
                      isUpcoming)
                    ShadButton(
                      onPressed: _saving
                          ? null
                          : () => showShadSheet<void>(
                              context: context,
                              builder: (_) => InviteFriendsSheet(event: event),
                            ),
                      child: const Text('Invite friends'),
                    ),
                  TextButton(
                    onPressed: _saving ? null : _deleteEvent,
                    child: Text(
                      'Delete event',
                      style: TextStyle(color: colors.destructive),
                    ),
                  ),
                ],
              ),
              if (event.participantIds.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('Participants', style: AppTheme.headingSmall(context)),
                for (final id in event.participantIds) _participantRow(id),
              ],
            ] else if (joined && !ended)
              ShadButton.outline(
                onPressed: _saving ? null : () => _leaveEvent(event),
                child: const Text('Leave event'),
              )
            else if (!joined && availability == EventAvailability.open)
              ShadButton(
                width: double.infinity,
                onPressed: !_saving && userId != null
                    ? () => _joinEvent(event)
                    : null,
                child: const Text('Join event'),
              )
            else if (!joined)
              _JoinAvailability(
                availability: availability,
                startAt: event.startAt,
              ),
            if (signedIn != null &&
                !joined &&
                !_declinedInvite &&
                widget.invitation?.pendingInvite == true)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: ShadButton.destructive(
                  width: double.infinity,
                  backgroundColor:
                      theme.ghostButtonTheme.backgroundColor ??
                      Colors.transparent,
                  foregroundColor: colors.destructive,
                  hoverBackgroundColor:
                      theme.ghostButtonTheme.hoverBackgroundColor,
                  hoverForegroundColor:
                      theme.ghostButtonTheme.hoverForegroundColor,
                  pressedBackgroundColor:
                      theme.ghostButtonTheme.pressedBackgroundColor,
                  pressedForegroundColor:
                      theme.ghostButtonTheme.pressedForegroundColor,
                  decoration: ShadDecoration(
                    border: ShadBorder(
                      radius:
                          theme.primaryButtonTheme.decoration?.border?.radius ??
                          theme.radius,
                    ),
                  ),
                  onPressed: _saving
                      ? null
                      : () async {
                          final success = await _runAction(
                            () => signedIn.invites.decline(
                              event.eventId,
                              signedIn.userId,
                            ),
                          );
                          if (mounted && success) {
                            setState(() => _declinedInvite = true);
                          }
                        },
                  child: const Text('Decline invitation'),
                ),
              ),
            if (_declinedInvite) const Text('Invitation declined.'),
            if (signedIn != null &&
                ended &&
                (joined || isOrganizer) &&
                event.status != EventStatus.cancelled)
              MeetupConnections(event: event),
            if (_saving) const Center(child: CircularProgressIndicator()),
          ],
        );
      },
    );
  }

  Future<void> _joinEvent(EventModel event) async {
    if (event.availabilityAt(widget.now()) != EventAvailability.open) {
      _refreshAvailability();
      return;
    }
    await _runAction(_controller.join);
  }

  Future<void> _leaveEvent(EventModel event) async {
    final availability = event.availabilityAt(widget.now());
    final canOfferSpot =
        availability == EventAvailability.open ||
        availability == EventAvailability.full;
    if (await _confirm(
      'Leave event?',
      canOfferSpot
          ? 'Your spot will become available to someone else.'
          : 'You’ll be removed from the participant list.',
      'Leave',
    )) {
      await _runAction(_controller.leave);
    }
  }

  Widget _participantRow(String id) {
    return FutureBuilder<String?>(
      key: ValueKey(id),
      future: _controller.displayName(id),
      builder: (context, snapshot) {
        final name = snapshot.data ?? 'Participant';
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(name),
          trailing: TextButton(
            onPressed: _saving
                ? null
                : () async {
                    if (await _confirm(
                      'Remove participant?',
                      'Remove $name from this event?',
                      'Remove',
                    )) {
                      await _runAction(() => _controller.removeParticipant(id));
                    }
                  },
            child: const Text('Remove'),
          ),
        );
      },
    );
  }

  Future<void> _deleteEvent() async {
    if (await _confirm(
      'Delete event?',
      'This also removes everyone’s registration.',
      'Delete',
    )) {
      final deleted = await _runAction(_controller.delete);
      if (mounted && deleted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop();
      }
    }
  }

  Future<bool> _confirm(String title, String message, String action) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(action),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<bool> _runAction(Future<void> Function() action) async {
    if (!mounted || _saving) return false;
    setState(() => _saving = true);
    try {
      await action();
      return true;
    } catch (error) {
      if (mounted) {
        final message = error is StateError
            ? error.message
            : 'Could not update the event. Try again.';
        _messenger.currentState?.showSnackBar(SnackBar(content: Text(message)));
      }
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _formatDateTime(DateTime date) {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} '
        '${date.day}, ${date.year} · $hour:$minute $period';
  }

  String _formatDuration(int minutes) {
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;

    if (hours == 0) return '$remainingMinutes minutes';
    if (remainingMinutes == 0) return '$hours ${hours == 1 ? 'hour' : 'hours'}';

    return '$hours ${hours == 1 ? 'hour' : 'hours'} '
        '$remainingMinutes min';
  }
}

extension on EventAvailability {
  String get label => switch (this) {
    EventAvailability.open => 'Open',
    EventAvailability.full => 'Full',
    EventAvailability.inProgress => 'In progress',
    EventAvailability.ended => 'Ended',
    EventAvailability.cancelled => 'Cancelled',
  };
}

class _JoinAvailability extends StatelessWidget {
  const _JoinAvailability({required this.availability, required this.startAt});

  final EventAvailability availability;
  final DateTime startAt;

  @override
  Widget build(BuildContext context) {
    final message = switch (availability) {
      EventAvailability.inProgress =>
        'Joining closed. This event started at ${_startTime(context)}.',
      EventAvailability.open => 'Open',
      _ => 'Event ${availability.label.toLowerCase()}',
    };
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: AppTheme.body(context)
              .copyWith(color: ShadTheme.of(context).colorScheme.foreground),
        ),
      ),
    );
  }

  String _startTime(BuildContext context) =>
      MaterialLocalizations.of(context).formatTimeOfDay(
        TimeOfDay.fromDateTime(startAt),
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      );
}

class _EventSummary extends StatelessWidget {
  const _EventSummary({
    required this.event,
    required this.facility,
    required this.availability,
  });

  final EventModel event;
  final FacilityModel? facility;
  final EventAvailability availability;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          const Positioned.fill(child: ColoredBox(color: Color(0xFF34343A))),
          if (facility case final venue?)
            Positioned.fill(
              child: FacilityImage(
                facility: venue,
                height: double.infinity,
                placeholder: const SizedBox.expand(),
              ),
            ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x11000000),
                    Color(0xB3000000),
                    Color(0xF0000000),
                  ],
                  stops: [0, 0.55, 1],
                ),
              ),
            ),
          ),
          Container(
            constraints: const BoxConstraints(minHeight: 240),
            alignment: Alignment.bottomLeft,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EventTypeBadge(type: event.eventType, inverse: true),
                const SizedBox(height: 16),
                Text(
                  event.title,
                  style: AppTheme.headingMedium(
                    context,
                  ).copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.event_available_outlined,
                      size: 17,
                      color: Colors.white70,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        '${event.startAt.day}/${event.startAt.month}/${event.startAt.year}'
                        ' · ${_formatTime(event.startAt)}',
                        style: AppTheme.body(context)
                            .copyWith(color: Colors.white70),
                      ),
                    ),
                    Icon(
                      Icons.circle,
                      size: 8,
                      color: availability == EventAvailability.open
                          ? Colors.greenAccent
                          : Colors.white70,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      availability.label,
                      style: AppTheme.caption(context).copyWith(
                        color: Colors.white70,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }
}

class _InformationTile extends StatelessWidget {
  const _InformationTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.caption(
                    context,
                  ).copyWith(color: colors.foreground.withValues(alpha: 0.6)),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: AppTheme.body(context).copyWith(
                    color: colors.foreground,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
