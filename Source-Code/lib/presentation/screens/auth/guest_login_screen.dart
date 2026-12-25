import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_language.dart';
import '../../../core/localization/app_strings.dart';
import '../../widgets/animated_entry.dart';
import '../../widgets/auth_header_card.dart';
import '../../widgets/gradient_primary_button.dart';

/// Dedicated Guest Access screen explaining available offline scheme features.
class GuestLoginScreen extends StatelessWidget {
  const GuestLoginScreen({
    super.key,
    required this.strings,
    required this.language,
    required this.onLanguageChanged,
    required this.onEnterAsGuest,
    required this.onBackToLogin,
  });

  final AppStrings strings;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final VoidCallback onEnterAsGuest;
  final VoidCallback onBackToLogin;

  @override
  Widget build(BuildContext context) {
    final isTamil = strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final perks = [
      (
        icon: Icons.search_rounded,
        title: isTamil
            ? 'அனைத்து அரசுத் திட்டங்களையும் தேடுங்கள்'
            : 'Browse & search all government schemes',
        isGreen: false,
      ),
      (
        icon: Icons.checklist_rounded,
        title: isTamil
            ? 'தகுதி மற்றும் ஆவணப் பட்டியலைச் சரிபார்க்கவும்'
            : 'Check eligibility & required document checklists',
        isGreen: true,
      ),
      (
        icon: Icons.translate_rounded,
        title: isTamil
            ? 'தமிழ் & ஆங்கிலத்தில் முழுமையாகப் பயன்படுத்தவும்'
            : 'Switch seamlessly between English and Tamil',
        isGreen: false,
      ),
    ];

    return Scaffold(
      body: Column(
        children: [
          AuthHeaderCard(
            title: strings.guestTitle,
            subtitle: strings.guestSubtitle,
            language: language,
            onLanguageChanged: onLanguageChanged,
            onBack: onBackToLogin,
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                  child: AnimatedEntry(
                    child: Column(
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: [
                                Container(
                                  width: 68,
                                  height: 68,
                                  decoration: BoxDecoration(
                                    gradient: AppColors.greenGradient,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Icon(
                                    Icons.explore_rounded,
                                    color: AppColors.pureWhite,
                                    size: 34,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                ...perks.map(
                                  (perk) => Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: perk.isGreen
                                                ? AppColors.mintTint
                                                : AppColors.skyBlueTint,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Icon(
                                            perk.icon,
                                            size: 18,
                                            color: perk.isGreen
                                                ? AppColors.primaryGreen
                                                : AppColors.primaryBlue,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            perk.title,
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w600,
                                              color: isDark
                                                  ? AppColors.darkTextPrimary
                                                  : AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                GradientPrimaryButton(
                                  label: strings.enterAsGuest,
                                  icon: Icons.arrow_forward_rounded,
                                  gradient: AppColors.greenGradient,
                                  onPressed: onEnterAsGuest,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextButton(
                          onPressed: onBackToLogin,
                          child: Text(
                            strings.signInInstead,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
