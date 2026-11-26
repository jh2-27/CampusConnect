import 'package:group_project_repo/core/theme/app_theme.dart';
import 'package:group_project_repo/features/facilities/models/facility_model.dart';
import 'package:group_project_repo/features/facilities/ui/widgets/facility_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class FacilityCard extends StatelessWidget {
  const FacilityCard({super.key, required this.facility, required this.onTap});

  final FacilityModel facility;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return Material(
      color: colors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.foreground.withValues(alpha: 0.12)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FacilityImage(facility: facility, height: 160),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(facility.name, style: AppTheme.headingSmall(context)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: colors.mutedForeground,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          facility.location,
                          style: AppTheme.body(context)
                              .copyWith(color: colors.mutedForeground),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    facility.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
