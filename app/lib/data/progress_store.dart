import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'progress.dart';

/// Where the progress text is kept. Tests replace this with memory.
abstract interface class ProgressStore {
  Future<String?> read();
  Future<void> write(String text);

  /// Keeps an unreadable save, so it is not overwritten without a trace.
  Future<void> keepBroken(String text);
}

class BrowserProgressStore implements ProgressStore {
  final _prefs = SharedPreferencesAsync();

  @override
  Future<String?> read() => _prefs.getString('progress');

  @override
  Future<void> write(String text) => _prefs.setString('progress', text);

  @override
  Future<void> keepBroken(String text) =>
      _prefs.setString('progress_broken', text);
}

/// Never throws: without a readable save the game starts fresh.
Future<Progress> loadProgress(ProgressStore store) async {
  try {
    final text = await store.read();
    if (text == null) return const Progress();
    try {
      final json = jsonDecode(text);
      if (json is Map<String, dynamic>) return Progress.fromJson(json);
    } on FormatException catch (error) {
      debugPrint('Broken save: $error');
    }
    await store.keepBroken(text);
  } catch (error) {
    debugPrint('Saved progress unavailable: $error');
  }
  return const Progress();
}
