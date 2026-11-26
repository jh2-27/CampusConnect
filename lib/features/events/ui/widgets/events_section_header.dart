import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_theme.dart';

class EventsSectionHeader extends StatelessWidget {
  const EventsSectionHeader({
    super.key,
    required this.count,
    this.title = 'Available activities',
  });

  final int count;
  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTheme.headingSmall(
                context,
              ).copyWith(color: colors.foreground, fontWeight: FontWeight.w600),
            ),
          ),
          Text(
            '$count ${count == 1 ? 'EVENT' : 'EVENTS'}',
            style: AppTheme.caption(context).copyWith(
              color: colors.foreground.withValues(alpha: 0.58),
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}
