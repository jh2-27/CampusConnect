import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/routing/signed_in_scope.dart';
import '../models/friend_connections.dart';

class FriendAction extends StatefulWidget {
  const FriendAction({
    super.key,
    required this.studentId,
    required this.connections,
  });
  final String studentId;
  final FriendConnections connections;

  @override
  State<FriendAction> createState() => _FriendActionState();
}

class _FriendActionState extends State<FriendAction> {
  bool _saving = false;
  String? _error;

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await action();
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = error is StateError
              ? error.message
              : 'Could not update the request. Try again.';
        });
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = SignedInScope.of(context);
    final uid = widget.studentId;
    final connections = widget.connections;
    if (uid == state.userId) return const Text('Your profile');
    if (connections.friendshipWith(uid) != null) {
      return const ShadBadge.secondary(child: Text('Friends'));
    }
    if (connections.pendingTo(uid) != null) {
      return const ShadBadge.outline(child: Text('Request sent'));
    }
    final incoming = connections.pendingFrom(uid);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShadButton.outline(
          onPressed: _saving
              ? null
              : () => _run(
                  () => incoming == null
                      ? state.friends.send(state.userId, uid)
                      : state.friends.accept(state.userId, incoming),
                ),
          child: Text(
            _saving
                ? 'Saving…'
                : incoming == null
                ? 'Add friend'
                : 'Accept request',
          ),
        ),
        if (_error != null)
          Text(
            _error!,
            style: TextStyle(
              color: ShadTheme.of(context).colorScheme.destructive,
            ),
          ),
      ],
    );
  }
}
