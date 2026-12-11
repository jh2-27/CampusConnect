import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/constants/friend_constants.dart';
import '../../../../core/routing/signed_in_scope.dart';
import '../../../../core/widgets/navigation/campus_app_bar.dart';
import '../../../auth/models/user_model.dart';
import '../../models/friend_connections.dart';
import '../../models/friend_requests_model.dart';
import '../../models/friendship_model.dart';
import '../../models/student_profile.dart';
import '../widgets/find_friends_sheet.dart';
import '../widgets/friend_profile_sheet.dart';
import '../student_row.dart';

class FriendsTabScreen extends StatefulWidget {
  const FriendsTabScreen({super.key});

  @override
  State<FriendsTabScreen> createState() => _FriendsTabScreenState();
}

class _FriendsTabScreenState extends State<FriendsTabScreen> {
  final _profiles = <String, Future<StudentProfile?>>{};
  final _pending = <String>{};
  String? _actionError;

  Future<void> _run(String id, Future<void> Function() action) async {
    if (_pending.contains(id)) return;
    setState(() {
      _pending.add(id);
      _actionError = null;
    });
    try {
      await action();
    } catch (error) {
      if (mounted) {
        setState(() {
          _actionError = error is StateError
              ? error.message
              : 'Could not update Friends. Try again.';
        });
      }
    } finally {
      if (mounted) setState(() => _pending.remove(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = SignedInScope.of(context);
    final profile = SignedInScope.profileOf(context);
    return CustomScrollView(
      slivers: [
        const CampusAppBar(),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList.list(
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  Text('Friends', style: ShadTheme.of(context).textTheme.h2),
                  ShadButton(
                    onPressed: () => showFindFriendsSheet(context),
                    child: const Text('Find friends'),
                  ),
                ],
              ),
              ValueListenableBuilder(
                valueListenable: state.profileError,
                builder: (context, error, _) => error == null
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: ShadCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(error),
                              const SizedBox(height: 8),
                              ShadButton.outline(
                                onPressed: () => showShadSheet<void>(
                                  context: context,
                                  builder: (_) =>
                                      _ChooseUsernameSheet(profile: profile),
                                ),
                                child: const Text('Set discoverable username'),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
              if (_actionError != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: ShadAlert(
                    title: const Text('Could not complete the action'),
                    description: Text(_actionError!),
                  ),
                ),
              const SizedBox(height: 12),
              StreamBuilder<FriendConnections>(
                stream: state.connections,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Text(
                      'Could not load friends. Check your connection and reopen this screen.',
                    );
                  }
                  final data = snapshot.data;
                  if (data == null) return const ShadProgress();
                  return ValueListenableBuilder(
                    valueListenable: state.friendsSection,
                    builder: (context, section, _) => ShadTabs<FriendsSection>(
                      value: section,
                      scrollable: true,
                      physics: ScrollPhysics.alwaysScrollable(),
                      decoration: ShadDecoration(color: Color.fromARGB(0, 0, 0, 0)),
                      onChanged: (section) =>
                          state.friendsSection.value = section,
                      tabs: [
                        ShadTab(
                          foregroundColor: ShadTheme.of(context).colorScheme.mutedForeground,
                          selectedBackgroundColor: ShadTheme.of(context).colorScheme.secondary,
                          value: FriendsSection.friends,
                          content: Column(
                            children: [
                              if (data.friends.isEmpty)
                                const Text(
                                  'Your accepted friends will appear here.',
                                ),
                              for (final friend in data.friends)
                                _friend(state, friend),
                            ],
                          ),
                          child: const Text('My friends'),
                        ),
                        ShadTab(
                          foregroundColor: ShadTheme.of(context).colorScheme.mutedForeground,
                          selectedBackgroundColor: ShadTheme.of(context).colorScheme.secondary,
                          value: FriendsSection.requests,
                          content: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _requests(state, data.incoming, incoming: true),
                              const SizedBox(height: 16),
                              _requests(state, data.sent, incoming: false),
                            ],
                          ),
                          child: const Text('Requests'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _card(
    SignedInState state,
    String uid,
    Widget actions, {
    Key? key,
    VoidCallback? onTap,
  }) => Padding(
    key: key,
    padding: const EdgeInsets.only(bottom: 8),
    child: ShadCard(
      padding: onTap == null ? null : EdgeInsets.zero,
      child: FutureBuilder<StudentProfile?>(
        future: _profiles.putIfAbsent(uid, () => state.friends.getStudent(uid)),
        builder: (context, snapshot) {
          final row = StudentRow(student: snapshot.data, trailing: actions);
          if (onTap == null) return row;
          return Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              child: Padding(padding: const EdgeInsets.all(16), child: row),
            ),
          );
        },
      ),
    ),
  );

  Widget _friend(SignedInState state, FriendshipModel friend) {
    final uid = friend.userIds.firstWhere(
      (id) => id != state.userId,
      orElse: () => state.userId,
    );
    return _card(
      state,
      uid,
      ShadButton.outline(
        onPressed: _pending.contains(friend.friendshipId)
            ? null
            : () async {
                final confirmed = await showShadDialog<bool>(
                  context: context,
                  builder: (context) {
                    final theme = ShadTheme.of(context);
                    final ghost = theme.ghostButtonTheme;
                    return ShadDialog(
                      title: const Text('Remove friend?'),
                      description: const Text(
                        'You can send a new friend request later.',
                      ),
                      actions: [
                        ShadButton.outline(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('Cancel'),
                        ),
                        ShadButton.destructive(
                          backgroundColor:
                              ghost.backgroundColor ?? Colors.transparent,
                          foregroundColor: theme.colorScheme.destructive,
                          hoverBackgroundColor: ghost.hoverBackgroundColor,
                          hoverForegroundColor: ghost.hoverForegroundColor,
                          pressedBackgroundColor: ghost.pressedBackgroundColor,
                          pressedForegroundColor: ghost.pressedForegroundColor,
                          onPressed: () => Navigator.of(context).pop(true),
                          child: const Text('Remove'),
                        ),
                      ],
                    );
                  },
                );
                if (mounted && confirmed == true) {
                  await _run(
                    friend.friendshipId,
                    () => state.friends.remove(state.userId, friend),
                  );
                }
              },
        child: const Text('Remove friend'),
      ),
      key: ValueKey(friend.friendshipId),
      onTap: () {
        final student = _profiles.putIfAbsent(
          uid,
          () => state.friends.getStudent(uid),
        );
        final details = state.friends.getFriendDetails(uid);
        showShadSheet<void>(
          context: context,
          side: ShadSheetSide.bottom,
          builder: (_) =>
              FriendProfileSheet(student: student, details: details),
        );
      },
    );
  }

  Widget _requests(
    SignedInState state,
    List<FriendRequestModel> requests, {
    required bool incoming,
  }) {
    final theme = ShadTheme.of(context);
    final ghost = theme.ghostButtonTheme;
    final pending =
        requests
            .where((item) => item.status == FriendshipStatus.pending)
            .toList()
          ..sort(
            (a, b) => (b.createdAt?.millisecondsSinceEpoch ?? 0).compareTo(
              a.createdAt?.millisecondsSinceEpoch ?? 0,
            ),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          incoming ? 'Incoming' : 'Sent',
          style: ShadTheme.of(context).textTheme.h4,
        ),
        const SizedBox(height: 8),
        if (pending.isEmpty)
          Text(
            incoming ? 'No incoming requests.' : 'No pending sent requests.',
          ),
        for (final item in pending)
          _card(
            state,
            incoming ? item.senderId : item.receiverId,
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (incoming)
                  ShadButton(
                    onPressed: _pending.contains(item.requestId)
                        ? null
                        : () => _run(
                            item.requestId,
                            () => state.friends.accept(state.userId, item),
                          ),
                    child: const Text('Accept'),
                  ),
                ShadButton.outline(
                  backgroundColor: incoming
                      ? ghost.backgroundColor ?? Colors.transparent
                      : null,
                  foregroundColor: incoming
                      ? theme.colorScheme.destructive
                      : null,
                  hoverBackgroundColor: incoming
                      ? ghost.hoverBackgroundColor
                      : null,
                  hoverForegroundColor: incoming
                      ? ghost.hoverForegroundColor
                      : null,
                  pressedBackgroundColor: incoming
                      ? ghost.pressedBackgroundColor
                      : null,
                  pressedForegroundColor: incoming
                      ? ghost.pressedForegroundColor
                      : null,
                  decoration: incoming
                      ? const ShadDecoration(
                          border: ShadBorder.fromBorderSide(
                            ShadBorderSide(color: Colors.transparent),
                          ),
                        )
                      : null,
                  onPressed: _pending.contains(item.requestId)
                      ? null
                      : () => _run(
                          item.requestId,
                          () => incoming
                              ? state.friends.decline(state.userId, item)
                              : state.friends.withdraw(state.userId, item),
                        ),
                  child: Text(incoming ? 'Decline' : 'Withdraw'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ChooseUsernameSheet extends StatefulWidget {
  const _ChooseUsernameSheet({required this.profile});
  final UserModel profile;

  @override
  State<_ChooseUsernameSheet> createState() => _ChooseUsernameSheetState();
}

class _ChooseUsernameSheetState extends State<_ChooseUsernameSheet> {
  final _form = GlobalKey<ShadFormState>();
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final state = SignedInScope.of(context);
    return ShadSheet(
      title: const Text('Set discoverable username'),
      child: ShadForm(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShadInputFormField(
              id: 'username',
              initialValue: widget.profile.username,
              label: const Text('Username'),
              validator: (value) => StudentProfile.isValidUsername(value)
                  ? null
                  : 'Enter a valid username.',
            ),
            const SizedBox(height: 8),
            ValueListenableBuilder(
              valueListenable: state.profileError,
              builder: (context, value, _) => Text(value ?? ''),
            ),
            ShadButton(
              onPressed: _saving
                  ? null
                  : () async {
                      final form = _form.currentState;
                      if (form == null || !form.saveAndValidate()) return;
                      setState(() => _saving = true);
                      final saved = await state.publish(
                        widget.profile,
                        username: form.value['username'] as String,
                      );
                      if (!context.mounted) return;
                      if (saved) {
                        Navigator.of(context).pop();
                      } else {
                        setState(() => _saving = false);
                      }
                    },
              child: const Text('Save username'),
            ),
          ],
        ),
      ),
    );
  }
}
