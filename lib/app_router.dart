import 'package:go_router/go_router.dart';
import 'package:practise_push_notification_flutter_app/local_notification_service.dart';
import 'package:practise_push_notification_flutter_app/message_store.dart';
import 'package:practise_push_notification_flutter_app/notification_service.dart';
import 'package:practise_push_notification_flutter_app/order_screen.dart';
import 'package:practise_push_notification_flutter_app/registration_screen.dart';

/// Creates the app's routes. Call once, from main().
GoRouter createRouter({
  required NotificationService service,
  required LocalNotificationService localNotifications,
  required MessageStore messageStore,
  String initialLocation = '/',
}) {
  return GoRouter(
    // The first page. Different when a notification started the app.
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => RegistrationScreen(
          service: service,
          localNotifications: localNotifications,
          messageStore: messageStore,
        ),
        routes: [
          // Nested under '/', so Back from an order goes to the home page.
          GoRoute(
            path: 'orders/:id',
            builder: (context, state) =>
                OrderScreen(orderId: state.pathParameters['id']!),
          ),
        ],
      ),
    ],
  );
}

/// Turns notification data into a route, or null if we don't recognise it.
String? routeFromNotification(Map<String, dynamic> data) {
  final orderId = data['orderId'];

  // Never trust the payload: only build routes the app knows.
  if (data['type'] != 'order' || orderId is! String || orderId.isEmpty) {
    return null;
  }
  return '/orders/${Uri.encodeComponent(orderId)}';
}
