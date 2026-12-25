import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_notification.dart';
import '../models/notification_settings.dart';

/// Persists notification preferences and notification history across restarts.
class NotificationStorage {
  const NotificationStorage();

  static const String settingsKey = 'savevia_notification_settings';
  static const String historyKey = 'savevia_notification_history';

  Future<NotificationSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(settingsKey);
    if (raw == null || raw.isEmpty) {
      return const NotificationSettings();
    }
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      return const NotificationSettings();
    }
    return NotificationSettings.fromJson(decoded);
  }

  Future<void> saveSettings(NotificationSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(settingsKey, jsonEncode(settings.toJson()));
  }

  Future<List<AppNotification>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(historyKey);
    if (raw == null) {
      final seeded = [...NotificationSeed.items];
      await saveHistory(seeded);
      return seeded;
    }
    if (raw.isEmpty) return [];

    final decoded = jsonDecode(raw);
    if (decoded is! List) return [...NotificationSeed.items];

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(AppNotification.fromJson)
        .toList();
  }

  Future<void> saveHistory(List<AppNotification> history) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      historyKey,
      jsonEncode(history.map((n) => n.toJson()).toList()),
    );
  }
}
