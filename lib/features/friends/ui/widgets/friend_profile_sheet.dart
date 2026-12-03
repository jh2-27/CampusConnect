import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../auth/ui/widgets/avatar_picker.dart';
import '../../models/friend_profile_details.dart';
import '../../models/student_profile.dart';

class FriendProfileSheet extends StatelessWidget {
  const FriendProfileSheet({
    super.key,
    required this.student,
    required this.details,
  });

  final Future<StudentProfile?> student;
  final Future<FriendProfileDetails> details;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return ShadSheet(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FutureBuilder<StudentProfile?>(
            future: student,
            builder: (context, snapshot) {
              final person = snapshot.data;
              final photo = person?.photoUrl;
              return Column(
                children: [
                  if (photo != null &&
                      AvatarPicker.presetAvatars.contains(photo))
                    CircleAvatar(
                      radius: 44,
                      backgroundColor: theme.colorScheme.muted,
                      backgroundImage: AssetImage(photo),
                    )
                  else
                    ShadAvatar(
                      photo,
                      size: const Size.square(88),
                      placeholder: const Icon(LucideIcons.userRound, size: 40),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    person?.displayName ?? 'CampusConnect student',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.h2,
                  ),
                  if (person != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '@${person.username}',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.muted,
                    ),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          FutureBuilder<FriendProfileDetails>(
            future: details,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Text('Could not load this friend’s profile.');
              }
              final profile = snapshot.data;
              if (profile == null) return const ShadProgress();
              final bio = profile.bio?.trim();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('About', style: theme.textTheme.h4),
                  const SizedBox(height: 8),
                  Text(bio == null || bio.isEmpty ? 'No bio shared.' : bio),
                  const SizedBox(height: 18),
                  const ShadSeparator.horizontal(),
                  const SizedBox(height: 18),
                  Text('Social media', style: theme.textTheme.h4),
                  const SizedBox(height: 8),
                  if (profile.socials.isEmpty)
                    const Text('No social handles shared.'),
                  for (final entry in profile.socials.entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(switch (entry.key) {
                            'instagram' => 'Instagram',
                            'github' => 'GitHub',
                            'discord' => 'Discord',
                            _ => entry.key,
                          }, style: theme.textTheme.muted),
                          SelectableText(entry.value),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
