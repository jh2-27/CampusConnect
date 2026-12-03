import 'package:group_project_repo/core/widgets/navigation/create_event_button.dart';
import 'package:group_project_repo/features/facilities/models/facility_model.dart';
import 'package:group_project_repo/features/facilities/ui/widgets/facility_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/constants/event_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/navigation/campus_bottom_nav_bar.dart';
import '../../models/event_model.dart';
import '../../services/event_service.dart';
import '../widgets/event_card.dart';

class EventDetailsScreen extends StatefulWidget {
  const EventDetailsScreen({
    super.key,
    required this.event,
    required this.eventService,
    this.facility,
  });

  final EventModel event;
  final EventService eventService;
  final FacilityModel? facility;

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  late final Future<FacilityModel?>? _facility = widget.facility == null
      ? widget.eventService.getEventFacility(widget.event.facilityId)
      : null;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final event = widget.event;

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Event Detail'),
      ),
      floatingActionButton: const CreateEventButton(),
      backgroundColor: colors.background,
      body: FutureBuilder<FacilityModel?>(
        future: _facility,
        initialData: widget.facility,
        builder: (context, snapshot) {
          final facility = snapshot.data;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 88),
            children: [
              _EventSummary(event: event, facility: facility),
              const SizedBox(height: 24),
              Text(
                'About this activity',
                style: AppTheme.headingSmall(context).copyWith(
                  color: colors.foreground,
                  fontWeight: FontWeight.w600,
                ),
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
                style: AppTheme.headingSmall(context).copyWith(
                  color: colors.foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              _InformationTile(
                icon: Icons.calendar_month_outlined,
                title: 'Date and time',
                value: _formatDateTime(event.startAt),
              ),
              if (facility != null) ...[
                const SizedBox(height: 10),
                _InformationTile(
                  icon: Icons.location_on_outlined,
                  title: 'Facility',
                  value: facility.name,
                ),
              ],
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
                value: 'Up to ${event.maxParticipants} participants',
              ),
              const SizedBox(height: 10),
              _InformationTile(
                icon: Icons.check_circle_outline_rounded,
                title: 'Availability',
                value: _statusLabel(event.status),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: const CampusBottomNavBar(
        selectedDestination: CampusDestination.events,
      ),
    );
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

  String _statusLabel(EventStatus status) {
    return switch (status) {
      EventStatus.open => 'Open',
      EventStatus.full => 'Full',
      EventStatus.cancelled => 'Cancelled',
      EventStatus.completed => 'Completed',
    };
  }
}

class _EventSummary extends StatelessWidget {
  const _EventSummary({required this.event, required this.facility});

  final EventModel event;
  final FacilityModel? facility;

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
                      color: event.status == EventStatus.open
                          ? Colors.greenAccent
                          : Colors.white70,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      event.status.value,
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
