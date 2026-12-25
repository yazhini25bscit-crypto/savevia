import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/gov_service.dart';
import 'animated_entry.dart';

/// Compact Blue/White/Green category tile displayed on the Home dashboard.
class CategoryTileCard extends StatelessWidget {
  const CategoryTileCard({
    super.key,
    required this.category,
    required this.isTamil,
    required this.countLabel,
    required this.onTap,
  });

  final ServiceCategory category;
  final bool isTamil;
  final String countLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isGreen = category.usesGreenAccent;
    final gradient =
        isGreen ? AppColors.greenGradient : AppColors.blueGradient;
    final accent = isGreen ? AppColors.primaryGreen : AppColors.primaryBlue;

    return PressableScaleCard(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.pureWhite,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark ? AppColors.darkCardBorder : AppColors.cardBorder,
          ),
          boxShadow: isDark
              ? null
              : const [
                  BoxShadow(
                    color: Color(0x0B0A3D91),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(category.icon, color: AppColors.pureWhite, size: 21),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    category.label(isTamil),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    countLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: accent,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
