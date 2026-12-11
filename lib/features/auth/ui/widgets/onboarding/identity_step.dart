import '../program_picker.dart';

import 'package:group_project_repo/core/theme/app_theme.dart';
import 'package:group_project_repo/features/auth/ui/controller/onboarding_controller.dart';
import 'package:group_project_repo/features/auth/ui/widgets/onboarding/onboarding_input_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class IdentityStep extends StatelessWidget {
  const IdentityStep({super.key, required this.controller});
  final OnboardingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          "Let's set up your profile",
          style: AppTheme.headingLarge(context),
        ),
        const SizedBox(height: 24),
        OnboardingField(
          label: 'Email',
          placeholder: "",
          controller: controller.emailController,
          enabled: false,
          onChanged: (_) => controller.clearError(),
        ),
        const SizedBox(height: 14),
        OnboardingField(
          label: 'Display Name *',
          placeholder: 'e.g. Tony Stark',
          controller: controller.displayNameController,
          enabled: !controller.isSaving,
          onChanged: (_) => controller.clearError(),
        ),
        const SizedBox(height: 14),
        OnboardingField(
          label: 'Username *',
          placeholder: 'e.g. tony_stark',
          controller: controller.usernameController,
          enabled: !controller.isSaving,
          onChanged: (_) => controller.clearError(),
        ),
        const SizedBox(height: 14),
        ProgramPicker(
          label: 'Program / Major *',
          loadPrograms: controller.authService.loadPrograms,
          onSelection: controller.selectProgram,
          controller: controller.programNameController,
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
