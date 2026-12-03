import 'package:group_project_repo/core/widgets/navigation/create_event_button.dart';
import 'package:group_project_repo/core/theme/app_theme.dart';
import 'package:group_project_repo/core/widgets/navigation/campus_app_bar.dart';
import 'package:group_project_repo/core/widgets/navigation/campus_bottom_nav_bar.dart';
import 'package:group_project_repo/features/events/models/event_model.dart';
import 'package:group_project_repo/features/events/ui/screens/event_details_screen.dart';
import 'package:group_project_repo/features/events/ui/widgets/event_card.dart';
import 'package:group_project_repo/features/home/ui/controller/home_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class HomeScreen extends StatefulWidget {
  final HomeController controller;

  const HomeScreen({super.key, required this.controller});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _previewCount = 3;
  late Stream<List<EventModel>> _events;
  final _locations = <String, Future<String?>>{};
  bool _showAll = false;
  bool _joined = false;

  Stream<List<EventModel>> _watchEvents() => _joined
      ? widget.controller.watchJoinedEvents()
      : widget.controller.watchMyEvents();

  @override
  void initState() {
    super.initState();
    _events = _watchEvents();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller.userId != widget.controller.userId ||
        oldWidget.controller.eventService != widget.controller.eventService) {
      _locations.clear();
      _showAll = false;
      _events = _watchEvents();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ShadTheme.of(context).colorScheme;

    return Scaffold(
      floatingActionButton: const CreateEventButton(),
      body: CustomScrollView(
        slivers: [
          const CampusAppBar(),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 88),
            sliver: SliverList.list(
              children: [
                Text('My Events', style: AppTheme.headingLarge(context)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _eventFilter(false, 'Organized'),
                    _eventFilter(true, 'Joined'),
                  ],
                ),
                const SizedBox(height: 12),
                StreamBuilder<List<EventModel>>(
                  key: ObjectKey(_events),
                  stream: _events,
                  builder: _buildMyEvents,
                ),
                const SizedBox(height: 24),
                Divider(color: colorScheme.border),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: ShadButton(
                    onPressed: () => CampusBottomNavBar.select(
                      context,
                      CampusDestination.events,
                    ),
                    child: const Text('Explore Events'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _eventFilter(bool joined, String label) {
    if (_joined == joined) return ShadButton.secondary(child: Text(label));
    return ShadButton.outline(
      onPressed: () => setState(() {
        _joined = joined;
        _showAll = false;
        _events = _watchEvents();
      }),
      child: Text(label),
    );
  }

  Widget _buildMyEvents(
    BuildContext context,
    AsyncSnapshot<List<EventModel>> snapshot,
  ) {
    if (snapshot.hasError) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Couldn’t load your events.'),
          TextButton(
            onPressed: () => setState(() {
              _events = _watchEvents();
            }),
            child: const Text('Try again'),
          ),
        ],
      );
    }

    final events = snapshot.data;
    if (events == null) {
      return const Align(
        alignment: Alignment.centerLeft,
        child: SizedBox(width: 120, child: ShadProgress()),
      );
    }
    if (events.isEmpty) {
      final colors = ShadTheme.of(context).colorScheme;
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colors.muted,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          'You haven’t posted any events yet.',
          style: AppTheme.body(context).copyWith(color: colors.mutedForeground),
        ),
      );
    }

    final now = DateTime.now();
    final chronological = [...events]
      ..sort((first, second) => first.startAt.compareTo(second.startAt));
    final ordered = [
      ...chronological.where((event) => !event.startAt.isBefore(now)),
      ...chronological.reversed.where((event) => event.startAt.isBefore(now)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final event in _showAll ? ordered : ordered.take(_previewCount))
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildEvent(context, event),
          ),
        if (events.length > _previewCount)
          TextButton(
            onPressed: () => setState(() => _showAll = !_showAll),
            child: Text(_showAll ? 'Show fewer' : 'View all'),
          ),
      ],
    );
  }

  Widget _buildEvent(BuildContext context, EventModel event) {
    final colors = ShadTheme.of(context).colorScheme;
    final localizations = MaterialLocalizations.of(context);
    final start = event.startAt.toLocal();
    final date = localizations.formatShortDate(start);
    final time = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(start),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    final metadataStyle = AppTheme.caption(context)
        .copyWith(color: colors.mutedForeground);

    return Material(
      color: colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => EventDetailsScreen(
              event: event,
              eventService: widget.controller.eventService,
              authService: widget.controller.authService,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(child: EventTypeBadge(type: event.eventType)),
                  Icon(Icons.chevron_right, color: colors.mutedForeground),
                ],
              ),
              const SizedBox(height: 12),
              Text(event.title, style: AppTheme.headingSmall(context)),
              const SizedBox(height: 8),
              Text('$date · $time', style: metadataStyle),
              FutureBuilder<String?>(
                key: ValueKey(event.facilityId),
                future: _locations.putIfAbsent(
                  event.facilityId,
                  () => widget.controller.eventService.getEventLocation(
                    event.facilityId,
                  ),
                ),
                builder: (context, snapshot) {
                  final location = snapshot.data;
                  if (location == null) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(location, style: metadataStyle),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
