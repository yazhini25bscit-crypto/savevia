import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/gov_service.dart';
import 'gov_service_repository.dart';

/// Persists tracked citizen applications and progress states across restarts.
class ApplicationStorage {
  const ApplicationStorage();

  static const String storageKey = 'savevia_tracked_applications';

  /// Loads tracked applications, seeding initial defaults on first launch.
  Future<List<ServiceApplication>> loadApplications() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null) {
      final seeded = [...GovServiceRepository.initialApplications];
      await saveApplications(seeded);
      return seeded;
    }
    if (raw.isEmpty) return [];

    final decoded = jsonDecode(raw);
    if (decoded is! List) return [...GovServiceRepository.initialApplications];

    return decoded
        .whereType<Map<String, dynamic>>()
        .map((item) {
          final serviceId = item['serviceId'] as String? ?? '';
          final icon = GovServiceRepository.services
              .where((s) => s.id == serviceId)
              .map((s) => s.icon)
              .firstOrNull;
          return ServiceApplication.fromJson(
            item,
            icon: icon ?? Icons.assignment_rounded,
          );
        })
        .toList();
  }

  /// Saves all tracked applications to persistent storage.
  Future<void> saveApplications(List<ServiceApplication> applications) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(applications.map((a) => a.toJson()).toList());
    await prefs.setString(storageKey, encoded);
  }
}
