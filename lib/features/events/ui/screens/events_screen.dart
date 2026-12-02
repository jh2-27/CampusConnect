import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import 'package:group_project_repo/core/constants/event_constants.dart';
import 'package:group_project_repo/core/theme/app_theme.dart';
import 'package:group_project_repo/core/widgets/navigation/campus_app_bar.dart';
import 'package:group_project_repo/core/widgets/navigation/campus_bottom_nav_bar.dart';
import 'package:group_project_repo/features/profile/ui/screens/profile_screen.dart';

import '../../models/event_model.dart';
import '../data/dummy_events.dart';
import '../widgets/event_card.dart';
import '../widgets/event_category_filter.dart';
import '../widgets/event_search_bar.dart';
import '../widgets/events_section_header.dart';
import 'event_details_screen.dart';
import 'package:group_project_repo/features/events/ui/controller/events_controller.dart';

class EventsScreen extends StatefulWidget {
  final EventsController controller;
  final String? profileImageUrl;

  const EventsScreen({super.key, required this.controller, this.profileImageUrl});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'All';


  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<EventModel> get filteredEvents {
    final query = _searchController.text.trim().toLowerCase();
    final today = DateTime.now();

    return dummyEvents
        .where((event) {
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
        })
        .where((event) => event.status == EventStatus.open)
        .toList()
      ..sort((first, second) => first.startAt.compareTo(second.startAt));
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final events = filteredEvents;

    return Scaffold(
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
          SliverToBoxAdapter(
            child: _buildResultsHeading(context, events.length),
          ),
          if (events.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _buildEmptyState(context),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList.separated(
                itemCount: events.length,
                itemBuilder: (context, index) =>
                    _buildEventCard(context, events[index]),
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
              ),
            ),
        ],
      ),
      bottomNavigationBar: const CampusBottomNavBar(
        selectedDestination: CampusDestination.events,
      ),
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
            'CAMPUS LIFE',
            style: AppTheme.caption(context).copyWith(
              color: colors.foreground.withValues(alpha: 0.65),
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 5),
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
            builder: (_) => EventDetailsScreen(event: event),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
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
              'No activities found',
              style: AppTheme.headingSmall(
                context,
              ).copyWith(color: colors.foreground, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 5),
            Text(
              'Try another search or choose a different filter.',
              textAlign: TextAlign.center,
              style: AppTheme.body(context)
                  .copyWith(color: colors.foreground.withValues(alpha: 0.65)),
            ),
          ],
        ),
      ),
    );
  }
}
