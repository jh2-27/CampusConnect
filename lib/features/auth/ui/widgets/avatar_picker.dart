import 'package:group_project_repo/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class AvatarPicker {
  AvatarPicker._();

  static const presetAvatars = [
    'assets/avatars/avatar-lady1.png',
    'assets/avatars/avatar-lady2.png',
    'assets/avatars/avatar-lady3.png',
    'assets/avatars/avatar-male1.png',
    'assets/avatars/avatar-male2.png',
    'assets/avatars/avatar-male3.png',
  ];

  static Future<void> show({
    required BuildContext context,
    required String? selectedPhotoUrl,
    required ValueChanged<String?> onSelected,
  }) async {
    final colorScheme = ShadTheme.of(context).colorScheme;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: colorScheme.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colorScheme.mutedForeground.withValues(
                        alpha: 0.35,
                      ),
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Choose an avatar', style: AppTheme.headingLarge(context)),
                const SizedBox(height: 4),
                Text(
                  'Select a preset for your CampusConnect profile.',
                  style: AppTheme.body(context)
                      .copyWith(color: colorScheme.mutedForeground),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  alignment: WrapAlignment.center,
                  children: presetAvatars.map((avatarPath) {
                    final isSelected = selectedPhotoUrl == avatarPath;
                    return GestureDetector(
                      onTap: () {
                        onSelected(avatarPath);
                        Navigator.of(sheetContext).pop();
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? colorScheme.primary
                                : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 30,
                          backgroundColor: colorScheme.muted,
                          backgroundImage: AssetImage(avatarPath),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (selectedPhotoUrl != null) ...[
                  const SizedBox(height: 20),
                  ShadButton.raw(
                    variant: ShadButtonVariant.outline,
                    onPressed: () {
                      onSelected(null);
                      Navigator.of(sheetContext).pop();
                    },
                    decoration: const ShadDecoration(
                      border: ShadBorder(
                        radius: BorderRadius.all(Radius.circular(14)),
                      ),
                    ),
                    child: const Text('Remove Avatar'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
