import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show SliverAppBar;
import 'package:shadcn_ui/shadcn_ui.dart';

/// Top navigation bar. Place this in a CustomScrollView's slivers.
class CampusAppBar extends StatelessWidget {
  const CampusAppBar({super.key, this.logo, this.profileImageUrl});

  /// Overrides the default SVG logo when provided.
  final Widget? logo;
  final String? profileImageUrl;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return SliverAppBar(
      floating: true,
      snap: true,
      pinned: false,
      automaticallyImplyLeading: false,
      toolbarHeight: 56,
      titleSpacing: 16,
      backgroundColor: theme.colorScheme.background,
      foregroundColor: theme.colorScheme.foreground,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child:
                logo ??
                SvgPicture.asset(
                  'assets/images/campusconnect-logo.svg',
                  height: 32,
                  semanticsLabel: 'CampusConnect',
                  errorBuilder: (context, error, stackTrace) => Text(
                    'CampusConnect',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.h4,
                  ),
                ),
          ),
          const SizedBox(width: 16),
          Semantics(
            label: 'Profile',
            child: profileImageUrl == null || profileImageUrl!.isEmpty
                ? Icon(
                    LucideIcons.userRound,
                    size: 24,
                    color: theme.colorScheme.foreground,
                  )
                : ShadAvatar(
                    profileImageUrl!,
                    size: const Size.square(32),
                    placeholder: Icon(
                      LucideIcons.userRound,
                      size: 24,
                      color: theme.colorScheme.foreground,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
