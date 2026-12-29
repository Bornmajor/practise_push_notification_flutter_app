import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:practise_push_notification_flutter_app/app_router.dart';
import 'package:practise_push_notification_flutter_app/local_notification_service.dart';
import 'package:practise_push_notification_flutter_app/main.dart';
import 'package:practise_push_notification_flutter_app/message_store.dart';
import 'package:practise_push_notification_flutter_app/notification_service.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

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

/// Records what would be shown, instead of using the real plugin.
class FakeLocalNotificationService implements LocalNotificationService {
  final shownData = <Map<String, dynamic>>[];

  @override
  Future<void> initialize({
    required void Function(Map<String, dynamic> data) onTap,
  }) async {}

  @override
  Future<Map<String, dynamic>?> getLaunchData() async => null;

  @override
  Future<void> show({
    required int id,
    String? title,
    String? body,
    Map<String, dynamic> data = const {},
  }) async => shownData.add(data);
}

/// Builds the app with fakes, starting on [initialLocation].
MyApp buildApp({
  FakeLocalNotificationService? localNotifications,
  String initialLocation = '/',
}) {
  return MyApp(
    router: createRouter(
      service: FakeNotificationService(),
      localNotifications: localNotifications ?? FakeLocalNotificationService(),
      messageStore: MessageStore(),
      initialLocation: initialLocation,
    ),
  );
}

void main() {
  // Gives each test its own empty storage, kept in memory.
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('saves newest first, skips duplicates and keeps 20', () async {
    final store = MessageStore();
    for (var i = 1; i <= 25; i++) {
      await store.save(id: '$i', data: {'orderId': '$i'});
    }
    await store.save(id: '25', data: {'orderId': '25'});

    // A new object reads the same storage, like the app after a restart.
    final messages = await MessageStore().load();
    expect(messages.length, 20);
    expect(messages[0]['data'], {'orderId': '25'});
    expect(messages[1]['id'], '24');
  });

  testWidgets('shows saved messages when the app resumes', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();
    expect(find.text('Saved in background: 0'), findsOneWidget);

    // The background handler saves while the app is not visible.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await MessageStore().save(id: 'a', data: {'orderId': '123'});
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('Saved in background: 1'), findsOneWidget);
    expect(find.text('{orderId: 123}'), findsOneWidget);
  });

  test('only known notification data becomes a route', () {
    expect(
      routeFromNotification({'type': 'order', 'orderId': '123'}),
      '/orders/123',
    );
    expect(routeFromNotification({'type': 'unknown', 'orderId': '1'}), isNull);
    expect(routeFromNotification({'type': 'order'}), isNull);
    expect(routeFromNotification({}), isNull);
  });

  testWidgets('starts on the order, and Back goes home', (tester) async {
    // What main() does when a tap starts a closed app.
    await tester.pumpWidget(buildApp(initialLocation: '/orders/123'));
    await tester.pumpAndSettle();
    expect(find.text('Order 123'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Push notifications'), findsOneWidget);
  });

  testWidgets('opens the order while the app is running', (tester) async {
    final app = buildApp();
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    app.router.go('/orders/123');
    await tester.pumpAndSettle();

    expect(find.text('Order 123'), findsOneWidget);
  });

  testWidgets('button shows a local notification', (tester) async {
    final localNotifications = FakeLocalNotificationService();
    await tester.pumpWidget(buildApp(localNotifications: localNotifications));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Show local notification'));

    expect(localNotifications.shownData, [
      {'type': 'order', 'orderId': '123'},
    ]);
  });

  testWidgets('shows permission and registration ID', (tester) async {
    // Start the app with the fake service.
    await tester.pumpWidget(buildApp());

    // Wait until the async setup has finished and the screen has updated.
    await tester.pumpAndSettle();

    // Both values should now be on screen.
    expect(find.text('Permission: authorized'), findsOneWidget);
    expect(find.text('test-fid'), findsOneWidget);
  });
}
