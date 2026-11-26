import 'package:group_project_repo/core/theme/app_theme.dart';
import 'package:group_project_repo/features/auth/ui/controller/onboarding_controller.dart';
import 'package:group_project_repo/features/auth/ui/widgets/onboarding/onboarding_input_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class AboutStep extends StatelessWidget {
  const AboutStep({
    super.key,
    required this.controller,
    required this.colorScheme,
  });
  final OnboardingController controller;
  final ShadColorScheme colorScheme;

  void _openAvatarPicker(BuildContext context) {
    showModalBottomSheet<void>(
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
                  children: OnboardingController.presetAvatars.map((
                    avatarPath,
                  ) {
                    final isSelected =
                        controller.selectedPhotoUrl == avatarPath;
                    return GestureDetector(
                      onTap: () {
                        controller.setPhotoUrl(avatarPath);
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
                if (controller.selectedPhotoUrl != null) ...[
                  const SizedBox(height: 20),
                  ShadButton.raw(
                    variant: ShadButtonVariant.outline,
                    onPressed: () {
                      controller.setPhotoUrl(null);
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

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text("Add a personal touch", style: AppTheme.headingLarge(context)),
        const SizedBox(height: 6),
        Text(
          'Share a quick bio so other students can get to know you.',
          style: AppTheme.body(context)
              .copyWith(color: colorScheme.mutedForeground),
        ),
        const SizedBox(height: 24),
        Center(
          child: GestureDetector(
            onTap: controller.isSaving
                ? null
                : () => _openAvatarPicker(context),
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: colorScheme.muted,
                  backgroundImage: controller.selectedPhotoUrl != null
                      ? AssetImage(controller.selectedPhotoUrl!)
                      : null,
                  child: controller.selectedPhotoUrl == null
                      ? Icon(
                          Icons.person_outline,
                          size: 36,
                          color: colorScheme.mutedForeground,
                        )
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: CircleAvatar(
                    radius: 14,
                    backgroundColor: colorScheme.primary,
                    child: Icon(
                      Icons.add_a_photo,
                      size: 14,
                      color: colorScheme.primaryForeground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        OnboardingField(
          label: 'Short Bio (Optional)',
          placeholder:
              'e.g. I am a Genius, Billionaire, Playboy, Philanthropist',
          controller: controller.bioController,
          enabled: !controller.isSaving,
          maxLines: 3,
          onChanged: (_) => controller.clearError(),
        ),
        _buildErrorIfAny(context, colorScheme),
      ],
    );
  }

  Widget _buildErrorIfAny(BuildContext context, ShadColorScheme colorScheme) {
    if (controller.errorMessage == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        controller.errorMessage!,
        style: AppTheme.caption(context)
            .copyWith(color: colorScheme.destructive),
      ),
    );
  }
}
