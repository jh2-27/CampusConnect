import 'package:firebase_core/firebase_core.dart';
import 'package:group_project_repo/app.dart';
import 'package:group_project_repo/features/auth/repositories/user_repository.dart';
import 'package:group_project_repo/features/auth/services/auth_service.dart';
import 'package:group_project_repo/firebase_options.dart';
import 'package:material_ui/material_ui.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final userRepository = UserRepository();
  final authService = AuthService(userRepository: userRepository);

  runApp(CampusConnectApp(authService: authService));
}
