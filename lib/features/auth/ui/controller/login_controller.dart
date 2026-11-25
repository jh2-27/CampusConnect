import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:group_project_repo/features/auth/services/auth_service.dart';

enum AuthMode { welcome, login, signUp }

class LoginController extends ChangeNotifier {
  final AuthService _authService;

  LoginController({required AuthService authService})
    : _authService = authService;

  AuthMode _mode = AuthMode.welcome;
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  AuthMode get mode => _mode;
  bool get isLoading => _isLoading;
  bool get obscurePassword => _obscurePassword;
  String? get errorMessage => _errorMessage;

  void setMode(AuthMode newMode) {
    if (_mode == newMode) return;
    _mode = newMode;
    _errorMessage = null;
    notifyListeners();
  }

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<bool> submit({required String email, required String password}) async {
    final cleanEmail = email.trim();

    if (cleanEmail.isEmpty) {
      _errorMessage = 'Please enter your DC mail.';
      notifyListeners();
      return false;
    }

    if (!_isDcmailEmail(cleanEmail)) {
      _errorMessage = 'Please use an email address ending in @dcmail.ca.';
      notifyListeners();
      return false;
    }

    if (password.isEmpty) {
      _errorMessage = 'Please enter your password.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (_mode == AuthMode.login) {
        await _authService.signInWithEmail(
          email: cleanEmail,
          password: password,
        );
      } else if (_mode == AuthMode.signUp) {
        await _authService.registerWithEmail(
          email: cleanEmail,
          password: password,
        );
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = _formatError(e);
      notifyListeners();
      return false;
    }
  }

  bool _isDcmailEmail(String email) {
    return RegExp(
      r'^[^@\s]+@dcmail\.ca$',
      caseSensitive: false,
    ).hasMatch(email);
  }

  String _formatError(Object error) {
    final message = error is FirebaseAuthException
        ? error.message?.trim() ?? ''
        : error.toString().trim().replaceFirst(RegExp(r'^Exception:\s*'), '');
    if (message.isEmpty) {
      return 'Authentication failed. Please try again.';
    }
    return message;
  }
}
