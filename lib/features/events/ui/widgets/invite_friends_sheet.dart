import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/routing/signed_in_scope.dart';
import '../../../friends/models/student_profile.dart';
import '../../models/event_model.dart';

class InviteFriendsSheet extends StatefulWidget {
  const InviteFriendsSheet({super.key, required this.event});
  final EventModel event;

  @override
  State<InviteFriendsSheet> createState() => _InviteFriendsSheetState();
}

class _InviteFriendsSheetState extends State<InviteFriendsSheet> {
  final _selected = <String>{};
  final _sent = <String>{};
  Stream<({Map<String, String> friends, Set<String> invited})>? _eligibility;
  final _profiles = <String, Future<StudentProfile?>>{};
  bool _sending = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = SignedInScope.of(context);
    _eligibility ??= Rx.combineLatest2(
      state.connections,
      state.invites.watchInvited(widget.event.eventId, state.userId),
      (connections, invited) => (
        friends: {
          for (final friendship in connections.friends)
            for (final uid in friendship.userIds)
              if (uid != state.userId) uid: friendship.friendshipId,
        },
        invited: invited,
      ),
    );
  }

  Future<void> _send(Set<String> available, Map<String, String> friends) async {
    final state = SignedInScope.of(context);
    setState(() {
      _sending = true;
      _error = null;
    });
    var failed = 0;
    String? lastError;
    for (final uid in _selected.intersection(available)) {
      try {
        await state.invites.send(
          widget.event.eventId,
          state.userId,
          uid,
          friends[uid]!,
        );
        _selected.remove(uid);
        _sent.add(uid);
      } catch (error) {
        failed++;
        if (error is StateError) lastError = error.message;
      }
      if (!mounted) return;
    }
    setState(() {
      _sending = false;
      if (failed > 0) {
        _error = lastError ?? 'Some invites could not be sent. Try again.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = SignedInScope.of(context);
    return ShadSheet(
      title: const Text('Invite friends'),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SizedBox(
          width: double.infinity,
          height: MediaQuery.sizeOf(context).height * .48,
          child: StreamBuilder(
            stream: _eligibility,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(
                  child: Text('Could not load friends and invites.'),
                );
              }
              final data = snapshot.data;
              if (data == null) return const Center(child: ShadProgress());
              if (data.friends.isEmpty) {
                return const Center(
                  child: Text('Add friends to invite them to this event.'),
                );
              }
              final joined = widget.event.participantIds.toSet();
              final available = data.friends.keys
                  .toSet()
                  .difference(joined)
                  .difference(data.invited)
                  .difference(_sent);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ListView(
                      children: [
                        for (final uid in data.friends.keys)
                          FutureBuilder<StudentProfile?>(
                            future: _profiles.putIfAbsent(
                              uid,
                              () => state.friends.getStudent(uid),
                            ),
                            builder: (context, profile) {
                              final student = profile.data;
                              final name =
                                  student?.displayName ??
                                  'CampusConnect student';
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Row(
                                  children: [
                                    ShadAvatar(
                                      student?.photoUrl ?? '',
                                      size: const Size.square(32),
                                      placeholder: const Icon(
                                        LucideIcons.userRound,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(name)),
                                    if (joined.contains(uid))
                                      const ShadBadge.outline(
                                        child: Text('Already joined'),
                                      )
                                    else if (data.invited.contains(uid) ||
                                        _sent.contains(uid))
                                      const ShadBadge.outline(
                                        child: Text('Invited'),
                                      )
                                    else
                                      Semantics(
                                        label: 'Invite $name',
                                        child: ShadCheckbox(
                                          value: _selected.contains(uid),
                                          onChanged: _sending
                                              ? null
                                              : (checked) => setState(() {
                                                  if (checked) {
                                                    _selected.add(uid);
                                                  } else {
                                                    _selected.remove(uid);
                                                  }
                                                }),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                  if (_error != null) Text(_error!),
                  const SizedBox(height: 8),
                  ShadButton(
                    onPressed:
                        _sending || _selected.intersection(available).isEmpty
                        ? null
                        : () => _send(available, data.friends),
                    child: Text(_sending ? 'Sending…' : 'Send invites'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
