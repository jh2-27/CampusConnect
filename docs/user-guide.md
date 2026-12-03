# User guide

CampusConnect helps signed-in students organize informal campus activities and connect with other students. It does not book facilities or confirm that a space is available.

## Create an account and profile

1. Choose **Sign Up** and register with an email address and password.
2. Complete the three profile steps:
   - **Identity:** display name, username, and program/major.
   - **About:** optional avatar and short bio.
   - **Socials:** optional Instagram, GitHub, and Discord handles.
3. Finish onboarding to enter the app.

Usernames are used to find students. They must be available; username matching is case-insensitive. A username can also be added or changed from the Friends screen if the profile could not be published.

## Navigate the app

The bottom navigation contains five areas:

| Area | What it is for |
| --- | --- |
| **Home** | Home dashboard and activity highlights. |
| **Events** | Browse, search, filter, and open activities. |
| **Facilities** | Browse active campus facilities and their activities. |
| **Friends** | Find students, handle requests, and view accepted friends. |
| **Notifications** | Review event invitations, event updates, and incoming friend requests. |

The create-event button is available from the signed-in app.

## Find and join an activity

1. Open **Events**.
2. Search by activity title, description, or type. Choose a category or **Today** filter to narrow the results.
3. Open an activity to see its organizer, facility, start time, duration, capacity, and participants.
4. Choose **Join event** if the activity is still open and the selected start time does not conflict with another activity you joined. The app prevents duplicate joins and joining an event you organize.
5. To leave, return to its details and choose **Leave event**.

Capacity and membership are updated together in a Firestore transaction. The activity becomes full when it reaches capacity and reopens if a participant leaves.

## Create and manage an activity

Choose the create-event button and provide:

- A title and description.
- An event type: Study, Sports, Social, Gaming, Club, or Fitness.
- An active facility.
- A future start date and time.
- Duration in minutes and maximum participants.

The creator becomes the organizer. Organizers can edit an upcoming activity's date/time or description, invite confirmed friends while the activity is open, remove participants, or delete the activity. Changes to time or description appear in joined participants' Notifications inbox.

An event invitation is not a reservation. The recipient can open it and join the activity or decline the invitation. Joining still checks capacity and schedule conflicts.

## Find and manage friends

1. Open **Friends** and choose **Find friends**.
2. Search for a student's username.
3. Send a request, or accept an incoming request from the profile/search result.
4. Use **Requests** to accept or decline incoming requests, or withdraw requests you sent.
5. Use **My friends** to view accepted friends, open their profile, or remove a friend.

Friend profiles show the discoverable student information. Bio and social handles are shared with the profile owner and accepted friends.

## Notifications and meetup connections

Notifications include:

- Event invitations from confirmed friends.
- Event time or description updates for activities you joined.
- Incoming friend requests.

Open an item to navigate to the related activity or friend requests. Opening an item marks it read. **Clear notifications** hides items up to the clear time; it does not delete the underlying activity or friend request. The navigation icon indicates unread items.

After an activity has ended, its organizer and participants can use **Connect after the meetup**. Participants may opt in to let other people from that meetup find their profile, and can hide it again. The organizer is shown as visible for that meetup.

## Settings and profile

Open **Settings** to choose **Light**, **Dark**, or **System** appearance and to show or hide bottom-navigation labels. These choices are stored locally on the device. Use the profile/sign-out controls to review the signed-in account or sign out.

## Known limitations

- Activities are student-organized; verify facility access and availability independently.
- Notifications are in-app only; operating-system push notifications are not configured.
- The app needs network access to Firebase for sign-in and live data.

