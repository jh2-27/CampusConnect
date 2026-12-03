import 'package:group_project_repo/core/widgets/navigation/create_event_button.dart';
import 'package:group_project_repo/core/theme/app_theme.dart';
import 'package:group_project_repo/core/widgets/navigation/campus_app_bar.dart';
import 'package:group_project_repo/core/widgets/navigation/campus_bottom_nav_bar.dart';
import 'package:group_project_repo/features/auth/services/auth_service.dart';
import 'package:group_project_repo/features/facilities/models/facility_model.dart';
import 'package:group_project_repo/features/facilities/repositories/facility_repository.dart';
import 'package:group_project_repo/features/facilities/services/facility_service.dart';
import 'package:group_project_repo/features/facilities/ui/screens/facility_details_screen.dart';
import 'package:group_project_repo/features/facilities/ui/widgets/facility_card.dart';
import 'package:group_project_repo/features/profile/ui/screens/profile_screen.dart';
import 'package:material_ui/material_ui.dart';

class FacilitiesTabScreen extends StatefulWidget {
  const FacilitiesTabScreen({
    super.key,
    required this.authService,
    this.profileImageUrl,
  });

  final AuthService authService;
  final String? profileImageUrl;

  @override
  State<FacilitiesTabScreen> createState() => _FacilitiesTabScreenState();
}

class _FacilitiesTabScreenState extends State<FacilitiesTabScreen> {
  final FacilityService _facilityService = FacilityService(
    FacilityRepository(),
  );
  late Future<List<FacilityModel>> _facilities = _facilityService.getFacilities(
    activeOnly: false,
  );

  void _retry() {
    setState(
      () => _facilities = _facilityService.getFacilities(activeOnly: false),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: const CreateEventButton(),
      body: CustomScrollView(
        slivers: [
          CampusAppBar(
            profileImageUrl: widget.profileImageUrl,
            onProfilePressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ProfileScreen(authService: widget.authService),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Text(
                'Explore Facilities',
                style: AppTheme.headingLarge(context),
              ),
            ),
          ),
          _buildFacilities(),
        ],
      ),
      bottomNavigationBar: const CampusBottomNavBar(
        selectedDestination: CampusDestination.facilities,
      ),
    );
  }

  Widget _buildFacilities() {
    return FutureBuilder<List<FacilityModel>>(
      future: _facilities,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not load facilities.'),
                  const SizedBox(height: 8),
                  TextButton(onPressed: _retry, child: const Text('Try again')),
                ],
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final facilities = snapshot.data!;
        if (facilities.isEmpty) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                'No facilities available yet.',
                style: AppTheme.body(context),
              ),
            ),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          sliver: SliverList.separated(
            itemCount: facilities.length,
            itemBuilder: (context, index) {
              final facility = facilities[index];
              return FacilityCard(
                facility: facility,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => FacilityDetailsScreen(facility: facility),
                  ),
                ),
              );
            },
            separatorBuilder: (context, index) => const SizedBox(height: 12),
          ),
        );
      },
    );
  }
}
