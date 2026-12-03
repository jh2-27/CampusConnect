class StudentProfile {
  const StudentProfile({
    required this.userId,
    required this.username,
    required this.displayName,
    this.photoUrl,
  });

  final String userId;
  final String username;
  final String displayName;
  final String? photoUrl;

  factory StudentProfile.fromMap(String userId, Map<String, dynamic> data) =>
      StudentProfile(
        userId: userId,
        username: data['username'] as String,
        displayName: data['displayName'] as String,
        photoUrl: data['photoUrl'] as String?,
      );

  static String normalizeUsername(String username) =>
      username.trim().replaceFirst(RegExp(r'^@'), '').toLowerCase();

  static bool isValidUsername(String username) {
    final key = normalizeUsername(username);
    return key.isNotEmpty &&
        key.length <= 80 &&
        key != '.' &&
        key != '..' &&
        !key.contains('/') &&
        !(key.startsWith('__') && key.endsWith('__'));
  }
}
