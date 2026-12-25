import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists per-scheme document checklist completion state automatically.
class ChecklistStorage {
  const ChecklistStorage();

  static const String storageKey = 'savevia_document_checklist_progress';

  /// Loads saved document indices keyed by scheme ID.
  Future<Map<String, Set<int>>> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) {
      return {};
    }
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      return {};
    }
    final result = <String, Set<int>>{};
    for (final entry in decoded.entries) {
      final value = entry.value;
      if (value is List) {
        result[entry.key] = value.whereType<int>().toSet();
      }
    }
    return result;
  }

  /// Saves the entire per-scheme checklist completion map to persistent storage.
  Future<void> saveProgress(Map<String, Set<int>> progress) async {
    final prefs = await SharedPreferences.getInstance();
    final serializable = <String, List<int>>{};
    for (final entry in progress.entries) {
      if (entry.value.isNotEmpty) {
        final sorted = entry.value.toList()..sort();
        serializable[entry.key] = sorted;
      }
    }
    await prefs.setString(storageKey, jsonEncode(serializable));
  }
}
