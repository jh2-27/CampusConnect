# Architecture

## Application startup

`lib/main.dart` initializes Firebase, creates the repositories and services, loads local display preferences, and passes those dependencies to `CampusConnectApp`.

```text
main()
  ├─ Firebase.initializeApp(DefaultFirebaseOptions)
  ├─ UserRepository + ProgramRepository ── AuthService
  ├─ EventRepository + FacilityRepository ── EventService
  ├─ FriendRepository + UserRepository ── FriendService
  ├─ InviteRepository + NotificationRepository
  └─ ThemeController.load()
```

`CampusConnectApp` observes the Firebase auth session:

```text
Auth session
  ├─ signed out        → LoginScreen
  ├─ signed in, no user profile → OnboardingScreen
  └─ profile ready     → signed-in tabs and routes
```

After a profile is ready, `_SignedInApp` creates a `SignedInState` scoped to that Firebase UID. It coordinates friends, invitations, notification streams, unread state, selected tab, and profile publication. The scope is disposed when the signed-in user changes or signs out.

## Feature boundaries

Feature code lives in `lib/features/<feature>/`:

| Feature | Responsibility |
| --- | --- |
| `auth` | Email/password authentication, private profiles, program catalog, onboarding. |
| `events` | Activity model, repository/service, browse/create/details screens and event widgets. |
| `facilities` | Facility model, Firestore repository, directory and detail screens. |
| `friends` | Discoverable student profiles, requests, friendships, and meetup visibility. |
| `home` | Signed-in dashboard and its controller. |
| `notifications` | Invitation and event-notice repositories, inbox model and screen. |
| `profile` | Signed-in profile screen. |
| `settings` | Theme and navigation-label preferences. |

Shared routing, signed-in state, constants, theme, and navigation widgets live under `lib/core/`.

## Data flow and state

Most feature operations follow this path:

```text
Screen/widget → controller (when needed) → service → repository → Firebase SDK
```

- **Models** convert between typed Dart values and Firestore documents.
- **Repositories** own Firestore queries, transactions, and document writes. Repository constructors accept Firebase instances so code can be tested with substitutes.
- **Services** expose feature operations and apply domain-level validation where appropriate.
- **Screens and widgets** render stream/future state and pass user actions to controllers or services.
- **Controllers** are lightweight `ChangeNotifier` objects used where a screen has multi-step form or theme state; there is no app-wide state-management package.
- **Firestore snapshots** keep activity lists, friends, invitations, and inbox content responsive to changes by other signed-in users.

The main signed-in shell uses a retained tab stack so visited tabs keep their state. The navigation selection and current friend subsection are held by `SignedInState`.

## Important workflows

### Event membership

Joining is performed in a Firestore transaction. It validates organizer identity, existing membership, event status, capacity, start time, and the attendee's schedule. It then updates the event participant list, the attendee's private schedule, and the corresponding participant document together. Leaving and organizer removal/deletion clean up those membership records.

### Friend requests and profiles

Username lookup uses a normalized username reservation. Sending a request and accepting it use transactions so the deterministic pair ID can prevent duplicate relationships. The account document is private; the separate student profile contains the fields used for discovery. Friend-only bio/social details are stored separately and protected by Firestore Rules.

### Notification inbox

The inbox combines Firestore event invitations and event notices with pending incoming friend requests. A per-user notification-state document records the clear time. Read state is stored on the invitation/notice/request; clearing the inbox hides prior items rather than deleting them.

### Local preferences

`ThemeController` reads and writes the theme mode and navigation-label preference through `SharedPreferencesAsync`. These are device settings, not Firestore profile fields.

## Tests

Flutter tests live in `test/`. The Node-based Firestore Rules test is `test/firestore_social_rules.cjs` and exercises authenticated multi-user access against the Firebase Auth and Firestore emulators. See the [development guide](development.md) for commands.

