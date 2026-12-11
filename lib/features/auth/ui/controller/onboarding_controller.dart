import 'package:group_project_repo/features/auth/models/user_model.dart'; // Adjust path if needed
import 'package:group_project_repo/features/auth/services/auth_service.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/program.dart';

class OnboardingController extends ChangeNotifier {
  final AuthService authService;
  final String email;

  OnboardingController({required this.authService, required this.email})
    : emailController = TextEditingController(text: email);

  int _currentStep = 0;
  int get currentStep => _currentStep;
  int get totalSteps => 3;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // Step 1: Identity
  final TextEditingController emailController;
  final displayNameController = TextEditingController();
  final usernameController = TextEditingController();
  final programNameController = TextEditingController();

  Program? selectedProgram;

  void selectProgram(Program? program) {
    selectedProgram = program;
    clearError();
  }

  bool get _validProgram =>
      selectedProgram != null &&
      programNameController.text == selectedProgram!.name;

  bool get _validIdentity =>
      displayNameController.text.trim().isNotEmpty &&
      usernameController.text.trim().isNotEmpty &&
      _validProgram;

  String get _identityError => _validProgram
      ? 'Enter your display name and username.'
      : 'Choose a valid program from the list.';

  // Step 2: About & Photo
  final bioController = TextEditingController();
  String? selectedPhotoUrl;

  // Step 3: Socials
  final instagramController = TextEditingController();
  final githubController = TextEditingController();
  final discordController = TextEditingController();

  double get progress => (_currentStep + 1) / totalSteps;

  void setPhotoUrl(String? path) {
    selectedPhotoUrl = path;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  bool canProceed() {
    if (_currentStep == 0) {
      return _validIdentity;
    }
    return true;
  }

  void nextStep() {
    clearError();
    if (_currentStep == 0 && !canProceed()) {
      _errorMessage = _identityError;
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

  String? _normalizeHandle(String raw, {required List<String> urlPrefixes}) {
    var value = raw.trim();
    if (value.isEmpty) return null;

    for (final prefix in urlPrefixes) {
      if (value.toLowerCase().startsWith(prefix)) {
        value = value.substring(prefix.length);
        break;
      }
    }

    // Strip leading '@' or trailing slashes
    value = value
        .replaceFirst(RegExp(r'^@+'), '')
        .replaceAll(RegExp(r'/+$'), '');
    return value.isEmpty ? null : value;
  }

  Future<bool> saveProfile({
    required String userId,
    required String email,
  }) async {
    if (!_validIdentity) {
      _currentStep = 0;
      _errorMessage = _identityError;
      notifyListeners();
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final socialsMap = <String, String>{};

      final ig = _normalizeHandle(
        instagramController.text,
        urlPrefixes: [
          'https://www.instagram.com/',
          'https://instagram.com/',
          'http://instagram.com/',
        ],
      );
      if (ig != null) socialsMap['instagram'] = ig;

      final gh = _normalizeHandle(
        githubController.text,
        urlPrefixes: ['https://github.com/', 'http://github.com/'],
      );
      if (gh != null) socialsMap['github'] = gh;

      final dc = _normalizeHandle(
        discordController.text,
        urlPrefixes: [
          'https://discord.com/users/',
          'https://discordapp.com/users/',
        ],
      );
      if (dc != null) socialsMap['discord'] = dc;

      final updatedUser = UserModel(
        userId: userId,
        email: email,
        displayName: displayNameController.text.trim(),
        username: usernameController.text.trim(),
        programName: selectedProgram!.name,
        bio: bioController.text.trim().isEmpty
            ? null
            : bioController.text.trim(),
        photoUrl: selectedPhotoUrl,
        socials: socialsMap.isEmpty ? null : socialsMap,
        createdAt: DateTime.now(),
      );

      await authService.completeOnboarding(
        updatedUser,
        programId: selectedProgram!.id,
      );

      _isSaving = false;
      notifyListeners();
      return true;
    } on ProgramUnavailable catch (e) {
      selectedProgram = null;
      programNameController.clear();
      _currentStep = 0;
      _errorMessage = e.toString();
      _isSaving = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isSaving = false;
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    emailController.dispose();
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
