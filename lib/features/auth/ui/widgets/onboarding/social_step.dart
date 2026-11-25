import 'package:group_project_repo/core/theme/app_theme.dart';
import 'package:group_project_repo/features/auth/ui/controller/onboarding_controller.dart';
import 'package:group_project_repo/features/auth/ui/widgets/onboarding/onboarding_input_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class SocialStep extends StatelessWidget {
  const SocialStep({super.key, required this.controller, required this.colorScheme});
  final OnboardingController controller;
  final ShadColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          "Connect your socials",
          style: AppTheme.headingLarge(context),
        ),
        const SizedBox(height: 6),
        Text(
          'Optional. Make it easy for new campus friends to reach you.',
          style: AppTheme.body(context)
              .copyWith(color: colorScheme.mutedForeground),
        ),
        const SizedBox(height: 24),
        OnboardingField(
          label: 'Instagram Handle',
          placeholder: '@username',
          controller: controller.instagramController,
          enabled: !controller.isSaving,
          onChanged: (_) => controller.clearError(),
        ),
        const SizedBox(height: 14),
        OnboardingField(
          label: 'Github Username',
          placeholder: 'username',
          controller: controller.githubController,
          enabled: !controller.isSaving,
          onChanged: (_) => controller.clearError(),
        ),
        const SizedBox(height: 14),
        OnboardingField(
          label: 'Discord tag',
          placeholder: 'username',
          controller: controller.discordController,
          enabled: !controller.isSaving,
        ),
        _buildErrorIfAny(context, ShadTheme.of(context).colorScheme),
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
