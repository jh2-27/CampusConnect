import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../core/routing/signed_in_scope.dart';
import '../../../core/widgets/navigation/campus_app_bar.dart';
import '../../../core/widgets/navigation/campus_bottom_nav_bar.dart';
import '../../auth/services/auth_service.dart';
import '../../events/services/event_service.dart';
import '../../events/ui/screens/event_details_screen.dart';
import '../../friends/models/student_profile.dart';
import '../models/inbox_item.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.eventService,
    required this.authService,
  });
  final EventService eventService;
  final AuthService authService;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const _pageSize = 20;
  int _limit = _pageSize;
  int _visible = _pageSize;
  SignedInState? _state;
  Stream<List<InboxItem>>? _items;
  final _senders = <String, Future<StudentProfile?>>{};
  bool _opening = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final current = SignedInScope.of(context);
    if (_state != current) {
      _state = current;
      _senders.clear();
      _items = current.watchInbox(_limit);
    }
  }

  Future<void> _open(InboxItem item) async {
    if (_opening) return;
    setState(() => _error = null);
    unawaited(_markRead(item));
    if (item.friendRequest != null) {
      _state!.friendsSection.value = FriendsSection.requests;
      CampusBottomNavBar.select(context, CampusDestination.friends);
      return;
    }
    _opening = true;
    try {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => EventDetailsScreen(
            eventId: item.eventId,
            eventService: widget.eventService,
            authService: widget.authService,
            invitation: item,
          ),
        ),
      );
    } finally {
      _opening = false;
    }
  }

  Future<void> _markRead(InboxItem item) async {
    try {
      await _state!.markInboxItemRead(item);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not mark this notification as read.');
      }
    }
  }

  String _formatDate(BuildContext context, DateTime time) {
    final local = time.toLocal();
    final strings = MaterialLocalizations.of(context);
    return '${strings.formatShortDate(local)} at ${strings.formatTimeOfDay(TimeOfDay.fromDateTime(local))}';
  }

  String _message(BuildContext context, InboxItem item) {
    if (item.friendRequest != null) return 'Open Friends to accept or decline.';
    if (item.isInvite) {
      return switch (item.status) {
        'accepted' => 'You joined this event.',
        'declined' => 'You declined this invitation.',
        _ => 'You were invited to this event.',
      };
    }
    final previous = item.previousStart;
    final updated = item.newStart;
    if (previous != null && updated != null) {
      final time =
          'Moved from ${_formatDate(context, previous)} to ${_formatDate(context, updated)}.';
      return item.descriptionChanged
          ? '$time The description also changed.'
          : time;
    }
    return 'The organizer updated the description.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const CampusAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Text(
                'Notifications',
                style: ShadTheme.of(context).textTheme.h2,
              ),
            ),
          ),
          StreamBuilder<List<InboxItem>>(stream: _items, builder: _buildInbox),
        ],
      ),
    );
  }

  Widget _buildInbox(
    BuildContext context,
    AsyncSnapshot<List<InboxItem>> snapshot,
  ) {
    final theme = ShadTheme.of(context);
    if (snapshot.hasError) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: ShadButton.outline(
            onPressed: () =>
                setState(() => _items = _state!.watchInbox(_limit)),
            child: const Text('Retry loading notifications'),
          ),
        ),
      );
    }
    final data = snapshot.data;
    if (data == null) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: SizedBox(width: 150, child: ShadProgress())),
      );
    }
    if (data.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Friend requests, event invitations, and updates will appear here.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    final visible = data.take(_visible);
    final canLoadMore =
        data.length > _visible ||
        (data.where((item) => item.isInvite).length >= _limit) ||
        (data
                .where((item) => !item.isInvite && item.friendRequest == null)
                .length >=
            _limit);
    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverList.list(
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ShadAlert(description: Text(_error!)),
            ),
          for (final item in visible)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: item.friendRequest == null ? null : () => _open(item),
                child: ShadCard(
                  key: ValueKey((
                    item.id,
                    item.isInvite,
                    item.friendRequest != null,
                  )),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          ShadBadge.secondary(
                            child: Text(
                              item.friendRequest != null
                                  ? 'Friend request'
                                  : item.isInvite
                                  ? 'Invitation'
                                  : 'Event update',
                            ),
                          ),
                          if (!item.isRead)
                            const ShadBadge.outline(child: Text('Unread')),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (item.friendRequest != null)
                        FutureBuilder<StudentProfile?>(
                          future: _senders.putIfAbsent(
                            item.senderId,
                            () => _state!.friends.getStudent(item.senderId),
                          ),
                          builder: (context, sender) => Text(
                            sender.data?.displayName ?? item.title,
                            style: theme.textTheme.h4,
                          ),
                        )
                      else
                        Text(item.title, style: theme.textTheme.h4),
                      Text(_message(context, item)),
                      if (item.createdAt != null)
                        Text(
                          _formatDate(context, item.createdAt!),
                          style: theme.textTheme.muted,
                        ),
                      const SizedBox(height: 10),
                      ShadButton.outline(
                        onPressed: () => _open(item),
                        child: Text(
                          item.friendRequest != null
                              ? 'Open request'
                              : 'Open event',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (canLoadMore)
            ShadButton.outline(
              onPressed: snapshot.connectionState == ConnectionState.waiting
                  ? null
                  : () => setState(() {
                      _visible += _pageSize;
                      if (_visible > _limit) {
                        _limit = _visible;
                        _items = _state!.watchInbox(_limit);
                      }
                    }),
              child: const Text('Load older notifications'),
            ),
        ],
      ),
    );
  }
}
