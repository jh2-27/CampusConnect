# Development guide

## Requirements

- Flutter SDK with the Dart version allowed by `pubspec.yaml` (`^3.14.0`).
- Android or iOS toolchain/device for the target platform.
- A Firebase project configured for the selected platform.
- Firebase CLI for rule deployment and emulator tests.
- Node.js with built-in `fetch` support (Node.js 18 or later) for the Firestore Rules test.

## Run locally

From the repository root:

```shell
flutter pub get
flutter run
```

The app loads Firebase configuration from `lib/firebase_options.dart`. If building for a platform that has not been configured, run `flutterfire configure` and select that platform. For Firebase setup and facility data, see the [Firebase guide](firebase.md).

## Validate changes

Run the relevant checks before submitting:

```shell
flutter analyze
flutter test
```

To check formatting without rewriting files:

```shell
dart format --set-exit-if-changed lib test
```

The Flutter suite covers widget navigation, event editing, labels, and social models. Firestore Rules behavior is tested separately with emulators:

```shell
firebase emulators:exec --only auth,firestore --project demo-campusconnect "node --test test/firestore_social_rules.cjs"
```

The emulator command requires the Firebase CLI and Node.js. The test script is self-contained and does not use an npm package manifest.

## Code organization and conventions

- Put feature code under `lib/features/<feature>/`; keep shared routing, theme, constants, and navigation in `lib/core/`.
- Follow the existing `model` / `repository` / optional `service` / `ui` organization in each feature.
- Keep Firestore reads, writes, and transactions in repositories. Put input/domain validation in existing service/controller layers rather than duplicating checks in widgets.
- Preserve `Stream`-based updates for data that changes across signed-in sessions.
- Keep access control in `firestore.rules`; UI visibility or client validation alone is not authorization.
- Add focused tests for new behavior, especially transaction/rule changes and user-visible navigation.
- Update the relevant guide whenever user workflows, collections, rules, indexes, setup, or test commands change.

## Troubleshooting

| Symptom | Check |
| --- | --- |
| Sign-in or startup fails | Confirm the selected platform is configured in `lib/firebase_options.dart`, Authentication is enabled, and the device can reach Firebase. |
| Permission denied in Firestore | Confirm the app is using the intended Firebase project and deploy the reviewed `firestore.rules`. Do not loosen rules as a shortcut. |
| No facilities appear when creating an event | Add valid documents to `facilities` and set `isActive` to `true`. |
| A query asks for an index | Add the suggested composite index to `firestore.indexes.json` and deploy indexes. |
| Username is unavailable | Usernames are normalized for case-insensitive uniqueness; choose another value. |
| Emulator Rules test fails to start | Confirm Firebase CLI and Node.js are installed and that the command includes both `auth` and `firestore` emulators. |

## Related documentation

- [User guide](user-guide.md)
- [Architecture](architecture.md)
- [Firebase and Firestore](firebase.md)

