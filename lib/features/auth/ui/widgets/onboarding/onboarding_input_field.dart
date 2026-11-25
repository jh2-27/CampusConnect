import 'package:group_project_repo/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class OnboardingField extends StatelessWidget {
  const OnboardingField({
    super.key,
    required this.label,
    required this.placeholder,
    required this.controller,
    required this.enabled,
    this.onChanged,
    this.maxLines = 1,
  });

  final String label;
  final String placeholder;
  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.caption(context)
              .copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 6),
        ShadInput(
          controller: controller,
          placeholder: Text(placeholder),
          maxLines: maxLines,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          enabled: enabled,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
