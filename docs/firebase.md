# Firebase and Firestore guide

CampusConnect uses Firebase Authentication for identity and Cloud Firestore for app data. Firebase is initialized in `lib/main.dart` using generated `lib/firebase_options.dart`; the app talks to Firebase through the Flutter SDK and does not use a custom REST backend.

## Project setup

Follow the [Firebase setup steps in the README](../README.md#getting-started). In summary:

1. Create a Firebase project and enable **Email/Password** in Authentication.
2. Create the default Cloud Firestore database.
3. Run `flutterfire configure` for each platform you intend to use.
4. Select the same Firebase project for Firebase CLI operations.
5. Review and deploy `firestore.rules` and `firestore.indexes.json`.
6. Populate the `facilities` collection before creating activities.

Do not use open test-mode rules with real users. The checked-in rule and index paths are declared in `firebase.json`.

## Collections

The following describes the current app's primary documents. Fields are representative; consult the Dart model and repository for parsing and write behavior.

| Collection / path | Important fields | Purpose and access intent |
| --- | --- | --- |
| `programs/{id}` | `name`, `faculty`, `active` | Program catalog, readable after authentication. Import using administrative credentials. |
| `users/{uid}` | `userId`, `displayName`, `username`, `email`, `programName`, optional `photoUrl`, `bio`, `socials`, `createdAt` | Account/profile source. The user can read and update their own account document. |
| `student_profiles/{uid}` | `displayName`, `username`, `usernameKey`, `photoUrl` | Minimal discoverable profile. Signed-in users can look up an individual profile. |
| `usernames/{normalizedUsername}` | `userId` | Username reservation used for case-insensitive lookup and uniqueness. |
| `student_socials/{uid}` | optional `bio`, `handles` | Bio and social handles. Readable by the owner and accepted friends. |
| `facilities/{facilityId}` | `name`, `description`, `location`, `facilityType`, `isActive`, optional `imageUrl` | Campus facility directory. Add documents manually; there is no seed script in this repository. Only active facilities are offered during event creation. |
| `events/{eventId}` | `title`, `description`, `organizerId`, `facilityId`, `startAt`, `eventType`, `eventDuration`, `maxParticipants`, `participantIds`, `status`, `createdAt`, optional `revision` | Activity details and membership list. Signed-in users can read. Organizer edits and membership changes are constrained by rules. |
| `event_participants/{eventId}_{uid}` | `eventId`, `userId` | Membership record used alongside `participantIds`. A participant or event organizer can read it. |
| `event_schedules/{uid}` | `eventIds`, `updatedEventId` | Per-user membership schedule used for conflict checks. The user can read their own schedule; the organizer may remove a participant's schedule entry when managing an event. |
| `friend_requests/{sortedUidPair}` | `senderId`, `receiverId`, `status`, `createdAt`, optional `readAt` | Friend request and response state. `status` can be `pending`, `accepted`, `declined`, or `withdrawn`. |
| `friendships/{sortedUidPair}` | `userIds`, `requestId`, `createdAt` | Accepted relationship between exactly two users. |
| `event_invites/{eventId}~{recipientUid}` | `eventId`, `eventTitle`, `organizerId`, `recipientId`, `friendshipId`, `status`, `createdAt`, `readAt` | Invitations from a confirmed friend to an open activity. |
| `event_notices/{eventId}~{revision}~{recipientUid}` | event metadata, revision, changed-time/description details, `createdAt`, `readAt` | Activity updates delivered to joined participants. |
| `notification_state/{uid}` | `clearedAt` | Per-user inbox clear cutoff. |
| `meetup_connections/{eventId}/students/{uid}` | `visible: true` | Participant opt-in to be discoverable to other meetup members after the event. |

Pair IDs are made by sorting the two user IDs and joining them with `~`. This convention is shared by the client and Firestore Rules; changing it requires updating both.

## Program catalog rollout

The 116 Durham College programs are in `tools/durham_college_programs.csv`. Keep the ID when editing a name or faculty. Set Active to false to retire a program. Removing a CSV row does not delete its Firestore document. Run the importer from the repository root with Python 3:

```shell
python tools/import_programs.py --project YOUR_PROJECT_ID
```

When `FIRESTORE_EMULATOR_HOST` is set, the command writes to that emulator. For a live project it uses a Google Cloud CLI access token or the `GOOGLE_OAUTH_ACCESS_TOKEN` environment variable with Firestore write permission. The batch can be rerun.

Seed the catalog and deploy the read permission for `programs/{id}` before releasing the picker. Students have already signed in when onboarding starts. The picker validates the selection and saves the selected name in the existing private `programName` field.

## Facility documents

Each facility document needs these fields:

```json
{
  "name": "Campus Gym",
  "description": "Recreation and fitness facility",
  "location": "Campus",
  "facilityType": "Gym",
  "isActive": true
}
```

`facilityId` is resolved from the document ID if omitted. `imageUrl` is optional. Every active facility should have a unique document ID and complete required fields; malformed documents may cause facility loading to fail.

## Transactional behavior

- **Join:** checks that the activity is open and upcoming, the user is not the organizer or already joined, capacity remains, and no existing joined activity has the same start minute. It updates the event, schedule, and participant record atomically. A pending invite is accepted as part of the join.
- **Leave/remove/delete:** removes the participant from the event, private schedule, and participant collection. Removing a participant or deleting an event is organizer-only.
- **Edit:** only the organizer can change an upcoming event's start or description. A start-time change checks the organizer's schedule. Joined participants receive event notices in the same transaction.
- **Friend request acceptance:** updates the request and creates the friendship together.
- **Username publishing:** reserves the normalized username and updates the discoverable profile transactionally.
- **Invite:** only the organizer can invite a confirmed friend to an open, upcoming activity. Recipients can accept by joining or decline the invitation.

Schedule conflict checking currently compares start times at minute precision; it is not a duration-overlap detector.

## Security rules and indexes

`firestore.rules` is the authorization source of truth. It scopes private account and schedule documents to their owner; protects social details to the owner/friends; validates event membership, organizer changes, friend relationships, invitations, event notices, and meetup opt-ins. Client-side checks improve feedback but do not replace these rules.

Composite indexes used by notification queries are declared in `firestore.indexes.json`. Deploy rule and index changes together:

```shell
firebase deploy --only firestore:rules,firestore:indexes
```

If Firestore reports a missing index for a new query, add the required index to the checked-in manifest, deploy it, and document the new query.

## Emulator security-rule tests

The rules test creates temporary accounts and exercises allowed and denied multi-user operations against emulators:

```shell
firebase emulators:exec --only auth,firestore --project demo-campusconnect "node --test test/firestore_social_rules.cjs"
```

The command runs the script against the local Auth and Firestore emulators configured in `firebase.json`; it does not validate rules deployed to a live Firebase project. Never replace the demo project ID with a production project for this test.

When changing Firestore behavior, update the model/repository, security rules, emulator test, required indexes, and this document as one change.

