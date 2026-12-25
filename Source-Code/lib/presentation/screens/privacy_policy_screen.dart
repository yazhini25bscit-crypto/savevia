import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_language.dart';
import '../../core/localization/app_strings.dart';
import '../widgets/animated_entry.dart';
import '../widgets/language_toggle_pill.dart';

/// Bilingual Privacy Policy screen detailing Savevia's on-device storage and security.
class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({
    super.key,
    required this.strings,
    required this.language,
    required this.onLanguageChanged,
  });

  final AppStrings strings;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  late AppLanguage _currentLanguage = widget.language;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(_currentLanguage);
    final isTamil = strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final sections = [
      (
        icon: Icons.storage_rounded,
        isGreen: false,
        title: isTamil ? '1. உள்ளூர் தரவு சேமிப்பு' : '1. On-Device Data Storage',
        body: isTamil
            ? 'சேவியா உங்கள் சேமித்த திட்டங்கள், ஆவணப் பட்டியல், விண்ணப்ப நிலை மற்றும் விருப்பங்களை உங்கள் சாதனத்திலுள்ள SQLite தரவுத்தளத்தில் ஆஃப்லைனில் சேமிக்கிறது.'
            : 'Savevia stores your saved schemes, document checklists, tracked application drafts, and language/theme preferences locally on your device using SQLite and local preferences.',
      ),
      (
        icon: Icons.lock_rounded,
        isGreen: true,
        title: isTamil ? '2. கடவுச்சொல் & கணக்கு பாதுகாப்பு' : '2. Password & Account Security',
        body: isTamil
            ? 'உங்கள் கடவுச்சொல் சாதாரண உரையாகச் சேமிக்கப்படாது. ஒவ்வொரு கணக்கிற்கும் தனிப்பட்ட Random Salt மற்றும் HMAC-SHA256 ஹாஷ் மூலம் பாதுகாக்கப்படுகிறது.'
            : 'Plaintext passwords are never stored. Every registered account uses a cryptographically random 16-byte salt with iterated HMAC-SHA256 hashing and constant-time verification.',
      ),
      (
        icon: Icons.notifications_active_rounded,
        isGreen: false,
        title: isTamil ? '3. அறிவிப்பு அனுமதிகள்' : '3. Local Notification Permissions',
        body: isTamil
            ? 'அறிவிப்பு அனுமதி தினசரி திட்ட நினைவூட்டல்கள், நிலுவை ஆவணங்கள் மற்றும் காலக்கெடு எச்சரிக்கைகளுக்காக மட்டுமே பயன்படுத்தப்படுகிறது. மூன்றாம் தரப்பு கண்காணிப்பு இல்லை.'
            : 'Notification permission is used solely to deliver local scheme reminders, pending document alerts, and verified application deadline notifications. Zero third-party ad tracking is used.',
      ),
      (
        icon: Icons.account_balance_rounded,
        isGreen: true,
        title: isTamil ? '4. அதிகாரப்பூர்வ அரசு தளங்கள்' : '4. Official Government Portals',
        body: isTamil
            ? 'அனைத்து திட்ட விவரங்களும் .gov.in / .tn.gov.in அதிகாரப்பூர்வ தளங்களிலிருந்து சரிபார்க்கப்படுகின்றன. இறுதி விண்ணப்பச் சமர்ப்பிப்பு அந்தந்த அரசு தளங்களில் நடைபெறும்.'
            : 'Scheme eligibility, benefits, and checklists are curated from official .gov.in and .tn.gov.in portals. Official applications are submitted directly on the respective government portals.',
      ),
    ];

    return Scaffold(
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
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
                          strings.privacyPolicyTitle,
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
                  const SizedBox(height: 10),
                  Text(
                    strings.privacyPolicySub,
                    style: TextStyle(
                      color: AppColors.pureWhite.withValues(alpha: 0.88),
                      fontSize: 13,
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
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                  itemCount: sections.length,
                  itemBuilder: (context, index) {
                    final sec = sections[index];
                    final accent = sec.isGreen
                        ? AppColors.primaryGreen
                        : AppColors.primaryBlue;
                    final tint = isDark
                        ? accent.withValues(alpha: 0.18)
                        : (sec.isGreen
                            ? AppColors.mintTint
                            : AppColors.skyBlueTint);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: AnimatedEntry(
                        delayMs: index * 55,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: tint,
                                        borderRadius: BorderRadius.circular(11),
                                      ),
                                      child: Icon(
                                        sec.icon,
                                        color: accent,
                                        size: 19,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        sec.title,
                                        style: TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w800,
                                          color: isDark
                                              ? AppColors.darkTextPrimary
                                              : AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  sec.body,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    height: 1.45,
                                    color: isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
