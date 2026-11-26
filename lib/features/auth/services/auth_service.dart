import 'package:firebase_auth/firebase_auth.dart';
import 'package:group_project_repo/features/auth/models/user_model.dart';
import 'package:group_project_repo/features/auth/repositories/user_repository.dart';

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

  AuthService({
    FirebaseAuth? firebaseAuth,
    required UserRepository userRepository,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _userRepository = userRepository;

  Stream<AuthSession> watchAuthSession() {
    return _firebaseAuth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) {
        return AuthSession.unauthenticated;
      }

      final existingProfile = await _userRepository.getUserById(
        firebaseUser.uid,
      );
      if (existingProfile == null) {
        return AuthSession(
          uid: firebaseUser.uid,
          email: firebaseUser.email,
          profile: null,
          needsOnboarding: true,
        );
      }

      return AuthSession(
        uid: firebaseUser.uid,
        email: firebaseUser.email,
        profile: existingProfile,
        needsOnboarding: false,
      );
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

  Future<void> signOut() {
    return _firebaseAuth.signOut();
  }
}
