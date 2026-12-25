import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_language.dart';

/// Compact animated pill for switching between English and Tamil.
class LanguageTogglePill extends StatelessWidget {
  const LanguageTogglePill({
    super.key,
    required this.language,
    required this.onChanged,
    this.onGradient = false,
  });

  final AppLanguage language;
  final ValueChanged<AppLanguage> onChanged;
  final bool onGradient;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = onGradient
        ? AppColors.pureWhite.withValues(alpha: 0.16)
        : (isDark ? AppColors.darkSurface : AppColors.skyBlueTint);
    final borderColor = onGradient
        ? AppColors.pureWhite.withValues(alpha: 0.35)
        : (isDark ? AppColors.darkCardBorder : AppColors.cardBorder);

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: AppLanguage.values.map((lang) {
          final selected = lang == language;
          return GestureDetector(
            onTap: () => onChanged(lang),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: selected
                    ? (onGradient ? null : AppColors.blueGradient)
                    : null,
                color: selected && onGradient ? AppColors.pureWhite : null,
              ),
              child: Text(
                lang.shortLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? (onGradient ? AppColors.deepBlue : AppColors.pureWhite)
                      : (onGradient
                          ? AppColors.pureWhite.withValues(alpha: 0.9)
                          : (isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textSecondary)),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
