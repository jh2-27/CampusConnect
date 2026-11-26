import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:group_project_repo/features/auth/models/user_model.dart';

class UserRepository {
  final FirebaseFirestore _firestore;

  UserRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _usersRef => _firestore.collection('users');

  Map<String, dynamic> _readDocData(DocumentSnapshot doc) {
    final rawData = doc.data();
    if (rawData is! Map<String, dynamic>) {
      throw FormatException(
        'Expected Map<String, dynamic> for user "${doc.id}", got ${rawData.runtimeType}',
      );
    }
    return rawData;
  }

  Future<void> saveUser(UserModel user) async {
    final userId = user.userId.trim();
    if (userId.isEmpty) {
      throw ArgumentError('user.userId cannot be empty');
    }

    await _usersRef.doc(userId).set(user.toMap(), SetOptions(merge: true));
  }

  Future<UserModel?> getUserById(String userId) async {
    if (userId.trim().isEmpty) {
      throw ArgumentError('userId cannot be empty');
    }

    final doc = await _usersRef.doc(userId).get();
    if (!doc.exists) {
      return null;
    }

    return UserModel.fromMap(_readDocData(doc), doc.id);
  }

  Stream<UserModel?> watchUserById(String userId) {
    if (userId.trim().isEmpty) {
      return Stream.error(ArgumentError('userId cannot be empty'));
    }

    return _usersRef.doc(userId).snapshots().map((doc) {
      if (!doc.exists) {
        return null;
      }

      return UserModel.fromMap(_readDocData(doc), doc.id);
    });
  }

  Future<void> updateUserProfile({
    required String userId,
    required Map<String, dynamic> updates,
  }) async {
    if (userId.trim().isEmpty) {
      throw ArgumentError('userId cannot be empty');
    }
    if (updates.isEmpty) {
      throw ArgumentError('updates cannot be empty');
    }

    await _usersRef.doc(userId).update(updates);
  }

  Future<void> createUser(UserModel user) async {
    final userId = user.userId.trim();
    if (userId.isEmpty) {
      throw ArgumentError('user.userId cannot be empty');
    }

    final docRef = _usersRef.doc(userId);
    final existingDoc = await docRef.get();
    if (existingDoc.exists) {
      throw StateError('User "$userId" already exists');
    }

    await docRef.set(user.toMap());
  }
}
