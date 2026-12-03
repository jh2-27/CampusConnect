import 'package:flutter_test/flutter_test.dart';
import 'package:group_project_repo/core/constants/event_constants.dart';
import 'package:group_project_repo/features/events/models/event_model.dart';
import 'package:group_project_repo/features/events/ui/widgets/edit_event_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

void main() {
  testWidgets('event editor saves prefilled values on a narrow dark screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final start = DateTime.now().add(const Duration(days: 1));
    final event = EventModel(
      eventId: 'event',
      title: 'Badminton',
      description: 'Bring a racket',
      organizerId: 'host',
      facilityId: 'gym',
      startAt: start,
      eventType: EventType.values.first,
      maxParticipants: 4,
      status: EventStatus.open,
      eventDuration: 60,
    );
    DateTime? savedStart;
    String? savedDescription;
    await tester.pumpWidget(
      ShadApp(
        darkTheme: ShadThemeData(
          brightness: Brightness.dark,
          colorScheme: const ShadZincColorScheme.dark(),
          textTheme: ShadTextTheme(family: 'Ahem'),
        ),
        themeMode: ThemeMode.dark,
        home: Scaffold(
          body: Builder(
            builder: (context) => ShadButton(
              onPressed: () => showShadSheet<void>(
                context: context,
                builder: (_) => EditEventSheet(
                  event: event,
                  onSave: (start, description) async {
                    savedStart = start;
                    savedDescription = description;
                  },
                ),
              ),
              child: const Text('Open editor'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open editor'));
    await tester.pumpAndSettle();
    expect(find.text('Edit event details'), findsOneWidget);
    await tester.ensureVisible(find.text('Save changes'));
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(savedStart, start);
    expect(savedDescription, 'Bring a racket');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
