import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_language.dart';
import '../../core/localization/app_strings.dart';
import '../../data/models/citizen_user.dart';
import '../widgets/animated_entry.dart';
import '../widgets/language_toggle_pill.dart';

/// Citizen profile & preferences screen with Tamil/English and Light/Dark toggles.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.strings,
    required this.language,
    required this.onLanguageChanged,
    required this.user,
    required this.isDarkMode,
    required this.onThemeModeChanged,
    required this.savedCount,
    required this.onOpenSavedSchemes,
    required this.onOpenNotificationSettings,
    required this.onOpenHelpFaq,
    required this.onOpenPrivacyPolicy,
    required this.onEditProfile,
    required this.onReplayOnboarding,
    required this.onSignOut,
  });

  final AppStrings strings;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final CitizenUser user;
  final bool isDarkMode;
  final ValueChanged<bool> onThemeModeChanged;
  final int savedCount;
  final VoidCallback onOpenSavedSchemes;
  final VoidCallback onOpenNotificationSettings;
  final VoidCallback onOpenHelpFaq;
  final VoidCallback onOpenPrivacyPolicy;
  final VoidCallback onEditProfile;
  final VoidCallback onReplayOnboarding;
  final VoidCallback onSignOut;

  Future<void> _confirmSignOut(BuildContext context) async {
    if (user.isGuest) {
      onSignOut();
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.logoutConfirmTitle),
        content: Text(strings.logoutConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.cancelLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(strings.logoutLabel),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      onSignOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Text(
            strings.profileTitle,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          AnimatedEntry(
            delayMs: 60,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: BorderRadius.circular(22),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x240A3D91),
                    blurRadius: 16,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: AppColors.pureWhite.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.pureWhite.withValues(alpha: 0.45),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: AppColors.pureWhite,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.isGuest ? strings.guestTitle : user.fullName,
                          style: const TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              user.isGuest
                                  ? Icons.explore_outlined
                                  : Icons.verified_rounded,
                              color: const Color(0xFF86EFAC),
                              size: 15,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                user.isGuest
                                    ? strings.guestModeBadge
                                    : '${strings.verifiedCitizen} • ${user.contact}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.pureWhite.withValues(alpha: 0.9),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (!user.isGuest)
                    IconButton(
                      onPressed: onEditProfile,
                      tooltip: strings.editDetailsTitle,
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.16),
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 20),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            strings.preferencesTitle,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          AnimatedEntry(
            delayMs: 130,
            child: Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const _SettingIcon(
                      icon: Icons.translate_rounded,
                      isGreen: false,
                    ),
                    title: Text(
                      strings.languageSetting,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(language.displayName),
                    trailing: LanguageTogglePill(
                      language: language,
                      onChanged: onLanguageChanged,
                    ),
                  ),
                  const Divider(height: 1, indent: 68),
                  SwitchListTile(
                    secondary: const _SettingIcon(
                      icon: Icons.dark_mode_rounded,
                      isGreen: true,
                    ),
                    title: Text(
                      strings.darkModeSetting,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    value: isDarkMode,
                    activeThumbColor: AppColors.primaryGreen,
                    onChanged: onThemeModeChanged,
                  ),
                  const Divider(height: 1, indent: 68),
                  ListTile(
                    onTap: onOpenSavedSchemes,
                    leading: const _SettingIcon(
                      icon: Icons.bookmark_rounded,
                      isGreen: false,
                    ),
                    title: Text(
                      strings.savedServicesTitle,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.primaryGreen.withValues(alpha: 0.2)
                            : AppColors.mintTint,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        savedCount.toString(),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                    ),
                  ),
                  const Divider(height: 1, indent: 68),
                  ListTile(
                    onTap: onOpenNotificationSettings,
                    leading: const _SettingIcon(
                      icon: Icons.notifications_active_outlined,
                      isGreen: false,
                    ),
                    title: Text(
                      strings.notificationsTitle,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(strings.enableNotificationsSub),
                    trailing: const Icon(Icons.chevron_right_rounded),
                  ),
                  const Divider(height: 1, indent: 68),
                  if (!user.isGuest) ...[
                    ListTile(
                      onTap: onEditProfile,
                      leading: const _SettingIcon(
                        icon: Icons.edit_outlined,
                        isGreen: true,
                      ),
                      title: Text(
                        strings.editDetailsTitle,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(strings.editDetailsSub),
                      trailing: const Icon(Icons.chevron_right_rounded),
                    ),
                    const Divider(height: 1, indent: 68),
                  ],
                  ListTile(
                    onTap: onOpenHelpFaq,
                    leading: const _SettingIcon(
                      icon: Icons.help_outline_rounded,
                      isGreen: true,
                    ),
                    title: Text(
                      strings.helpFaqTitle,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(strings.helpFaqSubtitle),
                    trailing: const Icon(Icons.chevron_right_rounded),
                  ),
                  const Divider(height: 1, indent: 68),
                  ListTile(
                    onTap: onOpenPrivacyPolicy,
                    leading: const _SettingIcon(
                      icon: Icons.privacy_tip_outlined,
                      isGreen: false,
                    ),
                    title: Text(
                      strings.privacyPolicyTitle,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(strings.privacyPolicySub),
                    trailing: const Icon(Icons.chevron_right_rounded),
                  ),
                  const Divider(height: 1, indent: 68),
                  ListTile(
                    onTap: onReplayOnboarding,
                    leading: const _SettingIcon(
                      icon: Icons.auto_awesome_rounded,
                      isGreen: true,
                    ),
                    title: Text(
                      strings.replayOnboardingTitle,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(strings.replayOnboardingSub),
                    trailing: const Icon(Icons.chevron_right_rounded),
                  ),
                  const Divider(height: 1, indent: 68),
                  ListTile(
                    onTap: () => _confirmSignOut(context),
                    leading: const _SettingIcon(
                      icon: Icons.logout_rounded,
                      isGreen: false,
                    ),
                    title: Text(
                      user.isGuest ? strings.signInInstead : strings.signOut,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          AnimatedEntry(
            delayMs: 200,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: onOpenHelpFaq,
              child: Container(
                padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.mintTint,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark
                      ? AppColors.darkCardBorder
                      : AppColors.primaryGreen.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      gradient: AppColors.greenGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.support_agent_rounded,
                      color: AppColors.pureWhite,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.helpDeskTitle,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          strings.helpDeskSubtitle,
                          style: TextStyle(
                            fontSize: 12.5,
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
        ],
      ),
    );
  }
}

class _SettingIcon extends StatelessWidget {
  const _SettingIcon({
    required this.icon,
    required this.isGreen,
  });

  final IconData icon;
  final bool isGreen;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isGreen ? AppColors.primaryGreen : AppColors.primaryBlue;
    final bg = isDark
        ? fg.withValues(alpha: 0.18)
        : (isGreen ? AppColors.mintTint : AppColors.skyBlueTint);
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: fg, size: 20),
    );
  }
}
