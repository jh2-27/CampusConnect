import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/widgets/navigation/campus_bottom_nav_bar.dart';
import '../../../auth/services/auth_service.dart';
import '../../../events/models/event_model.dart';
import '../../../events/services/event_service.dart';
import '../../../events/ui/screens/event_details_screen.dart';
import '../../../events/ui/widgets/event_card.dart';
import '../../models/facility_model.dart';

class FacilityEventsScreen extends StatefulWidget {
  const FacilityEventsScreen({
    super.key,
    required this.facility,
    required this.authService,
    required this.eventService,
  });

  final FacilityModel facility;
  final AuthService authService;
  final EventService eventService;

  @override
  State<FacilityEventsScreen> createState() => _FacilityEventsScreenState();
}

class _FacilityEventsScreenState extends State<FacilityEventsScreen> {
  late Stream<List<EventModel>> _events = _watchEvents();

  Stream<List<EventModel>> _watchEvents() {
    final facilityId = widget.facility.facilityId;
    return widget.eventService.watchDiscoverableEvents().map(
      (events) =>
          events.where((event) => event.facilityId == facilityId).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Events at ${widget.facility.name}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      backgroundColor: theme.colorScheme.background,
      bottomNavigationBar: const CampusBottomNavBar(),
      body: StreamBuilder<List<EventModel>>(
        key: ObjectKey(_events),
        stream: _events,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not load events.'),
                  const SizedBox(height: 8),
                  ShadButton.outline(
                    onPressed: () => setState(() => _events = _watchEvents()),
                    child: const Text('Try again'),
                  ),
                ],
              ),
            );
          }
          final events = snapshot.data;
          if (events == null) {
            return const Center(
              child: SizedBox(width: 140, child: ShadProgress()),
            );
          }
          if (events.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Text(
                  'No events to explore at this facility.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.p,
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: events.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final event = events[index];
              return EventCard(
                event: event,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => EventDetailsScreen(
                      event: event,
                      facility: widget.facility,
                      eventService: widget.eventService,
                      authService: widget.authService,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
