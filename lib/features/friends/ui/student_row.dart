import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../models/student_profile.dart';

class StudentRow extends StatelessWidget {
  const StudentRow({super.key, this.student, this.trailing});
  final StudentProfile? student;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final profile = student;
    final theme = ShadTheme.of(context);
    final name = profile?.displayName ?? 'CampusConnect student';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ShadAvatar(
              profile?.photoUrl ?? '',
              size: const Size.square(36),
              placeholder: Text(
                name.characters.firstOrNull?.toUpperCase() ?? '?',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: theme.textTheme.small,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (profile != null)
                    Text(
                      '@${profile.username}',
                      style: theme.textTheme.muted,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ],
        ),
        if (trailing != null) ...[const SizedBox(height: 10), trailing!],
      ],
    );
  }
}
