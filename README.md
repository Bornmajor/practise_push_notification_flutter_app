# Push Notifications Practice (Flutter + FCM)

A small Flutter app for learning how push notifications work, using Firebase
Cloud Messaging (FCM).

## Goals

- Understand how push notifications travel from a backend, through FCM, to a device.
- Handle messages when the app is in the foreground, in the background and terminated.
- Practise what production apps need: permissions, token lifecycle, channels and
  tap navigation.
- Prepare for interview questions on the topic.

## Progress

| Part | Topic | Branch | Status |
|---|---|---|---|
| 1 | Firebase setup | `feature/firebase-setup` | Done |
| 2 | Permission and FCM registration | `feature/fcm-token` | Done |
| 3 | Foreground messages and local notifications | `feature/message-handling` | Done |
| 4 | Background and terminated messages | `feature/background-handler` | Done |
| 5 | Tap navigation | `feature/notification-navigation` | Done |
| 6 | Small backend sender | `feature/backend-sender` | Next |

## Part 1: Firebase setup

**Goal:** connect the Android app to a Firebase project, so that later parts can
register with FCM and receive messages.

What was done:

- Changed the app ID to `com.bornmajor.practise_push_notification_flutter_app`.
  Firebase identifies an Android app by this ID.
- Added the `firebase_core` and `firebase_messaging` packages.
- Added `android/app/google-services.json` and the Google Services Gradle plugin,
  which turns that file into Android resources at build time.
- Called `Firebase.initializeApp()` in `lib/main.dart` before `runApp()`.

**Result:** the app runs on a physical Android 13 phone and logs
`Firebase connected: <project-id>`. This shows that the configuration loaded. It
does not show that push works yet; registering with FCM in part 2 is the next check.

## Part 2: Permission and FCM registration

**Goal:** ask for notification permission and get the ID that a backend uses to
send messages to this installation.

What was done:

- Turned on registration by Firebase Installation ID (FID) in
  `AndroidManifest.xml`. It replaces the deprecated `getToken()` API, which fails
  once this setting is on.
- Added `NotificationService`, which keeps the Firebase Messaging calls in one
  place.
- Added `RegistrationScreen`, which asks for permission, calls `register()` and
  shows the ID that arrives through `onRegistered`.
- Replaced the counter test with one that uses a fake service.

What to remember:

- Permission and registration are separate. An app can register without
  permission, but it cannot show notifications.
- The ID can change, so a production app sends it to the backend each time
  `onRegistered` fires and removes it on logout.

**Result:** on a physical Android 13 phone, permission is granted and FCM returns
an ID.

## Part 3: Foreground messages and local notifications

**Goal:** show a banner for pushes that arrive while the app is open, and let the
app show notifications itself.

Android shows a notification message by itself only when the app is in the
background. In the foreground, the message goes to `FirebaseMessaging.onMessage`
and the app decides what to show.

What was done:

- Added `flutter_local_notifications` and `LocalNotificationService`, which
  creates a high-importance channel and listens to `onMessage`.
- Moved the display code into `show()`, so a push and the app itself can both use
  it. The screen has a button that shows a notification without FCM.
- Set the same channel as Firebase's default in `AndroidManifest.xml`, for pushes
  shown in the background.
- Turned on core library desugaring and set `compileSdk = 37`, which version 23 of
  the package needs.

What to remember:

- A push is triggered by a server. A local notification is triggered by the app
  and needs no server or internet.
- Once a channel exists, the user controls its importance. Changing it in code has
  no effect on an existing channel.
- Reusing a notification ID replaces the earlier notification.

## Part 4: Background and terminated messages

**Goal:** run our own code when a message arrives and the app is not open.

The system shows the notification by itself. The background handler is only for
extra work, such as saving data.

What was done:

- Added `onBackgroundMessage()` in `lib/main.dart`. It is a top-level function,
  because it runs in a separate isolate.
- Added `MessageStore`, which keeps the newest 20 messages with
  `shared_preferences` and skips duplicates.
- Added `SavedMessages`, which reads the storage again when the app resumes.

What to remember:

- The handler and the UI don't share variables, so storage connects them.
- The storage is not encrypted. Don't keep private data in it.
- It suits small lists. Two saves at the same moment could lose one message, so a
  real chat app would use a database.
- A force-stopped app gets no pushes until the user opens it again. Some
  manufacturers' battery managers also stop apps in the background.

**Result:** on a physical Android 13 phone, a push that arrives in the background
is saved and listed when the app opens.

## Part 5: Tap navigation

**Goal:** open the right page when the user taps a notification.

By default, a tap only opens the app. To open a page, the app reads the message
data, for example `{"type": "order", "orderId": "123"}`, and turns it into a route.

| App state | Where the tap arrives |
|---|---|
| Closed, system push | `getInitialMessage()`, used as the router's first location |
| Closed, app's own banner | `getNotificationAppLaunchDetails()`, used the same way |
| Background | `onMessageOpenedApp` |
| Foreground | `onDidReceiveNotificationResponse` of the local notification |

What was done:

- Added `go_router`, with an order page nested under home so that Back works.
- Added `routeFromNotification()`, which accepts only data the app knows.
- Passed the message data through local notifications as their payload.

## Run it

1. Connect an Android phone with USB debugging on, or start an emulator that has
   Google Play.
2. To use your own Firebase project, register an Android app with the ID above
   and replace `android/app/google-services.json`.
3. Run:

   ```sh
   flutter pub get
   flutter run
   ```

Only Android is configured. iOS also needs a Mac, an Apple Developer account and
an APNs key.

## Security

`google-services.json` contains identifiers, not server secrets, but its API key
should be restricted to this app if the repository is public. Never commit a
Firebase **service-account key**: it gives server access to the project.
