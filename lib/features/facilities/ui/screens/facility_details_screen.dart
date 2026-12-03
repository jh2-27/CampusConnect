import 'package:group_project_repo/core/widgets/navigation/create_event_button.dart';
import 'package:group_project_repo/core/theme/app_theme.dart';
import 'package:group_project_repo/core/widgets/navigation/campus_bottom_nav_bar.dart';
import 'package:group_project_repo/features/facilities/models/facility_model.dart';
import 'package:group_project_repo/features/facilities/ui/widgets/facility_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class FacilityDetailsScreen extends StatelessWidget {
  const FacilityDetailsScreen({super.key, required this.facility});

  final FacilityModel facility;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return Scaffold(
      floatingActionButton: const CreateEventButton(),
      appBar: AppBar(title: Text(facility.name)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 68),
        children: [
          FacilityImage(facility: facility, height: 240),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(facility.name, style: AppTheme.headingLarge(context)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 20,
                      color: colors.mutedForeground,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        facility.location,
                        style: AppTheme.body(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text(
                  'About this facility',
                  style: AppTheme.headingSmall(context),
                ),
                const SizedBox(height: 8),
                Text(facility.description, style: AppTheme.body(context)),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const CampusBottomNavBar(
        selectedDestination: CampusDestination.facilities,
      ),
    );
  }
}
