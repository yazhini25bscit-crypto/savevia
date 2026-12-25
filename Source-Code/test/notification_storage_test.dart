import 'package:flutter_test/flutter_test.dart';
import 'package:savevia/core/services/local_notification_service.dart';
import 'package:savevia/data/models/notification_settings.dart';
import 'package:savevia/data/repositories/gov_service_repository.dart';
import 'package:savevia/data/repositories/notification_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('NotificationStorage & LocalNotificationService', () {
    test('persists notification settings and reminder history', () async {
      SharedPreferences.setMockInitialValues({});
      const storage = NotificationStorage();

      final initialSettings = await storage.loadSettings();
      expect(initialSettings.enabled, isTrue);
      expect(initialSettings.formattedTime, '9:00 AM');

      final updatedSettings = initialSettings.copyWith(
        enabled: false,
        reminderHour: 18,
        reminderMinute: 30,
        permissionGranted: true,
      );
      await storage.saveSettings(updatedSettings);

      final reloadedSettings = await storage.loadSettings();
      expect(reloadedSettings.enabled, isFalse);
      expect(reloadedSettings.formattedTime, '6:30 PM');
      expect(reloadedSettings.permissionGranted, isTrue);

      final initialHistory = await storage.loadHistory();
      expect(initialHistory.length, 4);

      final cleared = initialHistory.map((n) => n.copyWith(isRead: true)).toList();
      await storage.saveHistory(cleared);
      final reloadedHistory = await storage.loadHistory();
      expect(reloadedHistory.every((n) => n.isRead), isTrue);
    });

    test('creates pending document preview notification when docs remain unchecked', () async {
      final service = LocalNotificationService(enablePlugin: false);
      final entry = await service.sendReminderPreview(
        settings: const NotificationSettings(),
        savedServices: [GovServiceRepository.services.first],
        checklistProgress: const {},
        applications: GovServiceRepository.initialApplications,
      );
      expect(entry.titleEn, contains('Pending Documents'));
    });
  });
}
