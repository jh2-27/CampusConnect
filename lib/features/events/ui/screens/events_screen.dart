import 'package:firebase_core/firebase_core.dart';
import 'package:group_project_repo/core/widgets/navigation/create_event_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:group_project_repo/core/constants/event_constants.dart';
import 'package:group_project_repo/core/theme/app_theme.dart';
import 'package:group_project_repo/core/widgets/navigation/campus_app_bar.dart';
import 'package:group_project_repo/core/widgets/navigation/campus_bottom_nav_bar.dart';
import 'package:group_project_repo/features/profile/ui/screens/profile_screen.dart';

import '../../models/event_model.dart';
import '../widgets/event_card.dart';
import '../widgets/event_category_filter.dart';
import '../widgets/event_search_bar.dart';
import '../widgets/events_section_header.dart';
import 'event_details_screen.dart';

import 'package:group_project_repo/features/events/ui/controller/events_controller.dart';

class EventsScreen extends StatefulWidget {
  final EventsController controller;
  final String? profileImageUrl;

  const EventsScreen({
    super.key,
    required this.controller,
    this.profileImageUrl,
  });

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final TextEditingController _searchController = TextEditingController();
  late Stream<List<EventModel>> _events = widget.controller.watchEvents();

  String _selectedCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<EventModel> _filterEvents(List<EventModel> events) {
    final query = _searchController.text.trim().toLowerCase();
    final today = DateTime.now();

    return events.where((event) {
      final matchesSearch =
          event.title.toLowerCase().contains(query) ||
          event.description.toLowerCase().contains(query) ||
          event.eventType.value.toLowerCase().contains(query);

      final matchesCategory = switch (_selectedCategory) {
        'All' => true,
        'Study' => event.eventType == EventType.study,
        'Sports' => event.eventType == EventType.sports,
        'Social' => event.eventType == EventType.social,
        'Gaming' => event.eventType == EventType.gaming,
        'Club' => event.eventType == EventType.club,
        'Fitness' => event.eventType == EventType.fitness,
        _ => true,
      };

      final matchesToday =
          _selectedCategory != 'Today' ||
          (event.startAt.year == today.year &&
              event.startAt.month == today.month &&
              event.startAt.day == today.day);

      return matchesSearch && matchesCategory && matchesToday;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return Scaffold(
      floatingActionButton: const CreateEventButton(),
      backgroundColor: colors.background,
      body: CustomScrollView(
        slivers: [
          CampusAppBar(
            profileImageUrl: widget.profileImageUrl,
            onProfilePressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    ProfileScreen(authService: widget.controller.authService),
              ),
            ),
          ),
          SliverToBoxAdapter(child: _buildIntro(context)),
          SliverToBoxAdapter(child: _buildSearchSection(context)),
          SliverToBoxAdapter(child: _buildCategoryFilters(context)),
          StreamBuilder<List<EventModel>>(
            key: ObjectKey(_events),
            stream: _events,
            builder: _buildResults,
          ),
        ],
      ),
      bottomNavigationBar: const CampusBottomNavBar(
        selectedDestination: CampusDestination.events,
      ),
    );
  }

  Widget _buildResults(
    BuildContext context,
    AsyncSnapshot<List<EventModel>> snapshot,
  ) {
    if (snapshot.hasError) {
      final message = switch (snapshot.error) {
        FirebaseException(code: 'permission-denied') =>
          'Your account does not have permission to read events.',
        FormatException() => 'The saved events could not be read.',
        _ => 'Could not load events.',
      };
      return SliverToBoxAdapter(
        child: Column(
          children: [
            Text(message, textAlign: TextAlign.center),
            TextButton(
              onPressed: () =>
                  setState(() => _events = widget.controller.watchEvents()),
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }
    final loaded = snapshot.data;
    if (loaded == null) {
      return const SliverToBoxAdapter(
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final events = _filterEvents(loaded);
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(child: _buildResultsHeading(context, events.length)),
        if (events.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _buildEmptyState(context, hasSavedEvents: loaded.isNotEmpty),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
            sliver: SliverList.separated(
              itemCount: events.length,
              itemBuilder: (context, index) =>
                  _buildEventCard(context, events[index]),
              separatorBuilder: (context, index) => const SizedBox(height: 12),
            ),
          ),
      ],
    );
  }

  Widget _buildIntro(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Find your next activity',
            style: AppTheme.headingMedium(
              context,
            ).copyWith(color: colors.foreground, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            'Meet people and make plans around campus.',
            style: AppTheme.body(context)
                .copyWith(color: colors.foreground.withValues(alpha: 0.68)),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSection(BuildContext context) {
    return EventSearchBar(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildCategoryFilters(BuildContext context) {
    return EventCategoryFilter(
      selectedCategory: _selectedCategory,
      onCategorySelected: (category) {
        setState(() => _selectedCategory = category);
      },
    );
  }

  Widget _buildResultsHeading(BuildContext context, int count) {
    return EventsSectionHeader(count: count);
  }

  Widget _buildEventCard(BuildContext context, EventModel event) {
    return EventCard(
      event: event,
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => EventDetailsScreen(
              event: event,
              eventService: widget.controller.eventService,
              authService: widget.controller.authService,
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(
    BuildContext context, {
    required bool hasSavedEvents,
  }) {
    final colors = ShadTheme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.event_busy_outlined,
              size: 42,
              color: colors.foreground.withValues(alpha: 0.45),
            ),
            const SizedBox(height: 12),
            Text(
              hasSavedEvents
                  ? 'No activities found'
                  : 'No events to explore yet',
              style: AppTheme.headingSmall(
                context,
              ).copyWith(color: colors.foreground, fontWeight: FontWeight.w600),
            ),
            if (hasSavedEvents) ...[
              const SizedBox(height: 5),
              Text(
                'Try another search or choose a different filter.',
                textAlign: TextAlign.center,
                style: AppTheme.body(context)
                    .copyWith(color: colors.foreground.withValues(alpha: 0.65)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
