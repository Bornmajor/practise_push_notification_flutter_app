import 'package:flutter/material.dart';
import 'package:practise_push_notification_flutter_app/message_store.dart';

/// Lists the messages the background handler saved.
class SavedMessages extends StatefulWidget {
  const SavedMessages({super.key, required this.store});

  final MessageStore store;

  @override
  State<SavedMessages> createState() => _SavedMessagesState();
}

class _SavedMessagesState extends State<SavedMessages> {
  late final AppLifecycleListener _lifecycle;
  List<Map<String, dynamic>> _messages = [];

  @override
  void initState() {
    super.initState();
    // The background isolate can't call setState here, so read the storage
    // again each time the user comes back to the app.
    _lifecycle = AppLifecycleListener(onResume: _load);
    _load();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final messages = await widget.store.load();
    if (!mounted) return;
    setState(() {
      _messages = messages;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Saved in background: ${_messages.length}'),
        for (final message in _messages) Text('${message['data']}'),
      ],
    );
  }
}
