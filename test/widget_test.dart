import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:practise_push_notification_flutter_app/main.dart';
import 'package:practise_push_notification_flutter_app/notification_service.dart';

/// Replaces the real service, so the test needs no Firebase, phone or network.
class FakeNotificationService implements NotificationService {
  // Lets the fake send an ID, like FCM does.
  final _ids = StreamController<String>.broadcast();

  // Pretends the user tapped Allow.
  @override
  Future<AuthorizationStatus> requestPermission() async =>
      AuthorizationStatus.authorized;

  @override
  Stream<String> get onRegistered => _ids.stream;

  // The ID is only sent when the app calls register().
  @override
  Future<void> register() async => _ids.add('test-fid');
}

void main() {
  testWidgets('shows permission and registration ID', (tester) async {
    // Start the app with the fake service.
    await tester.pumpWidget(MyApp(service: FakeNotificationService()));

    // Wait until the async setup has finished and the screen has updated.
    await tester.pumpAndSettle();

    // Both values should now be on screen.
    expect(find.text('Permission: authorized'), findsOneWidget);
    expect(find.text('test-fid'), findsOneWidget);
  });
}
