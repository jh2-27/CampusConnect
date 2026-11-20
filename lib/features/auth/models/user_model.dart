import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String userId;
  final String displayName;
  final String username;
  final String? photoUrl;
  final String email;
  final String? bio;
  final String programName;
  final Map<String, String>? socials;
  final DateTime? createdAt;

  UserModel({
    required this.userId,
    required this.displayName,
    required this.username,
    this.photoUrl,
    required this.email,
    this.bio,
    required this.programName,
    this.socials,
    this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
    String requireString(String key) {
      final value = map[key];
      if (value == null || value.toString().trim().isEmpty) {
        throw FormatException(
          'Missing required field "$key" in user "$documentId"',
        );
      }
      return value.toString();
    }

    final rawSocials = map['socials'];
    Map<String, String>? parsedSocials;
    if (rawSocials is Map) {
      parsedSocials = rawSocials.map(
        (key, value) => MapEntry(key.toString(), value.toString()),
      );
    }

    final rawCreatedAt = map['createdAt'];
    DateTime? parsedCreatedAt;
    if (rawCreatedAt is Timestamp) {
      parsedCreatedAt = rawCreatedAt.toDate();
    } else if (rawCreatedAt is DateTime) {
      parsedCreatedAt = rawCreatedAt;
    }

    final resolvedId = (map['userId']?.toString().trim().isNotEmpty == true)
        ? map['userId'].toString()
        : documentId;

    return UserModel(
      userId: resolvedId,
      displayName: requireString('displayName'),
      username: requireString('username'),
      photoUrl: map['photoUrl']?.toString(),
      email: requireString('email'),
      bio: map['bio']?.toString(),
      programName: requireString('programName'),
      socials: parsedSocials,
      createdAt: parsedCreatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'displayName': displayName,
      'username': username,
      'photoUrl': photoUrl,
      'email': email,
      'bio': bio,
      'programName': programName,
      'socials': socials,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
