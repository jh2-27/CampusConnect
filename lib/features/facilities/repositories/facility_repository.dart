import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:group_project_repo/features/facilities/models/facility_model.dart';

class FacilityRepository {
  final FirebaseFirestore _firestore;

  FacilityRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _facilitiesRef => _firestore.collection('facilities');

  Future<List<FacilityModel>> getAllFacilities({bool onlyActive = true}) async {
    Query query = _facilitiesRef;

    if (onlyActive) {
      query = query.where('isActive', isEqualTo: 'true');
    }

    final snapshot = await query.get();

    return snapshot.docs.map((doc) {
      final rawData = doc.data();
      if (rawData is! Map<String, dynamic>) {
        throw FormatException(
          'Expected Map<String, dynamic> for facility "${doc.id}", got ${rawData.runtimeType}',
        );
      }

      return FacilityModel.fromMap(rawData, doc.id);
    }).toList();
  }

  Future<FacilityModel?> getFacilityById(String facilityId) async {
    if (facilityId.trim().isEmpty) {
      throw ArgumentError('facilityId cannot be empty');
    }

    final doc = await _facilitiesRef.doc(facilityId).get();
    if (!doc.exists) {
      return null;
    }

    final rawData = doc.data();
    if (rawData is! Map<String, dynamic>) {
      throw FormatException(
        'Expected Map<String, dynamic> for facility "${doc.id}", got ${rawData.runtimeType}',
      );
    }

    return FacilityModel.fromMap(rawData, doc.id);
  }
}
