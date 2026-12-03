import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show mapEquals;
import 'package:group_project_repo/features/auth/models/user_model.dart';

import '../../friends/models/student_profile.dart';
import '../../friends/models/friend_profile_details.dart';

class UserRepository {
  final FirebaseFirestore _firestore;

  UserRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _usersRef => _firestore.collection('users');

  DocumentReference<Map<String, dynamic>> _socials(String uid) =>
      _firestore.collection('student_socials').doc(uid);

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

    await _saveStudent(user, replaceAccount: true);
  }

  Future<void> publishStudent(UserModel user, {String? username}) =>
      _saveStudent(user, username: username);

  Future<void> _saveStudent(
    UserModel user, {
    String? username,
    bool replaceAccount = false,
  }) async {
    final displayUsername = (username ?? user.username).trim().replaceFirst(
      RegExp(r'^@'),
      '',
    );
    if (!StudentProfile.isValidUsername(username ?? user.username)) {
      throw StateError('Choose a valid username of up to 80 characters.');
    }
    final key = StudentProfile.normalizeUsername(username ?? user.username);
    final profile = _firestore.collection('student_profiles').doc(user.userId);
    final names = _firestore.collection('usernames');
    final reservation = names.doc(key);
    await _firestore.runTransaction((transaction) async {
      final existing = (await transaction.get(reservation)).data();
      final previous = (await transaction.get(profile)).data();
      if (existing != null && existing['userId'] != user.userId) {
        throw StateError('That username is already taken. Choose another.');
      }
      final socialRef = _socials(user.userId);
      final shared = (await transaction.get(socialRef)).data();
      final account = replaceAccount
          ? user.toMap()
          : (await transaction.get(_usersRef.doc(user.userId))).data()
                as Map<String, dynamic>?;
      final handles = account?['socials'];
      final bio = account?['bio'];
      final sharedHandles = shared?['handles'];
      if (shared?['bio'] != bio ||
          !mapEquals(
            sharedHandles is Map
                ? Map<String, dynamic>.from(sharedHandles)
                : null,
            handles is Map ? Map<String, dynamic>.from(handles) : null,
          )) {
        transaction.set(socialRef, {'handles': handles, 'bio': bio});
      }
      final previousKey = previous?['usernameKey'] as String?;
      if (previousKey != null && previousKey != key) {
        transaction.delete(names.doc(previousKey));
      }
      if (replaceAccount) {
        transaction.set(_usersRef.doc(user.userId), {
          ...user.toMap(),
          'username': displayUsername,
        }, SetOptions(merge: true));
      } else if (displayUsername != user.username) {
        transaction.update(_usersRef.doc(user.userId), {
          'username': displayUsername,
        });
      }
      if (existing == null) {
        transaction.set(reservation, {'userId': user.userId});
      }
      if (previousKey != key ||
          previous?['username'] != displayUsername ||
          previous?['displayName'] != user.displayName ||
          previous?['photoUrl'] != user.photoUrl) {
        transaction.set(profile, {
          'username': displayUsername,
          'usernameKey': key,
          'displayName': user.displayName,
          'photoUrl': user.photoUrl,
        });
      }
    });
  }

  Future<StudentProfile?> findStudentByUsername(String username) async {
    if (!StudentProfile.isValidUsername(username)) return null;
    final key = StudentProfile.normalizeUsername(username);
    final reservation = await _firestore.collection('usernames').doc(key).get();
    final uid = reservation.data()?['userId'] as String?;
    return uid == null ? null : getStudent(uid);
  }

  Future<StudentProfile?> getStudent(String uid) async {
    final data =
        (await _firestore.collection('student_profiles').doc(uid).get()).data();
    return data == null ? null : StudentProfile.fromMap(uid, data);
  }

  Future<FriendProfileDetails> getFriendDetails(String uid) async {
    final data = (await _socials(
      uid,
    ).get(const GetOptions(source: Source.server))).data();
    final handles = data?['handles'];
    return FriendProfileDetails(
      bio: data?['bio'] as String?,
      socials: {
        if (handles is Map)
          for (final entry in handles.entries)
            if (entry.key is String &&
                entry.value is String &&
                (entry.value as String).trim().isNotEmpty)
              entry.key as String: (entry.value as String).trim(),
      },
    );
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

    final account = _usersRef.doc(userId);
    if (!updates.containsKey('socials') && !updates.containsKey('bio')) {
      await account.update(updates);
      return;
    }
    final batch = _firestore.batch();
    batch.update(account, updates);
    batch.set(_socials(userId), {
      if (updates.containsKey('socials')) 'handles': updates['socials'],
      if (updates.containsKey('bio')) 'bio': updates['bio'],
    }, SetOptions(merge: true));
    await batch.commit();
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
