# CampusConnect

**Find your people. Play together.**

> **Project status:** Initial proposal / planning stage. Features and architecture described below are planned and are not yet implemented.
>
> **Course:** Mobile Development — Flutter Final Group Project  
> **Institution:** Durham College  
> **Team:** Four students (names and group number to be added)

## Overview

CampusConnect is a proposed cross-platform mobile application built with **Flutter** to help students connect for informal recreational activities on campus. Students can discover or create activity meetups at facilities such as the esports arena, gym, and other recreation spaces, then join activities that interest them.

For example, a student looking for two more Valorant players can publish a request specifying the facility, time, and participant limit. Other students can find the post, review its details, and join.

**CampusConnect is not a facility booking or reservation app.** Joining an activity does not reserve equipment, courts, or rooms, and does not guarantee facility availability.

## Problem and Goal

Students may want to participate in recreational activities but have difficulty finding others with similar interests and compatible schedules. CampusConnect aims to make it easy to organize informal campus meetups and discover other students through a single, mobile-friendly platform.

### Project objectives

- Build an interactive, visually appealing Flutter app that adapts to different mobile screen sizes.
- Implement authentication, activity discovery and management, and a basic friends system.
- Use a live cloud database to read, write, and persist application data.
- Demonstrate robust input validation, loading states, and graceful error handling.
- Produce a working Android APK, source code, setup documentation, and a final report.

## Planned Features

### Authentication
- Email/password registration and login using Firebase Authentication.
- Email verification, password reset, and logout.
- A Firestore user profile linked to the authenticated user's Firebase UID.

### Activity discovery and participation
- Browse available activity requests.
- Filter by facility, activity type, date, and time.
- Create an activity with a title, description, facility, date/time, and participant limit.
- View activity details, organizer, and current participants.
- Join or leave an activity; prevent duplicate joins and joining full activities.
- View activities the user created or joined.
- Allow organizers to edit or cancel their own activities.

### Friends and profiles
- Search students by unique username.
- Send, accept, and decline friend requests.
- See and remove friends.
- View basic student profiles and interests.

### Facilities
- Browse supported campus facilities, initially: **Esports Arena**, **Campus Gym**, and **Recreation**.
- View activities associated with a selected facility.

### Settings
- View or edit basic account information.
- Sign out; optional notification and privacy preferences if time permits.

### Out of scope for the initial version
- Facility reservations or bookings.
- Payments.
- One-to-one chat or group messaging.
- Complex recommendations, external maps, or live facility availability.

## Planned Screens

The app will contain **eight main application screens** and **three supporting authentication/profile screens** (11 wireframes in total):

| Screen | Key purpose | Counts toward required core functional screens? |
| --- | --- | --- |
| Home Dashboard | Upcoming activities, suggestions, and shortcuts | Home (required separately) |
| Explore Activities | Browse, search, and filter activities | Yes |
| Create Activity | Post a new recreational meetup | Yes |
| Activity Details | Join/leave and view participants | Yes |
| My Activities | Manage created and joined activities | Yes |
| Friends | Search users and manage friend requests | Yes |
| Facilities | Explore facility-specific activity listings | Yes |
| Settings | Account preferences and logout | Settings (required separately) |
| Login | Sign in | No (authentication) |
| Create Account | Register and verify an account | No (authentication) |
| Student Profile | View student information and add a friend | Supporting screen |

A password-reset flow may be implemented as a separate page or dialog. The Home and Facilities views must provide meaningful functionality rather than duplicate static listings.

## Wireframes and Visual Direction

**Figma wireframes:** [CampusConnect — Durham College Inspired Mobile Wireframes](https://www.figma.com/design/pvVjF74Sq3VcgmWbPoZouq)

The initial Figma file contains 11 editable mobile screen layouts.

The proposed interface uses a **Durham College–inspired** visual style, not an official or endorsed college design system:

| Design token | Proposed color |
| --- | --- |
| Primary green | `#007F45` |
| Dark green | `#005C35` |
| Light green | `#E6F4EB` |
| Background | `#F6F8F7` |

Design priorities: consistent card patterns, legible typography, clear action buttons, intuitive navigation, responsive layouts, and friendly empty/loading/error states. Confirm brand/logo usage rules before using any official college assets.

## Proposed Technology Stack

| Layer | Technology | Use |
| --- | --- | --- |
| Mobile frontend | Flutter / Dart | Android and cross-platform UI |
| Authentication | Firebase Authentication | Email/password accounts |
| Database | Cloud Firestore | Users, activities, participants, friend requests, friendships |
| State management | To be selected | App-level UI and data state |
| Design | Figma | Wireframes and screen planning |
| Delivery | Flutter Android build | Installable `.apk` |

### How Firebase works here

Unlike Strapi, which commonly exposes generated REST endpoints for content types, Firebase offers Flutter SDKs for authentication and Firestore access. The Flutter app can directly read and write authorized Firestore documents using `firebase_auth` and `cloud_firestore`; the team does **not** need to create its own REST API for the core MVP. Firebase Security Rules must still enforce permissions. Cloud Functions are optional for more advanced trusted operations.

## Proposed Firestore Data Model

Illustrative collections (subject to refinement during implementation):

```text
users/{uid}
  displayName
  username
  interests
  createdAt

activities/{activityId}
  title
  description
  facility
  activityType
  startsAt             # Firestore timestamp
  organizerId          # Firebase Auth UID
  maxParticipants
  participantIds       # initial MVP approach
  status               # open / full / cancelled / completed
  createdAt

friendRequests/{requestId}
  senderId
  receiverId
  status               # pending / accepted / declined
  createdAt

friendships/{friendshipId}
  userIds              # two accepted friends
  createdAt
```

Notes:
- Use server timestamps when recording creation times.
- Enforce unique usernames (for example, with a reserved-username document pattern or a trusted server-side operation).
- Use Firestore transactions to enforce participant limits and avoid duplicate joins under concurrent use.
- Use transactions/batched writes for friend-request acceptance and friendship creation, with rules that validate allowed state changes.
- Scope profile, activity, and friendship read/write permissions with Firestore Security Rules. Do not trust UI-only checks.
- Avoid storing passwords or other authentication secrets in Firestore.
- Consider a participant subcollection if the simple `participantIds` approach becomes too limiting.

## Friends and event notifications

The Friends tab supports exact username lookup, requests, and friendship management. Organizers can invite friends from Event Details. The in-app bell shows invites and date, time, or description changes for events the student joined. After a meetup, students can opt into being discoverable to other people from that meetup.

The app publishes the limited student profile when an existing account next signs in. If two legacy accounts have the same normalized username, the first reservation is retained and the other account can choose a new username from Friends.

Run the Dart and Firestore checks locally:

```shell
flutter test --no-pub
firebase emulators:exec --only auth,firestore --project demo-campusconnect "node --test test/firestore_social_rules.cjs"
```

Review the checked-in Firestore rules and indexes against the target project's deployed configuration before release. The new rules keep per-user schedules private. Rescheduling checks the organizer's schedule, and joined attendees receive the updated time. Joining an event still checks the attendee's own schedule.

## Firebase Setup (Planned)

**Prerequisites:** Flutter SDK, Android SDK/emulator or Android device, Google account, and Firebase CLI.

1. Create a project in the [Firebase Console](https://console.firebase.google.com/).
2. Install and log into the Firebase CLI; install FlutterFire CLI:

   ```bash
   firebase login
   dart pub global activate flutterfire_cli
   ```

   If the Firebase CLI is not installed, follow the [official Firebase CLI installation guide](https://firebase.google.com/docs/cli).

3. From the Flutter project folder:

   ```bash
   flutter pub add firebase_core firebase_auth cloud_firestore
   flutterfire configure
   ```

4. Initialize Firebase in `main.dart` using the generated `firebase_options.dart`:

   ```dart
   import 'package:firebase_core/firebase_core.dart';
   import 'firebase_options.dart';

   Future<void> main() async {
     WidgetsFlutterBinding.ensureInitialized();
     await Firebase.initializeApp(
       options: DefaultFirebaseOptions.currentPlatform,
     );
     runApp(const MyApp());
   }
   ```

   Add `import 'package:flutter/material.dart';` and define `MyApp` in the actual app.

5. Enable **Email/Password** under Firebase Authentication → Sign-in method.
6. Create a Cloud Firestore database in an appropriate region.
7. Configure and test restrictive **Firestore Security Rules** before connecting real users. Do not deploy unrestricted test-mode rules.
8. Test signup/login, one activity write, one activity read, data persistence after restart, and failure behavior with no network.

Official guides: [FlutterFire setup](https://firebase.google.com/docs/flutter/setup) · [Firebase Auth](https://firebase.google.com/docs/auth/flutter/start) · [Firestore](https://firebase.google.com/docs/firestore/quickstart) · [Firestore Security Rules](https://firebase.google.com/docs/firestore/security/get-started)

## Primary User Flow

```text
Launch app
   ↓
Sign up / Log in
   ↓
Home Dashboard
   ↓
Explore Activities ── Filter by facility / time / type
   ↓
Open Activity Details
   ↓
Join or Leave → Participant list updates in Firestore

Alternative path: Home → Create Activity → Publish to Firestore
Social path: Friends → Search Username → Send Request → Accept → Friends List
```

**Core demo scenario:** Account A publishes a Valorant meetup. Account B logs in on another device/session, discovers the meetup, and joins it. Account A sees the updated participant count. Both accounts still see the correct data after restarting the app.

## Team Roles

All four members will contribute to actual technical development. Names and individual assignments will be added after the group agrees on task ownership.

| Role | Primary responsibility | Suggested technical contribution |
| --- | --- | --- |
| Project Manager / Developer | Timeline, checkpoints, integration, documentation | Navigation/app shell, integration tests, APK build |
| UI/UX Designer / Frontend Developer | Responsive design, reusable components, navigation | Flutter screen layouts and interactive widgets |
| Backend Developer 1 — Database & Integration | Firebase configuration, data model, access control | Authentication, Firestore repositories, Security Rules |
| Backend Developer 2 — Application Logic & Features | Core behavior, state handling, validation | Join/leave logic, friend requests, error states |

Use Git feature branches, code reviews, shared conventions, and regular integration/testing sessions to avoid merge conflicts.

## Three-Week Development Plan

### Week 1 — Concept approval (15%)
- Finalize the app concept, scope, name, and major user flows.
- Present the Figma wireframes.
- Assign team members and create the Git repository.
- Decide the navigation structure and Firebase data model.
- Get instructor approval.

### Week 2 — 50% development checkpoint (25%)
- Demonstrate at least **four functional screens** with working navigation.
- Configure Firebase and demonstrate a live database connection.
- Show at least one successful Firestore read and write.
- Aim to have authentication and basic activity listing/creation working.
- Have each team member explain and demonstrate their contribution.

### Week 3 — Final demo and submission (60%)
- Complete the planned primary screens and interactions.
- Implement friend requests and friends list.
- Verify data persistence, input validation, security rules, and graceful failure handling.
- Test on multiple screen sizes and a physical Android device.
- Build and install the release APK.
- Prepare screenshots, report, database setup guide, and member reflections.
- Rehearse the live multi-user demo.

## Testing Checklist

- [ ] Register, verify email, sign in, reset password, and log out.
- [ ] Prevent unauthenticated access to protected data.
- [ ] Create an activity and retrieve it in another signed-in session.
- [ ] Filter by facility, activity type, and date/time.
- [ ] Join an activity; prevent duplicate joins and exceeding capacity.
- [ ] Leave an activity; organizer can edit or cancel their own activity.
- [ ] Send, accept, decline, and remove friend connections.
- [ ] Prevent unauthorized changes to another student's profile or activity.
- [ ] Confirm cloud data survives app termination/restart.
- [ ] Show helpful loading, empty, validation, and connection-error states.
- [ ] Test on different device sizes and build/install the APK.

## Deliverables

- [ ] Original Flutter source code (`.dart`) and required assets in a ZIP file.
- [ ] Working Android APK.
- [ ] Firebase/database setup documentation and security-rule deployment instructions.
- [ ] Word or PDF report with cover page, Durham College logo (if permitted), table of contents, app description, annotated screenshots, drawbacks, testing, and individual reflections.
- [ ] In-person app demonstration covering main interactions and live database persistence.

## Risks and Limitations

- **Three-week deadline:** Prioritize the core activity workflow; keep chat and advanced recommendations out of scope.
- **Firebase learning curve:** Validate auth and Firestore CRUD in a small proof of concept early.
- **Concurrent joins:** Use transactions to protect capacity and prevent race conditions.
- **Privacy and misuse:** Minimize stored personal data; design appropriate profile visibility and access rules.
- **Facility accuracy:** Facilities and activities are student-organized; actual access and availability must be confirmed independently.
- **Connectivity:** Firestore is the required live database; show clear network error and retry states even if local caching is enabled.

## Open Decisions

- [ ] Confirm the final app name with the group and instructor.
- [ ] Decide whether all users must verify a college email or whether generic email/password signup is sufficient for the MVP.
- [ ] Confirm which campus facilities and activity types to support.
- [ ] Choose state management and project folder conventions.
- [ ] Decide whether friend search uses exact username only.
- [ ] Confirm acceptable use of Durham College branding/assets.

---

**Disclaimer:** CampusConnect is a proposed student coursework project. It is not an official Durham College service and does not book or guarantee access to campus facilities.
