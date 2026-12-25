import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_language.dart';
import '../../core/localization/app_strings.dart';
import '../../data/models/app_notification.dart';
import '../../data/models/notification_settings.dart';
import '../widgets/animated_entry.dart';
import '../widgets/gradient_primary_button.dart';
import '../widgets/language_toggle_pill.dart';

/// Full Notification Center with History log and Reminder Settings.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.strings,
    required this.language,
    required this.onLanguageChanged,
    required this.notifications,
    required this.settings,
    required this.onSettingsChanged,
    required this.onRequestPermission,
    required this.onMarkAllRead,
    required this.onClearHistory,
    required this.onSendSampleAlert,
    this.initialSettingsTab = false,
  });

  final AppStrings strings;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final List<AppNotification> notifications;
  final NotificationSettings settings;
  final ValueChanged<NotificationSettings> onSettingsChanged;
  final Future<bool> Function() onRequestPermission;
  final VoidCallback onMarkAllRead;
  final VoidCallback onClearHistory;
  final Future<AppNotification> Function() onSendSampleAlert;
  final bool initialSettingsTab;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late bool _showSettings = widget.initialSettingsTab;
  late AppLanguage _currentLanguage = widget.language;
  late NotificationSettings _settings = widget.settings;
  late List<AppNotification> _history = [...widget.notifications];

  void _updateSettings(NotificationSettings next) {
    setState(() => _settings = next);
    widget.onSettingsChanged(next);
  }

  Future<void> _handleRequestPermission() async {
    final granted = await widget.onRequestPermission();
    if (!mounted) return;
    _updateSettings(_settings.copyWith(permissionGranted: granted));
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: _settings.reminderHour,
        minute: _settings.reminderMinute,
      ),
    );
    if (!mounted || picked == null) return;
    _updateSettings(
      _settings.copyWith(
        reminderHour: picked.hour,
        reminderMinute: picked.minute,
      ),
    );
  }

  Future<void> _handleSendSample() async {
    final created = await widget.onSendSampleAlert();
    if (!mounted) return;
    setState(() {
      _history = [created, ..._history];
      _showSettings = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(_currentLanguage);
    final isTamil = strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
            decoration: const BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: IconButton.styleFrom(
                          backgroundColor:
                              AppColors.pureWhite.withValues(alpha: 0.16),
                          foregroundColor: AppColors.pureWhite,
                        ),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          strings.notificationsTitle,
                          style: const TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      LanguageTogglePill(
                        language: _currentLanguage,
                        onChanged: (lang) {
                          setState(() => _currentLanguage = lang);
                          widget.onLanguageChanged(lang);
                        },
                        onGradient: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.pureWhite.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _SegmentButton(
                            label: strings.notificationHistoryTab,
                            icon: Icons.history_rounded,
                            selected: !_showSettings,
                            onTap: () => setState(() => _showSettings = false),
                          ),
                        ),
                        Expanded(
                          child: _SegmentButton(
                            label: strings.reminderSettingsTab,
                            icon: Icons.tune_rounded,
                            selected: _showSettings,
                            onTap: () => setState(() => _showSettings = true),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 660),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: _showSettings
                      ? _buildSettingsTab(strings, isDark)
                      : _buildHistoryTab(strings, isTamil, isDark),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryTab(AppStrings strings, bool isTamil, bool isDark) {
    return ListView(
      key: const ValueKey('notif_history'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        if (_history.isNotEmpty)
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 4,
            children: [
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _history =
                        _history.map((n) => n.copyWith(isRead: true)).toList();
                  });
                  widget.onMarkAllRead();
                },
                icon: const Icon(Icons.done_all_rounded, size: 17),
                label: Text(strings.markAllRead),
              ),
              TextButton.icon(
                onPressed: () {
                  setState(() => _history.clear());
                  widget.onClearHistory();
                },
                icon: const Icon(Icons.delete_sweep_outlined, size: 17),
                label: Text(strings.clearHistoryLabel),
              ),
            ],
          ),
        if (_history.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 40),
            child: Center(
              child: Text(
                strings.noNotificationHistory,
                style: TextStyle(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
              ),
            ),
          )
        else
          ...List.generate(_history.length, (index) {
            final item = _history[index];
            final accent =
                item.isGreen ? AppColors.primaryGreen : AppColors.primaryBlue;
            final bg = isDark
                ? accent.withValues(alpha: 0.16)
                : (item.isGreen ? AppColors.mintTint : AppColors.skyBlueTint);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AnimatedEntry(
                delayMs: index * 45,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(item.icon, color: accent, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: bg,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        item.category.label(isTamil),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: accent,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    item.time(isTamil),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item.title(isTamil),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                item.body(isTamil),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  height: 1.35,
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildSettingsTab(AppStrings strings, bool isDark) {
    return ListView(
      key: const ValueKey('notif_settings'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Card(
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: _settings.permissionGranted
                    ? AppColors.mintTint
                    : AppColors.skyBlueTint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _settings.permissionGranted
                    ? Icons.notifications_active_rounded
                    : Icons.notification_important_outlined,
                color: _settings.permissionGranted
                    ? AppColors.primaryGreen
                    : AppColors.primaryBlue,
              ),
            ),
            title: Text(
              strings.permissionStatusLabel,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              _settings.permissionGranted
                  ? strings.permissionGrantedLabel
                  : strings.enableNotificationsSub,
              style: TextStyle(
                fontSize: 12,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
            ),
            trailing: _settings.permissionGranted
                ? const Icon(
                    Icons.verified_rounded,
                    color: AppColors.primaryGreen,
                  )
                : FilledButton(
                    onPressed: _handleRequestPermission,
                    child: Text(strings.permissionActionLabel),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: Text(
                  strings.enableNotificationsLabel,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  strings.enableNotificationsSub,
                  style: const TextStyle(fontSize: 12),
                ),
                value: _settings.enabled,
                activeThumbColor: AppColors.primaryGreen,
                onChanged: (val) =>
                    _updateSettings(_settings.copyWith(enabled: val)),
              ),
              const Divider(height: 1),
              ListTile(
                enabled: _settings.enabled,
                onTap: _settings.enabled ? _pickReminderTime : null,
                leading: const Icon(
                  Icons.access_time_rounded,
                  color: AppColors.primaryBlue,
                ),
                title: Text(
                  strings.reminderTimeLabel,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkBackground
                        : AppColors.skyBlueTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _settings.formattedTimeLocalized(strings.isTamil),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: Text(strings.dailyRemindersLabel),
                value: _settings.enabled && _settings.dailySchemeReminders,
                activeThumbColor: AppColors.primaryGreen,
                onChanged: _settings.enabled
                    ? (val) => _updateSettings(
                          _settings.copyWith(dailySchemeReminders: val),
                        )
                    : null,
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: Text(strings.savedUpdatesLabel),
                value: _settings.enabled && _settings.savedSchemeUpdates,
                activeThumbColor: AppColors.primaryGreen,
                onChanged: _settings.enabled
                    ? (val) => _updateSettings(
                          _settings.copyWith(savedSchemeUpdates: val),
                        )
                    : null,
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: Text(strings.pendingDocsLabel),
                value: _settings.enabled && _settings.pendingDocumentAlerts,
                activeThumbColor: AppColors.primaryGreen,
                onChanged: _settings.enabled
                    ? (val) => _updateSettings(
                          _settings.copyWith(pendingDocumentAlerts: val),
                        )
                    : null,
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: Text(strings.deadlineAlertsLabel),
                value: _settings.enabled && _settings.deadlineAlerts,
                activeThumbColor: AppColors.primaryGreen,
                onChanged: _settings.enabled
                    ? (val) => _updateSettings(
                          _settings.copyWith(deadlineAlerts: val),
                        )
                    : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        GradientPrimaryButton(
          label: strings.sendSampleAlert,
          icon: Icons.send_to_mobile_rounded,
          gradient: AppColors.greenGradient,
          onPressed: _handleSendSample,
        ),
      ],
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.pureWhite : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? AppColors.deepBlue : AppColors.pureWhite,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selected ? AppColors.deepBlue : AppColors.pureWhite,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
