import 'package:firebase_core/firebase_core.dart';
import 'app.dart';
import 'features/auth/repositories/user_repository.dart';
import 'features/auth/services/auth_service.dart';
import 'firebase_options.dart';
import 'package:material_ui/material_ui.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final userRepository = UserRepository();
  final authService = AuthService(userRepository: userRepository);

  runApp(CampusConnectApp(authService: authService));
}
