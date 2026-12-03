import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:group_project_repo/core/constants/event_constants.dart';
import 'package:group_project_repo/core/theme/app_theme.dart';

import '../../models/event_model.dart';

class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.event, required this.onTap});

  final EventModel event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return Material(
      color: colors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.foreground.withValues(alpha: 0.12)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  EventTypeBadge(type: event.eventType),
                  const Spacer(),
                  Icon(
                    Icons.event_available_outlined,
                    size: 16,
                    color: colors.foreground.withValues(alpha: 0.65),
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      _formatDate(event.startAt),
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.caption(context).copyWith(
                        color: colors.foreground.withValues(alpha: 0.68),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                event.title,
                style: AppTheme.headingSmall(context).copyWith(
                  color: colors.foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (event.description.isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(
                  event.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body(
                    context,
                  ).copyWith(color: colors.foreground.withValues(alpha: 0.65)),
                ),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  _EventCardDetail(
                    icon: Icons.schedule_rounded,
                    label: _formatTime(event.startAt),
                  ),
                  _EventCardDetail(
                    icon: Icons.people_outline_rounded,
                    label: event.status == EventStatus.full
                        ? 'Event full'
                        : 'Up to ${event.maxParticipants} people',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '${weekdays[date.weekday - 1]} · $hour:$minute $period';
  }

  String _formatTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }
}

class EventTypeBadge extends StatelessWidget {
  const EventTypeBadge({super.key, required this.type, this.inverse = false});

  final EventType type;
  final bool inverse;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: inverse
            ? Colors.white.withValues(alpha: 0.16)
            : colors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _label,
        style: AppTheme.caption(context).copyWith(
          color: inverse ? Colors.white : colors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String get _label {
    return switch (type) {
      EventType.fitness => 'Fitness',
      EventType.gaming => 'Gaming',
      EventType.sports => 'Sports',
      EventType.study => 'Study',
      EventType.social => 'Social',
      EventType.club => 'Club',
    };
  }
}

class _EventCardDetail extends StatelessWidget {
  const _EventCardDetail({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: colors.foreground.withValues(alpha: 0.6)),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTheme.caption(context)
              .copyWith(color: colors.foreground.withValues(alpha: 0.7)),
        ),
      ],
    );
  }
}
