import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show SliverAppBar;
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../features/friends/ui/widgets/find_friends_sheet.dart';
import '../../routing/app_routes.dart';
import '../../routing/signed_in_scope.dart';

enum _AccountAction { profile, settings, signOut }

/// Shared header for the signed-in tabs.
class CampusAppBar extends StatelessWidget {
  const CampusAppBar({super.key});

  static const _actionWidth = 64.0;

  Future<void> _openAccountMenu(BuildContext context) async {
    final action = await showShadSheet<_AccountAction>(
      context: context,
      side: ShadSheetSide.left,
      barrierLabel: 'Close account menu',
      builder: (context) {
        final profile = SignedInScope.profileOf(context);
        final theme = ShadTheme.of(context);
        final displayName = profile.displayName.trim();
        final firstName = displayName.isEmpty
            ? profile.username
            : displayName.split(RegExp(r'\s+')).first;
        final username = profile.username.replaceFirst(RegExp(r'^@+'), '');
        return ShadSheet(
          constraints: BoxConstraints.tightFor(
            width: math.min(280.0, MediaQuery.sizeOf(context).width * .85),
          ),
          scrollable: false,
          child: LayoutBuilder(
            builder: (context, constraints) => SizedBox(
              height: constraints.maxHeight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ListView(
                      primary: false,
                      padding: EdgeInsets.zero,
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 28),
                          child: Row(
                            children: [
                              _avatar(profile.photoUrl, 40),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      firstName,
                                      style: theme.textTheme.h4,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      '@$username',
                                      style: theme.textTheme.muted,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        ShadButton.ghost(
                          mainAxisAlignment: MainAxisAlignment.start,
                          leading: const Icon(LucideIcons.userRound),
                          onPressed: () =>
                              Navigator.of(context).pop(_AccountAction.profile),
                          child: const Text('Profile'),
                        ),
                        ShadButton.ghost(
                          mainAxisAlignment: MainAxisAlignment.start,
                          leading: const Icon(LucideIcons.settings),
                          onPressed: () =>
                              Navigator.of(context)
                                  .pop(_AccountAction.settings),
                          child: const Text('Settings'),
                        ),
                      ],
                    ),
                  ),
                  ShadButton.ghost(
                    mainAxisAlignment: MainAxisAlignment.start,
                    foregroundColor: theme.colorScheme.destructive,
                    leading: const Icon(LucideIcons.logOut),
                    onPressed: () =>
                        Navigator.of(context).pop(_AccountAction.signOut),
                    child: const Text('Sign out'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _AccountAction.profile:
        await Navigator.of(context).pushNamed<void>(AppRoutes.profile);
      case _AccountAction.settings:
        await Navigator.of(context).pushNamed<void>(AppRoutes.settings);
      case _AccountAction.signOut:
        await SignedInScope.signOut(context);
    }
  }

  Widget _avatar(String? photoUrl, double size) => ShadAvatar(
    photoUrl == null || photoUrl.isEmpty ? null : photoUrl,
    size: Size.square(size),
    placeholder: const Icon(LucideIcons.userRound, size: 24),
  );

  @override
  Widget build(BuildContext context) {
    final photoUrl = SignedInScope.profileOf(context).photoUrl;
    final theme = ShadTheme.of(context);
    return SliverAppBar(
      floating: true,
      snap: true,
      automaticallyImplyLeading: false,
      centerTitle: true,
      titleSpacing: 0,
      toolbarHeight: 56,
      leadingWidth: _actionWidth,
      backgroundColor: theme.colorScheme.background,
      foregroundColor: theme.colorScheme.foreground,
      leading: Center(
        child: ShadTooltip(
          builder: (_) => const Text('Open account menu'),
          child: Semantics(
            label: 'Open account menu',
            child: ShadIconButton.ghost(
              onPressed: () => _openAccountMenu(context),
              icon: _avatar(photoUrl, 32),
            ),
          ),
        ),
      ),
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: SvgPicture.asset(
          'assets/images/cropped-campusconnect-transparentbg.svg',
          height: 45,
          fit: BoxFit.contain,
          colorFilter: ColorFilter.mode(
            theme.colorScheme.foreground,
            BlendMode.srcIn,
          ),
          semanticsLabel: 'CampusConnect',
          errorBuilder: (context, error, stackTrace) => Text(
            'CampusConnect',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.h4,
          ),
        ),
      ),
      actions: [
        SizedBox(
          width: _actionWidth,
          child: Center(
            child: ShadTooltip(
              builder: (_) => const Text('Add friend'),
              child: Semantics(
                label: 'Add friend',
                child: ShadIconButton.ghost(
                  icon: const Icon(LucideIcons.userRoundPlus, size: 24),
                  onPressed: () => showFindFriendsSheet(context),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
