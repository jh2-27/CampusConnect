import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show IconButton, SliverAppBar;
import 'package:shadcn_ui/shadcn_ui.dart';

/// Top navigation bar. Place this in a CustomScrollView's slivers.
class CampusAppBar extends StatelessWidget {
  const CampusAppBar({
    super.key,
    this.logo,
    this.profileImageUrl,
    this.onProfilePressed,
  });

  /// Overrides the default SVG logo when provided.
  final Widget? logo;
  final String? profileImageUrl;
  final VoidCallback? onProfilePressed;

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
      title: Padding(
        padding: const EdgeInsets.fromLTRB(8.0, 0, 8.0, 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child:
                  logo ??
                  SvgPicture.asset(
                    'assets/images/cropped-campusconnect-transparentbg.svg',
                    height: 45,
                    colorFilter: ColorFilter.mode(
                      theme.brightness == Brightness.dark
                          ? const Color(0xFFFFFFFF)
                          : const Color(0xFF000000),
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
            const SizedBox(width: 16),
            IconButton(
              tooltip: 'Profile',
              onPressed: onProfilePressed,
              icon: profileImageUrl == null || profileImageUrl!.isEmpty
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
      ),
    );
  }
}
