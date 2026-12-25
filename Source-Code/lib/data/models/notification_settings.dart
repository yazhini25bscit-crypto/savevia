/// User preferences for automatic local scheme notifications and reminders.
class NotificationSettings {
  const NotificationSettings({
    this.enabled = true,
    this.dailySchemeReminders = true,
    this.savedSchemeUpdates = true,
    this.pendingDocumentAlerts = true,
    this.deadlineAlerts = true,
    this.reminderHour = 9,
    this.reminderMinute = 0,
    this.permissionGranted = false,
  });

  final bool enabled;
  final bool dailySchemeReminders;
  final bool savedSchemeUpdates;
  final bool pendingDocumentAlerts;
  final bool deadlineAlerts;
  final int reminderHour;
  final int reminderMinute;
  final bool permissionGranted;

  String get formattedTime => formattedTimeLocalized(false);

  String formattedTimeLocalized(bool isTamil) {
    final period = reminderHour >= 12
        ? (isTamil ? 'மாலை' : 'PM')
        : (isTamil ? 'காலை' : 'AM');
    final hour12 = reminderHour % 12 == 0 ? 12 : reminderHour % 12;
    final minStr = reminderMinute.toString().padLeft(2, '0');
    return isTamil ? '$period $hour12:$minStr' : '$hour12:$minStr $period';
  }

  NotificationSettings copyWith({
    bool? enabled,
    bool? dailySchemeReminders,
    bool? savedSchemeUpdates,
    bool? pendingDocumentAlerts,
    bool? deadlineAlerts,
    int? reminderHour,
    int? reminderMinute,
    bool? permissionGranted,
  }) {
    return NotificationSettings(
      enabled: enabled ?? this.enabled,
      dailySchemeReminders: dailySchemeReminders ?? this.dailySchemeReminders,
      savedSchemeUpdates: savedSchemeUpdates ?? this.savedSchemeUpdates,
      pendingDocumentAlerts:
          pendingDocumentAlerts ?? this.pendingDocumentAlerts,
      deadlineAlerts: deadlineAlerts ?? this.deadlineAlerts,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      permissionGranted: permissionGranted ?? this.permissionGranted,
    );
  }

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'dailySchemeReminders': dailySchemeReminders,
        'savedSchemeUpdates': savedSchemeUpdates,
        'pendingDocumentAlerts': pendingDocumentAlerts,
        'deadlineAlerts': deadlineAlerts,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
        'permissionGranted': permissionGranted,
      };

  static NotificationSettings fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      enabled: json['enabled'] as bool? ?? true,
      dailySchemeReminders: json['dailySchemeReminders'] as bool? ?? true,
      savedSchemeUpdates: json['savedSchemeUpdates'] as bool? ?? true,
      pendingDocumentAlerts: json['pendingDocumentAlerts'] as bool? ?? true,
      deadlineAlerts: json['deadlineAlerts'] as bool? ?? true,
      reminderHour: json['reminderHour'] as int? ?? 9,
      reminderMinute: json['reminderMinute'] as int? ?? 0,
      permissionGranted: json['permissionGranted'] as bool? ?? false,
    );
  }
}
