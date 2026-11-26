class FacilityModel {
  final String facilityId;
  final String name;
  final String description;
  final String location;
  final String? imageUrl;
  final String facilityType;
  final bool isActive;

  FacilityModel({
    required this.facilityId,
    required this.name,
    required this.description,
    required this.location,
    this.imageUrl,
    required this.facilityType,
    required this.isActive,
  });

  factory FacilityModel.fromMap(Map<String, dynamic> map, String documentId) {
    String requireString(String key) {
      final value = map[key];
      if (value == null || value.toString().trim().isEmpty) {
        throw FormatException(
          'Missing required field "$key" in facility "$documentId"',
        );
      }
      return value.toString();
    }

    bool requireBool(String key) {
      final value = map[key];
      if (value is bool) return value;
      throw FormatException(
        'Missing or invalid bool field "$key" in facility "$documentId"',
      );
    }

    final resolvedId = (map['facilityId']?.toString().trim().isNotEmpty == true)
        ? map['facilityId'].toString()
        : documentId;

    return FacilityModel(
      facilityId: resolvedId,
      name: requireString('name'),
      description: requireString('description'),
      location: requireString('location'),
      imageUrl: (map['imageUrl'] ?? map['photoUrl'])?.toString(),
      facilityType: requireString('facilityType'),
      isActive: requireBool('isActive'),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'facilityId': facilityId,
      'name': name,
      'description': description,
      'location': location,
      'imageUrl': imageUrl,
      'facilityType': facilityType,
      'isActive': isActive,
    };
  }
}
