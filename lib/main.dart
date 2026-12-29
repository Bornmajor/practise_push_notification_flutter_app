import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:practise_push_notification_flutter_app/local_notification_service.dart';
import 'package:practise_push_notification_flutter_app/notification_service.dart';
import 'package:practise_push_notification_flutter_app/registration_screen.dart';

Future<void> main() async {
  // Lets Flutter talk to native code before runApp().
  WidgetsFlutterBinding.ensureInitialized();

  // Must finish before any other Firebase call.
  // On Android the settings come from google-services.json.
  final app = await Firebase.initializeApp();

  // Confirms which Firebase project the app is using.
  debugPrint('Firebase connected: ${app.options.projectId}');

  // After Firebase, because it listens to Firebase Messaging.
  final localNotifications = LocalNotificationService();
  await localNotifications.initialize();

  // Create the real service here and pass it down to the screens.
  runApp(
    MyApp(
      service: NotificationService(),
      localNotifications: localNotifications,
    ),
  );
}

/// The root widget: sets the theme and the first screen.
class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.service,
    required this.localNotifications,
  });

  /// Handed on to the screens that need notifications.
  final NotificationService service;

  /// Handed on to the screens that show notifications themselves.
  final LocalNotificationService localNotifications;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Push Notifications Practice',
      theme: ThemeData(
        // Builds the whole color palette from one color.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      // The first screen the user sees.
      home: RegistrationScreen(
        service: service,
        localNotifications: localNotifications,
      ),
    );
  }
}
