import 'package:group_project_repo/features/facilities/models/facility_model.dart';
import 'package:group_project_repo/features/facilities/repositories/facility_repository.dart';

class FacilityService {
  final FacilityRepository _facilityRepository;

  FacilityService({required FacilityRepository facilityRepository})
    : _facilityRepository = facilityRepository;

  Future<List<FacilityModel>> getFacilities({bool activeOnly = true}) async {
    final facilities = await _facilityRepository.getAllFacilities();
    if (!activeOnly) {
      return facilities;
    }
    return facilities.where((facility) => facility.isActive).toList();
  }

  Future<FacilityModel?> getFacilityById(String facilityId) {
    final cleanId = facilityId.trim();
    if (cleanId.isEmpty) {
      throw ArgumentError('facilityId cannot be empty');
    }
    return _facilityRepository.getFacilityById(cleanId);
  }

  Future<List<FacilityModel>> searchFacilities(
    String query, {
    bool activeOnly = true,
  }) async {
    final facilities = await getFacilities(activeOnly: activeOnly);
    final normalizedQuery = query.trim().toLowerCase();

    if (normalizedQuery.isEmpty) {
      return facilities;
    }

    return facilities.where((facility) {
      final nameMatch = facility.name.toLowerCase().contains(normalizedQuery);
      final locationMatch = facility.location.toLowerCase().contains(
        normalizedQuery,
      );
      return nameMatch || locationMatch;
    }).toList();
  }
}
