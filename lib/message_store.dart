import 'dart:convert'; // jsonEncode, jsonDecode

import 'package:shared_preferences/shared_preferences.dart';

/// Saves messages on the phone, so they are still there after a restart.
class MessageStore {
  // The Async version has no cache, so the app sees what the background
  // isolate saved. The older SharedPreferences class could show old data.
  final _prefs = SharedPreferencesAsync();

  static const _key = 'background_messages';

  // This is small storage, so keep only the newest messages.
  static const _maxMessages = 20;

  /// Saves one message, newest first.
  Future<void> save({
    required String id,
    required Map<String, dynamic> data,
  }) async {
    final messages = await load();

    // FCM can deliver the same message twice, so skip one we already have.
    if (messages.any((message) => message['id'] == id)) return;

    messages.insert(0, {'id': id, 'data': data});

    // Storage only holds simple values, so each message becomes text.
    await _prefs.setStringList(
      _key,
      messages.take(_maxMessages).map(jsonEncode).toList(),
    );
  }

  /// Returns the saved messages, newest first.
  Future<List<Map<String, dynamic>>> load() async {
    final saved = await _prefs.getStringList(_key) ?? [];
    return [for (final text in saved) jsonDecode(text) as Map<String, dynamic>];
  }
}
