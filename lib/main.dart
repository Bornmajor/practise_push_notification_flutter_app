import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:practise_push_notification_flutter_app/app_router.dart';
import 'package:practise_push_notification_flutter_app/local_notification_service.dart';
import 'package:practise_push_notification_flutter_app/message_store.dart';
import 'package:practise_push_notification_flutter_app/notification_service.dart';

/// Runs when a message arrives while the app is in the background or closed.
// Keeps this function in release builds, because only native code calls it.
@pragma('vm:entry-point')
Future<void> onBackgroundMessage(RemoteMessage message) async {
  // This runs in a separate isolate, so Firebase must start again here.
  await Firebase.initializeApp();
  debugPrint('Background message: ${message.messageId}');

  // Without an ID we can't detect duplicates, so don't save it.
  final id = message.messageId;
  if (id == null) return;

  // Wait for the save: Android may stop this isolate once we return.
  await MessageStore().save(id: id, data: message.data);
}

Future<void> main() async {
  // Lets Flutter talk to native code before runApp().
  WidgetsFlutterBinding.ensureInitialized();

  // Must finish before any other Firebase call.
  // On Android the settings come from google-services.json.
  final app = await Firebase.initializeApp();

  // Confirms which Firebase project the app is using.
  debugPrint('Firebase connected: ${app.options.projectId}');

  // Tells Firebase which function to run for background messages.
  FirebaseMessaging.onBackgroundMessage(onBackgroundMessage);

  final localNotifications = LocalNotificationService();

  // CLOSED: the notification that started the app, or null for a normal launch.
  // Firebase knows about pushes shown by the system. The local plugin knows
  // about banners shown by our own code.
  final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
  final launchData =
      initialMessage?.data ?? await localNotifications.getLaunchData();
  final initialRoute = launchData == null
      ? null
      : routeFromNotification(launchData);

  final router = createRouter(
    service: NotificationService(),
    localNotifications: localNotifications,
    messageStore: MessageStore(),
    initialLocation: initialRoute ?? '/',
  );

  // Used for every tap while the app is already running.
  void openFromNotification(Map<String, dynamic> data) {
    final route = routeFromNotification(data);
    if (route != null) router.go(route);
  }

  // BACKGROUND: the user tapped a push shown by the system.
  FirebaseMessaging.onMessageOpenedApp.listen(
    (message) => openFromNotification(message.data),
  );

  // FOREGROUND: the user tapped a banner shown by our own code.
  await localNotifications.initialize(onTap: openFromNotification);

  runApp(MyApp(router: router));
}

/// The root widget: sets the theme and connects the router.
class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.router});

  /// Decides which page is shown.
  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Push Notifications Practice',
      theme: ThemeData(
        // Builds the whole color palette from one color.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      // Replaces `home`: the router picks the first page.
      routerConfig: router,
    );
  }
}
