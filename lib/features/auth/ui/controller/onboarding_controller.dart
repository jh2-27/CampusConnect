import 'package:material_ui/material_ui.dart';
import 'package:group_project_repo/features/auth/models/user_model.dart'; // Adjust path if needed
import 'package:group_project_repo/features/auth/services/auth_service.dart';

class OnboardingController extends ChangeNotifier {
  final AuthService authService;

  OnboardingController({required this.authService});

  int _currentStep = 0;
  int get currentStep => _currentStep;
  int get totalSteps => 3;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // Step 1: Identity
  final displayNameController = TextEditingController();
  final usernameController = TextEditingController();
  final programNameController = TextEditingController();

  // Step 2: About & Photo
  final bioController = TextEditingController();
  String? selectedPhotoUrl;

  // Step 3: Socials
  final instagramController = TextEditingController();
  final githubController = TextEditingController();
  final discordController = TextEditingController();

  double get progress => (_currentStep + 1) / totalSteps;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  void setPhotoUrl(String? url) {
    selectedPhotoUrl = url;
    notifyListeners();
  }

  bool canProceed() {
    if (_currentStep == 0) {
      return displayNameController.text.trim().isNotEmpty &&
          usernameController.text.trim().isNotEmpty &&
          programNameController.text.trim().isNotEmpty;
    }
    return true;
  }

  void nextStep() {
    clearError();
    if (_currentStep == 0 && !canProceed()) {
      _errorMessage =
          'Please fill out your display name, username, and program.';
      notifyListeners();
      return;
    }

    if (_currentStep < totalSteps - 1) {
      _currentStep++;
      notifyListeners();
    }
  }

  void previousStep() {
    clearError();
    if (_currentStep > 0) {
      _currentStep--;
      notifyListeners();
    }
  }

  Future<bool> saveProfile({
    required String userId,
    required String email,
  }) async {
    if (!canProceed()) {
      _errorMessage = 'Please complete all required fields.';
      notifyListeners();
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final socialsMap = <String, String>{};
      if (instagramController.text.trim().isNotEmpty) {
        socialsMap['instagram'] = instagramController.text.trim();
      }
      if (githubController.text.trim().isNotEmpty) {
        socialsMap['github'] = githubController.text.trim();
      }
      if (discordController.text.trim().isNotEmpty) {
        socialsMap['discord'] = discordController.text.trim();
      }

      final updatedUser = UserModel(
        userId: userId,
        email: email,
        displayName: displayNameController.text.trim(),
        username: usernameController.text.trim(),
        programName: programNameController.text.trim(),
        bio: bioController.text.trim().isEmpty
            ? null
            : bioController.text.trim(),
        photoUrl: selectedPhotoUrl,
        socials: socialsMap.isEmpty ? null : socialsMap,
        createdAt: DateTime.now(),
      );

      // Save user profile via your service repository here
      // await authService.updateUserProfile(updatedUser);

      _isSaving = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isSaving = false;
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    displayNameController.dispose();
    usernameController.dispose();
    programNameController.dispose();
    bioController.dispose();
    instagramController.dispose();
    githubController.dispose();
    discordController.dispose();
    super.dispose();
  }
}
