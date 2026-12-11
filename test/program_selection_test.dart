import 'package:flutter/services.dart' show LogicalKeyboardKey, TextInputAction;
import 'package:flutter_test/flutter_test.dart';
import 'package:group_project_repo/features/auth/models/program.dart';
import 'package:group_project_repo/features/auth/models/user_model.dart';
import 'package:group_project_repo/features/auth/services/auth_service.dart';
import 'package:group_project_repo/features/auth/ui/controller/onboarding_controller.dart';
import 'package:group_project_repo/features/auth/ui/widgets/program_picker.dart';
import 'package:group_project_repo/features/auth/ui/screens/onboarding_screen.dart';
import 'package:group_project_repo/features/auth/ui/widgets/onboarding/identity_step.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

const programs = [
  Program(
    id: 'computer-programming',
    name: 'Computer Programming',
    faculty: 'Faculty of Business and Information Technology',
  ),
  Program(
    id: 'computer-programming-and-analysis',
    name: 'Computer Programming and Analysis',
    faculty: 'Faculty of Business and Information Technology',
  ),
];

class _Auth implements AuthService {
  bool retired = false;
  UserModel? saved;
  String? savedId;
  @override
  Future<void> completeOnboarding(
    UserModel user, {
    required String programId,
  }) async {
    if (retired) throw const ProgramUnavailable();
    savedId = programId;
    saved = user;
  }

  @override
  Future<List<Program>> loadPrograms() async => programs;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'onboarding requires a selection and recovers from a retired program',
    () async {
      final auth = _Auth();
      final form = OnboardingController(
        authService: auth,
        email: 'test@example.test',
      );
      addTearDown(form.dispose);
      form.displayNameController.text = 'Student';
      form.usernameController.text = 'student';
      form.programNameController.text = programs.first.name;
      form.nextStep();
      expect(form.currentStep, 0);
      expect(form.errorMessage, 'Choose a valid program from the list.');
      form.selectProgram(programs.first);
      form.nextStep();
      form.previousStep();
      expect(form.selectedProgram, programs.first);
      form.nextStep();
      form.nextStep();
      auth.retired = true;
      expect(await form.saveProfile(userId: 'id', email: form.email), isFalse);
      expect(form.currentStep, 0);
      expect(form.selectedProgram, isNull);
      expect(form.usernameController.text, 'student');
      auth.retired = false;
      form.programNameController.text = programs.last.name;
      form.selectProgram(programs.last);
      expect(await form.saveProfile(userId: 'id', email: form.email), isTrue);
      expect(auth.savedId, programs.last.id);
      expect(auth.saved!.programName, programs.last.name);
    },
  );

  testWidgets(
    'Continue stays on Identity until the student selects a suggestion',
    (tester) async {
      await tester.pumpWidget(
        ShadApp(
          theme: ShadThemeData(
            brightness: Brightness.light,
            colorScheme: const ShadZincColorScheme.light(),
            textTheme: ShadTextTheme(family: 'Ahem'),
          ),
          home: OnboardingScreen(
            authService: _Auth(),
            userId: 'student',
            email: 'test@example.test',
          ),
        ),
      );
      final fields = find.descendant(
        of: find.byType(IdentityStep),
        matching: find.byType(EditableText),
      );
      await tester.enterText(fields.at(1), 'Student');
      await tester.enterText(fields.at(2), 'student');
      for (final query in ['', 'gibberish', 'Computer Programming']) {
        await tester.ensureVisible(fields.last);
        await tester.enterText(fields.last, query);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
        expect(
          find.text('Choose a valid program from the list.'),
          findsOneWidget,
        );
        expect(find.text('Step 1 of 3'), findsOneWidget);
      }
      await tester.ensureVisible(fields.last);
      await tester.enterText(fields.last, 'compute');
      await tester.pumpAndSettle();
      await tester.tap(find.text(programs.first.name));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Step 2 of 3'), findsOneWidget);
    },
  );

  testWidgets(
    'picker retries the same query, supports keyboard selection and clears edited choices',
    (tester) async {
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = const FakeViewPadding(bottom: 224);
      addTearDown(tester.view.resetViewInsets);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final text = TextEditingController();
      addTearDown(text.dispose);
      Program? selected;
      var fail = true;
      await tester.pumpWidget(
        ShadApp(
          darkTheme: ShadThemeData(
            brightness: Brightness.dark,
            colorScheme: const ShadZincColorScheme.dark(),
            textTheme: ShadTextTheme(family: 'Ahem'),
          ),
          themeMode: ThemeMode.dark,
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: ProgramPicker(
                label: 'Program',
                controller: text,
                enabled: true,
                loadPrograms: () async {
                  if (fail) throw StateError('offline');
                  return programs;
                },
                onSelection: (value) => selected = value,
              ),
            ),
          ),
        ),
      );
      final field = find.byType(EditableText);
      await tester.enterText(field, 'comp');
      await tester.pumpAndSettle();
      expect(find.text('Retry'), findsOneWidget);
      fail = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text(programs.last.name), findsOneWidget);
      expect(
        tester.getBottomLeft(find.text(programs.last.name)).dy,
        lessThanOrEqualTo(tester.getTopLeft(field).dy),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text(programs.last.name), findsNothing);
      await tester.enterText(field, 'compute');
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(selected, programs.last);
      await tester.enterText(field, 'unknown program');
      await tester.pumpAndSettle();
      expect(selected, isNull);
      expect(find.textContaining('No programs found'), findsOneWidget);
    },
  );
}
