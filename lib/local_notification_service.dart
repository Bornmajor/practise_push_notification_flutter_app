import 'dart:convert'; // jsonEncode, jsonDecode

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Shows notifications from the app, including pushes that arrive while it is
/// open.
class LocalNotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();

  // Android 8+ needs a channel. High importance allows a pop-up banner.
  static const _channel = AndroidNotificationChannel(
    'high_importance_channel', // Must match the ID in AndroidManifest.xml.
    'Important notifications', // The user sees this name in settings.
    description: 'Used for important notifications.',
    importance: Importance.high,
  );

  /// Prepares the plugin and starts listening. Call once, from main().
  ///
  /// [onTap] receives the data of a notification the user tapped.
  Future<void> initialize({
    required void Function(Map<String, dynamic> data) onTap,
  }) async {
    // The small icon used in the status bar.
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(
      settings: settings,
      // Runs when the user taps a notification shown by this class.
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null) onTap(jsonDecode(payload));
      },
    );

    // Create the channel. Safe to repeat: Android keeps the existing one.
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    // Listens for as long as the app runs, so there is no cancel().
    FirebaseMessaging.onMessage.listen(_showMessage);
  }

  /// The data of our own notification, if tapping it started the closed app.
  /// Null for a normal launch.
  Future<Map<String, dynamic>?> getLaunchData() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    final payload = details?.notificationResponse?.payload;

    if (details?.didNotificationLaunchApp != true || payload == null) {
      return null;
    }
    return jsonDecode(payload);
  }

  /// Turns a foreground push into a local notification.
  Future<void> _showMessage(RemoteMessage message) async {
    debugPrint('Foreground message: ${message.messageId}');

    // Null for a data-only message, so there is nothing to show.
    final notification = message.notification;
    if (notification == null) return;

    await show(
      id: message.messageId.hashCode,
      title: notification.title,
      body: notification.body,
      data: message.data, // Keep it, so a tap knows what to open.
    );
  }

  /// Shows a notification. Any code in the app can call this.
  ///
  /// [data] comes back through `onTap` when the user taps it.
  Future<void> show({
    required int id,
    String? title,
    String? body,
    Map<String, dynamic> data = const {},
  }) {
    return _plugin.show(
      id: id, // Using the same ID again replaces the earlier notification.
      title: title,
      body: body,
      payload: jsonEncode(data), // The plugin only carries text.
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high, // For Android 7.1 and older.
        ),
      ),
    );
  }
}
