import 'package:material_ui/material_ui.dart';

/// Categories of automatic citizen notifications in Savevia.
enum NotificationCategory {
  dailyReminder,
  savedUpdate,
  pendingDocs,
  deadline;

  String label(bool isTamil) {
    switch (this) {
      case NotificationCategory.dailyReminder:
        return isTamil ? 'தினசரி நினைவூட்டல்' : 'Daily Reminder';
      case NotificationCategory.savedUpdate:
        return isTamil ? 'சேமித்த திட்ட தகவல்' : 'Saved Update';
      case NotificationCategory.pendingDocs:
        return isTamil ? 'நிலுவை ஆவணங்கள்' : 'Pending Docs';
      case NotificationCategory.deadline:
        return isTamil ? 'சரிபார்ப்பு & காலக்கெடு' : 'Deadline Alert';
    }
  }

  IconData get icon {
    switch (this) {
      case NotificationCategory.dailyReminder:
        return Icons.notifications_active_rounded;
      case NotificationCategory.savedUpdate:
        return Icons.bookmark_added_rounded;
      case NotificationCategory.pendingDocs:
        return Icons.checklist_rtl_rounded;
      case NotificationCategory.deadline:
        return Icons.event_available_rounded;
    }
  }
}

/// Bilingual civic notification item stored in Notification History.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.titleEn,
    required this.titleTa,
    required this.bodyEn,
    required this.bodyTa,
    required this.timeEn,
    required this.timeTa,
    required this.icon,
    this.category = NotificationCategory.savedUpdate,
    this.isGreen = false,
    this.isRead = false,
  });

  final String id;
  final String titleEn;
  final String titleTa;
  final String bodyEn;
  final String bodyTa;
  final String timeEn;
  final String timeTa;
  final IconData icon;
  final NotificationCategory category;
  final bool isGreen;
  final bool isRead;

  String title(bool isTamil) => isTamil ? titleTa : titleEn;
  String body(bool isTamil) => isTamil ? bodyTa : bodyEn;
  String time(bool isTamil) => isTamil ? timeTa : timeEn;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      titleEn: titleEn,
      titleTa: titleTa,
      bodyEn: bodyEn,
      bodyTa: bodyTa,
      timeEn: timeEn,
      timeTa: timeTa,
      icon: icon,
      category: category,
      isGreen: isGreen,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'titleEn': titleEn,
        'titleTa': titleTa,
        'bodyEn': bodyEn,
        'bodyTa': bodyTa,
        'timeEn': timeEn,
        'timeTa': timeTa,
        'category': category.name,
        'isGreen': isGreen,
        'isRead': isRead,
      };

  static AppNotification fromJson(Map<String, dynamic> json) {
    final categoryName = json['category'] as String? ?? 'savedUpdate';
    final category = NotificationCategory.values.firstWhere(
      (c) => c.name == categoryName,
      orElse: () => NotificationCategory.savedUpdate,
    );
    return AppNotification(
      id: json['id'] as String? ?? '',
      titleEn: json['titleEn'] as String? ?? '',
      titleTa: json['titleTa'] as String? ?? '',
      bodyEn: json['bodyEn'] as String? ?? '',
      bodyTa: json['bodyTa'] as String? ?? '',
      timeEn: json['timeEn'] as String? ?? '',
      timeTa: json['timeTa'] as String? ?? '',
      icon: category.icon,
      category: category,
      isGreen: json['isGreen'] as bool? ?? false,
      isRead: json['isRead'] as bool? ?? false,
    );
  }
}

/// Default bilingual notifications seeding Notification History on first launch.
abstract final class NotificationSeed {
  static const List<AppNotification> items = [
    AppNotification(
      id: 'notif_deadline_1',
      titleEn: 'Verified Certificate Deadline',
      titleTa: 'சரிபார்க்கப்பட்ட சான்றிதழ் காலக்கெடு',
      bodyEn: 'Ref SAV-TN-2026-8412 is approved. Download before 31 Dec 2026.',
      bodyTa: 'குறிப்பு SAV-TN-2026-8412 அங்கீகரிக்கப்பட்டது. டிச 31க்குள் பதிவிறக்கவும்.',
      timeEn: '10m ago',
      timeTa: '10 நிமி முன்',
      icon: Icons.event_available_rounded,
      category: NotificationCategory.deadline,
      isGreen: true,
    ),
    AppNotification(
      id: 'notif_pending_2',
      titleEn: 'Pending Checklist Documents',
      titleTa: 'நிலுவையில் உள்ள ஆவணங்கள்',
      bodyEn: 'Complete your Aadhaar & Sale Deed checklist for Patta & Chitta.',
      bodyTa: 'பட்டா மற்றும் சிட்டாவிற்கான ஆதார் & பத்திர ஆவணங்களை முடிக்கவும்.',
      timeEn: '1h ago',
      timeTa: '1 மணி முன்',
      icon: Icons.checklist_rtl_rounded,
      category: NotificationCategory.pendingDocs,
    ),
    AppNotification(
      id: 'notif_saved_3',
      titleEn: 'Saved Scheme Update',
      titleTa: 'சேமித்த திட்டப் புதுப்பிப்பு',
      bodyEn: 'Community & Income Certificate portal verified on 18 Dec 2026.',
      bodyTa: 'சாதி மற்றும் வருமானச் சான்றிதழ் தளம் 18 டிச 2026 அன்று சரிபார்க்கப்பட்டது.',
      timeEn: '2h ago',
      timeTa: '2 மணி முன்',
      icon: Icons.bookmark_added_rounded,
      category: NotificationCategory.savedUpdate,
      isGreen: true,
    ),
    AppNotification(
      id: 'notif_daily_4',
      titleEn: 'Daily Scheme Reminder',
      titleTa: 'தினசரி திட்ட நினைவூட்டல்',
      bodyEn: 'Check new Education, Agriculture & Women welfare schemes today.',
      bodyTa: 'இன்று புதிய கல்வி, விவசாயம் & மகளிர் நலத்திட்டங்களைப் பாருங்கள்.',
      timeEn: 'Yesterday',
      timeTa: 'நேற்று',
      icon: Icons.notifications_active_rounded,
      category: NotificationCategory.dailyReminder,
    ),
  ];
}
