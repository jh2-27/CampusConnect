import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/routing/signed_in_scope.dart';
import '../../../friends/models/friend_connections.dart';
import '../../../friends/models/student_profile.dart';
import '../../../friends/ui/friend_action.dart';
import '../../../friends/ui/student_row.dart';
import '../../models/event_model.dart';

class MeetupConnections extends StatefulWidget {
  const MeetupConnections({super.key, required this.event});
  final EventModel event;

  @override
  State<MeetupConnections> createState() => _MeetupConnectionsState();
}

class _MeetupConnectionsState extends State<MeetupConnections> {
  Stream<({Set<String> students, FriendConnections connections})>? _stream;
  final _profiles = <String, Future<StudentProfile?>>{};
  bool _saving = false;
  bool _failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = SignedInScope.of(context);
    _stream ??= Rx.combineLatest2(
      state.friends.watchMeetupStudents(widget.event.eventId),
      state.connections,
      (students, connections) => (students: students, connections: connections),
    );
  }

  Future<void> _setVisible(bool visible) async {
    final state = SignedInScope.of(context);
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await state.friends.setMeetupVisibility(
        widget.event.eventId,
        state.userId,
        visible,
      );
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = SignedInScope.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: ShadCard(
        title: const Text('Connect after the meetup'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Let other students from this meetup find your profile.',
            ),
            const SizedBox(height: 8),
            StreamBuilder(
              stream: _stream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Text('Could not load meetup connections.');
                }
                final data = snapshot.data;
                if (data == null) return const ShadProgress();
                final event = widget.event;
                final organizer = event.organizerId == state.userId;
                final ids = <String>{
                  if (organizer) ...event.participantIds else event.organizerId,
                  ...data.students.where(event.participantIds.contains),
                }..remove(state.userId);
                final discoverable = data.students.contains(state.userId);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShadButton.outline(
                      onPressed: _saving || organizer
                          ? null
                          : () => _setVisible(!discoverable),
                      child: Text(
                        organizer
                            ? 'Visible as organizer'
                            : discoverable
                            ? 'Hide my profile for this meetup'
                            : 'Let students find me',
                      ),
                    ),
                    if (_failed)
                      const Text('Could not change visibility. Try again.'),
                    const SizedBox(height: 8),
                    for (final id in ids)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: FutureBuilder<StudentProfile?>(
                          future: _profiles.putIfAbsent(
                            id,
                            () => state.friends.getStudent(id),
                          ),
                          builder: (context, profile) => StudentRow(
                            student: profile.data,
                            trailing: profile.data == null
                                ? null
                                : FriendAction(
                                    key: ValueKey(id),
                                    studentId: id,
                                    connections: data.connections,
                                  ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
