import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/gov_service.dart';
import 'animated_entry.dart';

/// Horizontal card representing a citizen's bookmarked/saved scheme on Home.
class SavedSchemeCard extends StatelessWidget {
  const SavedSchemeCard({
    super.key,
    required this.service,
    required this.isTamil,
    required this.onTap,
    required this.onRemoveBookmark,
  });

  final GovService service;
  final bool isTamil;
  final VoidCallback onTap;
  final VoidCallback onRemoveBookmark;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradient = service.usesGreenAccent
        ? AppColors.greenGradient
        : AppColors.tealBlendGradient;

    return PressableScaleCard(
      onTap: onTap,
      child: Container(
        width: 248,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.pureWhite,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? AppColors.darkCardBorder : AppColors.cardBorder,
          ),
          boxShadow: isDark
              ? null
              : const [
                  BoxShadow(
                    color: Color(0x0D0A3D91),
                    blurRadius: 12,
                    offset: Offset(0, 5),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    service.icon,
                    color: AppColors.pureWhite,
                    size: 20,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: onRemoveBookmark,
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(
                    Icons.bookmark_rounded,
                    color: AppColors.primaryGreen,
                    size: 22,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              service.title(isTamil),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.textPrimary,
                height: 1.25,
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.primaryBlue.withValues(alpha: 0.18)
                          : AppColors.skyBlueTint,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      service.duration(isTamil),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.primaryGreen.withValues(alpha: 0.18)
                          : AppColors.mintTint,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      service.fee(isTamil),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
