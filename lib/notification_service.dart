import 'package:firebase_messaging/firebase_messaging.dart';

/// Keeps Firebase Messaging in one place, so the UI never calls it directly.
/// This also lets tests replace it with a fake.
class NotificationService {
  /// Asks the user for notification permission and returns their answer.
  Future<AuthorizationStatus> requestPermission() async {
    // Shows the system prompt on Android 13+ if the user hasn't decided yet.
    final settings = await FirebaseMessaging.instance.requestPermission();

    // For example: authorized, denied or deniedPermanently.
    return settings.authorizationStatus;
  }

  /// Fires with this installation's ID each time FCM registration completes.
  Stream<String> get onRegistered => FirebaseMessaging.instance.onRegistered;

  /// Starts FCM registration. The ID is not returned here: it arrives through
  /// [onRegistered].
  Future<void> register() {
    return FirebaseMessaging.instance.register();
  }
}
