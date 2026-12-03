# CampusConnect

CampusConnect is a Flutter app for students to discover and organize informal activities around campus, and to connect with other students. Activities and social data are backed by Firebase Authentication and Cloud Firestore.

CampusConnect is **not** a facility booking app. Creating or joining an activity does not reserve a space or guarantee that a facility is available.

## Features

- Sign up and sign in with email and password, then complete a student profile.
- Browse activities, search by title, description, or type, and filter by category or date.
- Create activities at active facilities, view details, and join or leave activities.
- Let organizers update an activity's time or description, remove participants, or delete the activity.
- Find students by username; send, accept, decline, or withdraw friend requests, and remove accepted friends.
- View an in-app notification inbox for event invitations, friend requests, and activity updates. Invitations can be accepted or declined; notifications can be marked read or cleared.
- Browse campus facilities and view their activity listings.
- Choose light, dark, or system appearance and show or hide bottom-navigation labels. These preferences are saved on the device.

The signed-in navigation contains **Home**, **Events**, **Facilities**, **Friends**, and **Notifications**. The app uses the ShadZinc light/dark theme.

## Documentation

- [User guide](docs/user-guide.md) — how to use the app's main screens and workflows.
- [Architecture](docs/architecture.md) — app startup, feature boundaries, data flow, and state handling.
- [Firebase guide](docs/firebase.md) — Firestore collections, rules, indexes, and emulator checks.
- [Development guide](docs/development.md) — local setup, validation commands, conventions, and troubleshooting.

## Technology

- Flutter and Dart
- Firebase Authentication
- Cloud Firestore
- `shadcn_ui` components and Shared Preferences for local display settings

## Getting started

### Prerequisites

- Flutter SDK and Dart SDK compatible with the constraints in `pubspec.yaml`
- A configured Android or iOS device/emulator
- A Firebase project with Authentication and Cloud Firestore enabled
- Firebase CLI for deploying Firestore configuration or running emulator tests

### Configure Firebase

1. Create or select a Firebase project.
2. In Firebase Authentication, enable the **Email/Password** sign-in provider. Create a Cloud Firestore database.
3. Install and authenticate the Firebase CLI, and install FlutterFire CLI if needed:

   ```shell
   firebase login
   dart pub global activate flutterfire_cli
   ```

4. From the repository root, configure the Firebase apps for the platforms you intend to run:

   ```shell
   flutterfire configure
   ```

   This generates or updates `lib/firebase_options.dart` and the platform-specific Firebase configuration. Use the configuration for your team's authorized Firebase project; never commit service-account credentials or other server-side secrets.

5. Select the Firebase project for Firebase CLI operations, then review and deploy the checked-in Firestore rules and indexes:

   ```shell
   firebase use --add
   firebase deploy --only firestore:rules,firestore:indexes
   ```

   The deployed configuration is specified by `firebase.json`, `firestore.rules`, and `firestore.indexes.json`. Use restrictive rules; do not deploy open test-mode rules.

6. Add the campus locations to the `facilities` collection. Each document needs `name`, `description`, `location`, `facilityType`, and `isActive` fields; set `isActive` to `true` for locations that should be available when creating activities. `imageUrl` is optional. No facility seed script is included in this repository.

### Install and run

From the repository root:

```shell
flutter pub get
flutter run
```

The app initializes Firebase using `lib/firebase_options.dart`. Ensure those options point to the Firebase project configured for your environment.

## Validation

Run the Flutter tests:

```shell
flutter test
```

The Firestore security-rule tests use the Firebase Authentication and Firestore emulators. With Node.js and Firebase CLI installed, run:

```shell
firebase emulators:exec --only auth,firestore --project demo-campusconnect "node --test test/firestore_social_rules.cjs"
```

`firebase.json` configures the emulator ports. This command uses a demo project ID and runs the rules tests against emulators rather than a live project.

## Project layout

```text
lib/
  core/          Shared routing, theme, constants, and navigation widgets
  features/      Authentication, events, facilities, friends, home,
                 notifications, profile, and settings
  main.dart      Firebase initialization and service setup
test/            Flutter widget and model tests
firestore.rules  Firestore access-control rules
```

## Data and privacy

The app stores student profiles, activities and participation, friend requests and friendships, and inbox notifications in Cloud Firestore. The signed-in user's Firebase UID is used to scope user-owned data. Firestore Security Rules—not UI checks—must enforce access control. The checked-in rules and emulator tests should be reviewed whenever the data model or access behavior changes.
See the [Firebase guide](docs/firebase.md) for collection details and access boundaries.

## Limitations

- Activities are student-organized; users must confirm facility access and availability independently.
- Notifications are displayed in the app inbox; this project does not configure operating-system push notifications.
- The app requires a correctly configured Firebase project for authentication and live data.
