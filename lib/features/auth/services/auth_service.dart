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

  AuthService({FirebaseAuth? firebaseAuth, required this._userRepository})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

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

  Future<void> completeOnboarding(UserModel user) async {
    await _userRepository.saveUser(user);
  }

  Future<void> updateSocials(Map<String, String>? socials) {
    return updateProfile(updates: {'socials': socials});
  }

  Future<void> updateProfile({required Map<String, dynamic> updates}) {
    final userId = _firebaseAuth.currentUser?.uid;
    if (userId == null) {
      throw StateError('You must be signed in to update your profile.');
    }
    return _userRepository.updateUserProfile(userId: userId, updates: updates);
  }

  Future<void> signOut() {
    return _firebaseAuth.signOut();
  }
}
