import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../../data/models/app_notification.dart';
import '../../data/models/gov_service.dart';
import '../../data/models/notification_settings.dart';

/// Schedules and displays local notifications (working when app is closed on Android).
class LocalNotificationService {
  LocalNotificationService({this.enablePlugin = true});

  final bool enablePlugin;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const String _channelId = 'savevia_civic_reminders';
  static const String _channelName = 'Savevia Scheme Reminders';
  static const String _channelDesc =
      'Daily scheme reminders, saved updates, pending docs, and deadlines';

  static const int dailyReminderId = 1001;
  static const int savedUpdateId = 1002;
  static const int pendingDocsId = 1003;
  static const int deadlineId = 1004;
  static const int testAlertId = 1099;

  bool get _supportsScheduling =>
      enablePlugin &&
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  NotificationDetails get _defaultDetails => const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      );

  Future<void> initialize() async {
    if (_initialized || !enablePlugin) return;
    try {
      tz.initializeTimeZones();
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
      } catch (_) {
        // Fallback to default local timezone if unavailable.
      }
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const settings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
      );
      await _plugin.initialize(settings: settings);
      _initialized = true;
    } on MissingPluginException {
      _initialized = false;
    } catch (_) {
      _initialized = false;
    }
  }

  /// Requests OS notification permission (Android 13+ / iOS).
  Future<bool> requestPermission() async {
    if (!enablePlugin) return true;
    await initialize();
    try {
      if (defaultTargetPlatform == TargetPlatform.android && !kIsWeb) {
        final androidImpl = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final granted = await androidImpl?.requestNotificationsPermission();
        return granted ?? true;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS && !kIsWeb) {
        final iosImpl = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        final granted = await iosImpl?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
      return true;
    } on MissingPluginException {
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Synchronizes background scheduled notifications according to user settings.
  Future<void> syncSchedules({
    required NotificationSettings settings,
    required List<GovService> savedServices,
    required Map<String, Set<int>> checklistProgress,
    required List<ServiceApplication> applications,
    required bool isTamil,
  }) async {
    if (!_supportsScheduling) return;
    await initialize();
    if (!_initialized) return;

    try {
      await _plugin.cancelAll();
      if (!settings.enabled) return;

      final scheduledAt = _nextInstanceOfTime(
        settings.reminderHour,
        settings.reminderMinute,
      );

      if (settings.dailySchemeReminders) {
        await _plugin.zonedSchedule(
          id: dailyReminderId,
          title: isTamil
              ? 'சேவியா தினசரி திட்ட நினைவூட்டல்'
              : 'Savevia Daily Scheme Reminder',
          body: isTamil
              ? 'புதிய அரசு நலத்திட்டங்கள் & சான்றிதழ் சேவைகளைப் பாருங்கள்.'
              : 'Explore eligible government schemes and updates today.',
          scheduledDate: scheduledAt,
          notificationDetails: _defaultDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
          payload: 'daily_reminder',
        );
      }

      if (settings.savedSchemeUpdates && savedServices.isNotEmpty) {
        await _plugin.zonedSchedule(
          id: savedUpdateId,
          title: isTamil
              ? 'சேமித்த திட்டப் புதுப்பிப்பு'
              : 'Saved Scheme Update',
          body: isTamil
              ? '${savedServices.first.titleTa} — சமீபத்திய விவரங்கள் சரிபார்க்கப்பட்டன.'
              : '${savedServices.first.titleEn} — verified portal details available.',
          scheduledDate: scheduledAt.add(const Duration(minutes: 5)),
          notificationDetails: _defaultDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
          payload: savedServices.first.id,
        );
      }

      if (settings.pendingDocumentAlerts) {
        final pending = _countPendingDocuments(savedServices, checklistProgress);
        if (pending > 0) {
          await _plugin.zonedSchedule(
            id: pendingDocsId,
            title: isTamil
                ? 'நிலுவை ஆவண நினைவூட்டல்'
                : 'Pending Documents Alert',
            body: isTamil
                ? 'சேமித்த திட்டங்களுக்கு $pending ஆவணங்கள் இன்னும் தயாராகவில்லை.'
                : '$pending checklist documents still pending for your saved schemes.',
            scheduledDate: scheduledAt.add(const Duration(minutes: 10)),
            notificationDetails: _defaultDetails,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            matchDateTimeComponents: DateTimeComponents.time,
            payload: 'pending_docs',
          );
        }
      }

      if (settings.deadlineAlerts && applications.isNotEmpty) {
        final activeApp = applications.first;
        await _plugin.zonedSchedule(
          id: deadlineId,
          title: isTamil
              ? 'சரிபார்க்கப்பட்ட விண்ணப்ப காலக்கெடு'
              : 'Verified Application Deadline',
          body: isTamil
              ? '${activeApp.referenceId}: ${activeApp.titleTa} நிலையைச் சரிபார்க்கவும்.'
              : '${activeApp.referenceId}: review ${activeApp.titleEn} status & deadline.',
          scheduledDate: scheduledAt.add(const Duration(minutes: 15)),
          notificationDetails: _defaultDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
          payload: activeApp.referenceId,
        );
      }
    } on MissingPluginException {
      // Safe no-op in headless widget test environment.
    } catch (_) {
      // Ignore scheduling errors on unsupported emulators/desktop hosts.
    }
  }

  /// Displays an immediate test notification (and returns a history entry).
  Future<AppNotification> sendReminderPreview({
    required NotificationSettings settings,
    required List<GovService> savedServices,
    required Map<String, Set<int>> checklistProgress,
    required List<ServiceApplication> applications,
    bool isTamil = false,
  }) async {
    final pendingCount =
        _countPendingDocuments(savedServices, checklistProgress);
    final entry = pendingCount > 0
        ? AppNotification(
            id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
            titleEn: 'Pending Documents Reminder',
            titleTa: 'நிலுவை ஆவண நினைவூட்டல்',
            bodyEn:
                '$pendingCount documents remain unchecked across your saved schemes.',
            bodyTa:
                'சேமித்த திட்டங்களில் $pendingCount ஆவணங்கள் நிலுவையில் உள்ளன.',
            timeEn: 'Just now',
            timeTa: 'இப்போது',
            icon: NotificationCategory.pendingDocs.icon,
            category: NotificationCategory.pendingDocs,
          )
        : AppNotification(
            id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
            titleEn: 'Daily Scheme Reminder',
            titleTa: 'தினசரி திட்ட நினைவூட்டல்',
            bodyEn:
                'Scheduled daily for ${settings.formattedTime} • ${applications.length} tracked applications.',
            bodyTa:
                'தினமும் ${settings.formattedTimeLocalized(true)} • ${applications.length} விண்ணப்பங்கள் கண்காணிக்கப்படுகின்றன.',
            timeEn: 'Just now',
            timeTa: 'இப்போது',
            icon: NotificationCategory.dailyReminder.icon,
            category: NotificationCategory.dailyReminder,
            isGreen: true,
          );

    if (enablePlugin && settings.enabled) {
      await initialize();
      if (_initialized) {
        try {
          await _plugin.show(
            id: testAlertId,
            title: isTamil ? entry.titleTa : entry.titleEn,
            body: isTamil ? entry.bodyTa : entry.bodyEn,
            notificationDetails: _defaultDetails,
          );
        } on MissingPluginException {
          // Safe no-op in headless widget tests.
        } catch (_) {}
      }
    }
    return entry;
  }

  int _countPendingDocuments(
    List<GovService> savedServices,
    Map<String, Set<int>> checklistProgress,
  ) {
    var pending = 0;
    for (final s in savedServices) {
      final total = s.documentsEn.length;
      final done = (checklistProgress[s.id] ?? const <int>{})
          .where((idx) => idx < total)
          .length;
      pending += (total - done).clamp(0, total);
    }
    return pending;
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
