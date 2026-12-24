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
| 2 | Permission and FCM token | `feature/fcm-token` | Next |
| 3 | Foreground, background and terminated handling | `feature/message-handling` | Planned |
| 4 | Local notifications and channels | `feature/local-notifications` | Planned |
| 5 | Tap navigation | `feature/notification-navigation` | Planned |
| 6 | Small backend sender | `feature/backend-sender` | Planned |

## Part 1: Firebase setup

**Goal:** connect the Android app to a Firebase project, so that later parts can
request an FCM token and receive messages.

What was done:

- Changed the app ID to `com.bornmajor.practise_push_notification_flutter_app`.
  Firebase identifies an Android app by this ID.
- Added the `firebase_core` and `firebase_messaging` packages.
- Added `android/app/google-services.json` and the Google Services Gradle plugin,
  which turns that file into Android resources at build time.
- Called `Firebase.initializeApp()` in `lib/main.dart` before `runApp()`.

**Result:** the app runs on a physical Android 13 phone and logs
`Firebase connected: <project-id>`. This shows that the configuration loaded. It
does not show that push works yet; getting a token in part 2 is the next check.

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
