import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:group_project_repo/core/routing/signed_in_scope.dart';
import 'package:group_project_repo/features/auth/models/program.dart';
import 'package:group_project_repo/features/auth/models/user_model.dart';
import 'package:group_project_repo/features/auth/repositories/program_repository.dart';
import 'package:group_project_repo/features/auth/repositories/user_repository.dart';
import 'package:group_project_repo/features/auth/services/auth_service.dart';
import 'package:group_project_repo/features/profile/ui/screens/profile_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

const _program = Program(
  id: 'accounting',
  name: 'Accounting',
  faculty: 'Business',
);

class _Scope extends Fake implements SignedInState {}

class _User extends Fake implements User {
  @override
  String get uid => 'student';
}

class _FirebaseAuth extends Fake implements FirebaseAuth {
  @override
  final User currentUser = _User();
}

class _Catalog extends Fake implements ProgramRepository {
  bool active = true;
  int loads = 0;
  @override
  Future<List<Program>> loadActive() async {
    loads++;
    return [_program];
  }

  @override
  Future<bool> isCurrent(String id, String name) async =>
      active && id == _program.id && name == _program.name;
}

class _Users extends Fake implements UserRepository {
  final writes = <Map<String, dynamic>>[];
  @override
  Future<void> updateUserProfile({
    required String userId,
    required Map<String, dynamic> updates,
  }) async {
    expect(userId, 'student');
    writes.add(updates);
  }
}

void main() {
  testWidgets(
    'profile keeps legacy names and requires a current catalog selection for changes',
    (tester) async {
      final users = _Users();
      final catalog = _Catalog();
      final service = AuthService(
        firebaseAuth: _FirebaseAuth(),
        userRepository: users,
        programRepository: catalog,
      );
      await tester.pumpWidget(
        ShadApp(
          theme: ShadThemeData(
            brightness: Brightness.light,
            colorScheme: const ShadZincColorScheme.light(),
            textTheme: ShadTextTheme(family: 'Ahem'),
          ),
          home: SignedInScope(
            _Scope(),
            profile: UserModel(
              userId: 'student',
              username: 'student',
              displayName: 'Student',
              email: 'student@example.test',
              programName: 'Older program',
            ),
            onSignOut: () async {},
            child: ProfileScreen(authService: service),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final fields = find.byType(EditableText);
      final programField = fields.at(1);
      final save = find.text('Save profile changes');
      Future<void> submit() async {
        await tester.pumpAndSettle();
        await tester.ensureVisible(save);
        await tester.pumpAndSettle();
        await tester.tap(save);
        await tester.pumpAndSettle();
      }

      Future<void> search(String query) async {
        await tester.ensureVisible(programField);
        await tester.enterText(programField, query);
        await tester.pumpAndSettle();
      }

      expect(
        tester.widget<EditableText>(programField).controller.text,
        'Older program',
      );
      await tester.ensureVisible(fields.at(2));
      await tester.enterText(fields.at(2), 'My bio');
      await submit();
      expect(users.writes.single.containsKey('programName'), isFalse);
      expect(users.writes.single['bio'], 'My bio');
      expect(catalog.loads, 0);

      await search(_program.name);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await submit();
      expect(
        find.text('Choose a valid program from the list.'),
        findsOneWidget,
      );
      expect(users.writes, hasLength(1));

      await search('Acc');
      await tester.tap(find.widgetWithText(ListTile, _program.name));
      await tester.pumpAndSettle();
      catalog.active = false;
      await submit();
      expect(find.text(const ProgramUnavailable().toString()), findsOneWidget);
      expect(users.writes, hasLength(1));
      expect(
        tester.widget<EditableText>(programField).controller.text,
        'Older program',
      );

      catalog.active = true;
      await search('Acc');
      await tester.tap(find.widgetWithText(ListTile, _program.name));
      await tester.pumpAndSettle();
      await submit();
      expect(users.writes, hasLength(2));
      expect(users.writes.last['programName'], _program.name);
      expect(users.writes.last['bio'], 'My bio');
      expect(catalog.loads, 2);
    },
  );
}
