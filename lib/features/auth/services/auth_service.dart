import '../models/program.dart';
import '../repositories/program_repository.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:group_project_repo/features/auth/models/user_model.dart';
import 'package:group_project_repo/features/auth/repositories/user_repository.dart';
import 'package:rxdart/rxdart.dart';

class AuthSession {
  final String? uid;
  final String? email;
  final UserModel? profile;
  final bool needsOnboarding;

  const AuthSession({
    this.uid,
    this.email,
    this.profile,
    this.needsOnboarding = false,
  });

  bool get isSignedIn => uid != null;
  bool get isReady => uid != null && profile != null && !needsOnboarding;

  static const unauthenticated = AuthSession();
}

class AuthService {
  final FirebaseAuth _firebaseAuth;
  final UserRepository _userRepository;

  final ProgramRepository _programRepository;
  Future<List<Program>>? _catalog;
  String? _catalogUid;

  AuthService({
    FirebaseAuth? firebaseAuth,
    required this._userRepository,
    required this._programRepository,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  String? get currentUserId => _firebaseAuth.currentUser?.uid;

  Stream<AuthSession> watchAuthSession() {
    return _firebaseAuth.authStateChanges().switchMap((firebaseUser) {
      if (firebaseUser == null) {
        return Stream.value(AuthSession.unauthenticated);
      }

      return _userRepository.watchUserById(firebaseUser.uid).map((profile) {
        return AuthSession(
          uid: firebaseUser.uid,
          email: firebaseUser.email,
          profile: profile,
          needsOnboarding: profile == null,
        );
      });
    });
  }

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
  }) {
    return _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<List<Program>> loadPrograms() {
    final uid = currentUserId;
    if (uid == null) throw StateError('Sign in to choose a program.');
    if (_catalogUid != uid) {
      _catalog = null;
      _catalogUid = uid;
    }
    return _catalog ??= _programRepository.loadActive().catchError((
      Object error,
    ) {
      if (_catalogUid == uid) _catalog = null;
      throw error;
    });
  }

  Future<void> completeOnboarding(
    UserModel user, {
    required String programId,
  }) async {
    await _requireCurrentProgram(programId, user.programName);
    await _userRepository.saveUser(user);
  }

  Future<void> _requireCurrentProgram(String programId, String name) async {
    if (!await _programRepository.isCurrent(programId, name)) {
      _catalog = null;
      throw const ProgramUnavailable();
    }
  }

  Future<void> updateSocials(Map<String, String>? socials) {
    return updateProfile(updates: {'socials': socials});
  }

  Future<void> updateProfile({
    required Map<String, dynamic> updates,
    Program? selectedProgram,
  }) async {
    final userId = _firebaseAuth.currentUser?.uid;
    if (userId == null) {
      throw StateError('You must be signed in to update your profile.');
    }
    if (updates.containsKey('programName')) {
      throw ArgumentError(
        'Pass the selected program to update the program name.',
      );
    }
    if (selectedProgram != null) {
      await _requireCurrentProgram(selectedProgram.id, selectedProgram.name);
    }
    await _userRepository.updateUserProfile(
      userId: userId,
      updates: {
        ...updates,
        if (selectedProgram != null) 'programName': selectedProgram.name,
      },
    );
  }

  Future<void> signOut() {
    _catalog = null;
    _catalogUid = null;
    return _firebaseAuth.signOut();
  }
}
