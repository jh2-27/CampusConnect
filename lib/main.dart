import 'package:firebase_core/firebase_core.dart';

import 'app.dart';
import 'features/auth/repositories/program_repository.dart';
import 'features/auth/repositories/user_repository.dart';
import 'features/auth/services/auth_service.dart';
import 'features/events/repositories/event_repository.dart';
import 'features/events/services/event_service.dart';
import 'features/facilities/repositories/facility_repository.dart';
import 'features/friends/repositories/friend_repository.dart';
import 'features/friends/services/friend_service.dart';
import 'features/notifications/repositories/invite_repository.dart';
import 'features/notifications/repositories/notification_repository.dart';
import 'features/settings/ui/controller/theme_controller.dart';
import 'firebase_options.dart';

import 'package:material_ui/material_ui.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final userRepository = UserRepository();
  final authService = AuthService(
    userRepository: userRepository,
    programRepository: ProgramRepository(),
  );
  final themeController = await ThemeController.load();

  final eventService = EventService(
    eventRepository: EventRepository(),
    facilityRepository: FacilityRepository(),
    userRepository: userRepository,
  );

  runApp(
    CampusConnectApp(
      authService: authService,
      eventService: eventService,
      themeController: themeController,
      friends: FriendService(FriendRepository(), userRepository),
      invites: InviteRepository(),
      notifications: NotificationRepository(),
    ),
  );
}
