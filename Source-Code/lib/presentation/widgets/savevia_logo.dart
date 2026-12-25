import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';

/// Civic shield emblem representing Savevia's Blue, White, and Green identity.
class SaveviaLogo extends StatelessWidget {
  const SaveviaLogo({
    super.key,
    this.size = 96,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.28;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: AppColors.pureWhite,
              borderRadius: BorderRadius.circular(radius),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33041E49),
                  blurRadius: 26,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            padding: EdgeInsets.all(size * 0.14),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppColors.tealBlendGradient,
                borderRadius: BorderRadius.circular(radius * 0.72),
              ),
              child: Center(
                child: Icon(
                  Icons.account_balance_rounded,
                  color: AppColors.pureWhite,
                  size: size * 0.44,
                ),
              ),
            ),
          ),
          Positioned(
            right: -size * 0.06,
            bottom: -size * 0.06,
            child: Container(
              width: size * 0.34,
              height: size * 0.34,
              decoration: BoxDecoration(
                gradient: AppColors.greenGradient,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.pureWhite,
                  width: size * 0.035,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x28047857),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(
                Icons.verified_rounded,
                color: AppColors.pureWhite,
                size: size * 0.18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
