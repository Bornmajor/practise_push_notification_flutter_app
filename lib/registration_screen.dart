import 'dart:async'; // StreamSubscription

import 'package:firebase_messaging/firebase_messaging.dart'; // AuthorizationStatus
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Clipboard
import 'package:practise_push_notification_flutter_app/local_notification_service.dart';
import 'package:practise_push_notification_flutter_app/message_store.dart';
import 'package:practise_push_notification_flutter_app/notification_service.dart';
import 'package:practise_push_notification_flutter_app/saved_messages.dart';

/// Shows the notification permission and this installation's FCM ID.
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({
    super.key,
    required this.service,
    required this.localNotifications,
    required this.messageStore,
  });

  /// Passed in from outside, so tests can use a fake instead of real Firebase.
  final NotificationService service;

  /// Shows notifications from the app itself.
  final LocalNotificationService localNotifications;

  /// Holds the messages saved by the background handler.
  final MessageStore messageStore;

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  // Our connection to the ID stream. Kept so dispose() can cancel it.
  StreamSubscription<String>? _subscription;

  // The user's permission answer. Null until they answer.
  AuthorizationStatus? _permission;

  // The Firebase Installation ID (FID). Null until registration completes.
  String? _fid;

  // The last setup error. Null when nothing has failed.
  String? _error;

  @override
  void initState() {
    super.initState();
    // Listen first, so the ID can't arrive before anyone is listening.
    _subscription = widget.service.onRegistered.listen(_onRegistered);
    // initState can't be async, so the async work is in its own method.
    _setUp();
  }

  @override
  void dispose() {
    // Stop listening, so we don't leak memory or update a closed screen.
    _subscription?.cancel();
    super.dispose();
  }

  /// Runs each time FCM gives us this installation's ID.
  void _onRegistered(String fid) {
    // For practice only: avoid logging IDs in a production app.
    debugPrint('FCM registration ID: $fid');

    // In production, also send the ID to your backend here.
    setState(() {
      _fid = fid;
    });
  }

  /// Asks for permission, then registers this installation with FCM.
  Future<void> _setUp() async {
    // Clear any old error before trying again.
    setState(() {
      _error = null;
    });

    try {
      // Waits here until the user answers the prompt.
      final permission = await widget.service.requestPermission();

      // The screen may have closed while waiting, so check before setState.
      if (!mounted) return;

      setState(() {
        _permission = permission;
      });

      // Register even if permission was denied: data messages can still arrive.
      // The ID comes back through _onRegistered.
      await widget.service.register();
    } catch (error) {
      // The same check is needed here, because this also runs after an await.
      if (!mounted) return;

      setState(() {
        _error = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Local copies let Dart treat these as non-null after a null check.
    final fid = _fid;
    final error = _error;

    return Scaffold(
      // The app bar also keeps the content below the phone's status bar.
      appBar: AppBar(title: const Text('Push notifications')),
      // ListView scrolls if a long error doesn't fit on the screen.
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Shows "asking..." until the user answers.
          Text('Permission: ${_permission?.name ?? 'asking...'}'),
          const SizedBox(height: 16),
          const Text('Registration ID:'),
          // Selectable, so the ID can also be copied by hand.
          SelectableText(fid ?? 'waiting...'),
          const SizedBox(height: 16),
          // Only shown when setup failed.
          if (error != null) Text(error),
          FilledButton(
            // A null onPressed disables the button until there is an ID.
            onPressed: fid == null
                ? null
                : () => Clipboard.setData(ClipboardData(text: fid)),
            child: const Text('Copy ID'),
          ),
          FilledButton(
            // No server, FCM or internet involved.
            onPressed: () => widget.localNotifications.show(
              id: 1,
              title: 'Order shipped',
              body: 'Tap to see order 123.',
              // The same data a backend would send.
              data: {'type': 'order', 'orderId': '123'},
            ),
            child: const Text('Show local notification'),
          ),
          // Runs the whole setup again, for example after a network error.
          TextButton(onPressed: _setUp, child: const Text('Try again')),
          const Divider(),
          SavedMessages(store: widget.messageStore),
        ],
      ),
    );
  }
}
