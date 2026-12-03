import 'package:group_project_repo/features/facilities/models/facility_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class FacilityImage extends StatelessWidget {
  const FacilityImage({
    super.key,
    required this.facility,
    required this.height,
    this.placeholder,
  });

  final FacilityModel facility;
  final double height;
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) {
    final source = facility.imageUrl?.trim();
    final fallback =
        placeholder ??
        ColoredBox(
          color: ShadTheme.of(context).colorScheme.muted,
          child: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.image_outlined, size: 48),
                SizedBox(height: 8),
                Text('Photo unavailable'),
              ],
            ),
          ),
        );

    return SizedBox(
      width: double.infinity,
      height: height,
      child: source == null || source.isEmpty
          ? fallback
          : source.startsWith('assets/')
          ? Image.asset(
              source,
              fit: BoxFit.cover,
              semanticLabel: '${facility.name} photo',
              errorBuilder: (context, error, stackTrace) => fallback,
            )
          : Image.network(
              source,
              fit: BoxFit.cover,
              semanticLabel: '${facility.name} photo',
              errorBuilder: (context, error, stackTrace) => fallback,
            ),
    );
  }
}
