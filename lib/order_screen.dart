import 'package:flutter/material.dart';

/// The page a notification opens.
class OrderScreen extends StatelessWidget {
  const OrderScreen({super.key, required this.orderId});

  /// Comes from the route, for example 123 in /orders/123.
  final String orderId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order details')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.local_shipping, size: 64),
            const SizedBox(height: 16),
            Text(
              'Order $orderId',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            // A real app would load the order from the backend by its ID.
            const Text('Opened by order ID'),
          ],
        ),
      ),
    );
  }
}
