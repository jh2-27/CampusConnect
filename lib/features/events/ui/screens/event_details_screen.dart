import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/constants/event_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/navigation/campus_app_bar.dart';
import '../../../../core/widgets/navigation/campus_bottom_nav_bar.dart';
import '../../models/event_model.dart';
import '../widgets/event_card.dart';

const Color _primaryGreen = Color(0xFF008348);

class EventDetailsScreen extends StatelessWidget {
  const EventDetailsScreen({super.key, required this.event});

  final EventModel event;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.background,
      body: CustomScrollView(
        slivers: [
          const CampusAppBar(),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('All activities'),
                  ),
                ),
                const SizedBox(height: 8),
                _EventSummary(event: event),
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
              ]),
            ),
          ),
        ],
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
  const _EventSummary({required this.event});

  final EventModel event;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _primaryGreen,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EventTypeBadge(type: event.eventType, inverse: true),
          const SizedBox(height: 16),
          Text(
            event.title,
            style: AppTheme.headingMedium(context)
                .copyWith(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.event_available_outlined,
                size: 17,
                color: Colors.white,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  '${event.startAt.day}/${event.startAt.month}/${event.startAt.year}'
                  ' · ${_formatTime(event.startAt)}',
                  style: AppTheme.body(context)
                      .copyWith(color: Colors.white.withValues(alpha: 0.9)),
                ),
              ),
              Icon(
                Icons.circle,
                size: 8,
                color: event.status == EventStatus.open
                    ? Colors.white
                    : colors.foreground.withValues(alpha: 0.6),
              ),
              const SizedBox(width: 6),
              Text(
                event.status.value,
                style: AppTheme.caption(context).copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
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

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.muted,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: _primaryGreen),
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
