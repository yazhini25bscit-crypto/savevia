import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_language.dart';
import 'language_toggle_pill.dart';
import 'savevia_logo.dart';

/// Shared Blue-to-Green civic header card for Login, Register, Forgot Password, and Guest screens.
class AuthHeaderCard extends StatelessWidget {
  const AuthHeaderCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.language,
    required this.onLanguageChanged,
    this.onBack,
  });

  final String title;
  final String subtitle;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
      decoration: const BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x240A3D91),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (onBack != null) ...[
                  IconButton(
                    onPressed: onBack,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.pureWhite.withValues(alpha: 0.16),
                      foregroundColor: AppColors.pureWhite,
                    ),
                    icon: const Icon(Icons.arrow_back_rounded, size: 20),
                  ),
                  const SizedBox(width: 10),
                ],
                const SaveviaLogo(size: 46),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Savevia',
                    style: TextStyle(
                      color: AppColors.pureWhite,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                LanguageTogglePill(
                  language: language,
                  onChanged: onLanguageChanged,
                  onGradient: true,
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.pureWhite,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                color: AppColors.pureWhite.withValues(alpha: 0.88),
                fontSize: 13.5,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
