import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';

/// Illustrated preview cards used across the 3 onboarding slides.
class OnboardingVisualCard extends StatelessWidget {
  const OnboardingVisualCard({
    super.key,
    required this.stepIndex,
    required this.isTamil,
  });

  final int stepIndex;
  final bool isTamil;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: isDark
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0F2544), Color(0xFF0C2E2B)],
              )
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.skyBlueTint, AppColors.mintTint],
              ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : AppColors.cardBorder,
        ),
        boxShadow: isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x140A3D91),
                  blurRadius: 22,
                  offset: Offset(0, 10),
                ),
              ],
      ),
      child: switch (stepIndex) {
        0 => _SearchPreview(isTamil: isTamil, isDark: isDark),
        1 => _BookmarkEligibilityPreview(isTamil: isTamil, isDark: isDark),
        _ => _DocumentChecklistPreview(isTamil: isTamil, isDark: isDark),
      },
    );
  }
}

class _SearchPreview extends StatelessWidget {
  const _SearchPreview({required this.isTamil, required this.isDark});

  final bool isTamil;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark ? AppColors.darkSurface : AppColors.pureWhite;
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 66,
          height: 66,
          decoration: BoxDecoration(
            gradient: AppColors.blueGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x281565C0),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.manage_search_rounded,
            color: AppColors.pureWhite,
            size: 34,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.darkCardBorder : AppColors.cardBorder,
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.search_rounded,
                color: AppColors.primaryBlue,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isTamil
                      ? 'பட்டா, கல்வி உதவித்தொகை, ஓய்வூதியம்...'
                      : 'Patta, Scholarship, Welfare Pension...',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: primaryText,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  gradient: AppColors.greenGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  isTamil ? '13+ திட்டங்கள்' : '13+ Schemes',
                  style: const TextStyle(
                    color: AppColors.pureWhite,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            _PreviewChip(
              icon: Icons.badge_rounded,
              label: isTamil ? 'அடையாளம்' : 'Identity',
              isGreen: false,
            ),
            _PreviewChip(
              icon: Icons.volunteer_activism_rounded,
              label: isTamil ? 'நலத்திட்டம்' : 'Welfare',
              isGreen: true,
            ),
            _PreviewChip(
              icon: Icons.landscape_rounded,
              label: isTamil ? 'நில ஆவணம்' : 'Land Records',
              isGreen: false,
            ),
          ],
        ),
      ],
    );
  }
}

class _BookmarkEligibilityPreview extends StatelessWidget {
  const _BookmarkEligibilityPreview({
    required this.isTamil,
    required this.isDark,
  });

  final bool isTamil;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark ? AppColors.darkSurface : AppColors.pureWhite;
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final secondaryText =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 66,
          height: 66,
          decoration: BoxDecoration(
            gradient: AppColors.tealBlendGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x280E9476),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.bookmark_added_rounded,
            color: AppColors.pureWhite,
            size: 32,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? AppColors.darkCardBorder : AppColors.cardBorder,
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isTamil
                              ? 'மகளிர் நல உதவித் திட்டம்'
                              : 'Women & Senior Welfare Aid',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: primaryText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isTamil
                              ? 'தகுதி மதிப்பெண்: 100% பொருத்தம்'
                              : 'Eligibility Match: Verified',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.bookmark_rounded,
                    color: AppColors.primaryGreen,
                    size: 24,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _EligibilityBadge(
                      label: isTamil ? 'வயது 18+' : 'Age 18+',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _EligibilityBadge(
                      label: isTamil ? 'வருமான வரம்பு' : 'Income Cap',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _EligibilityBadge(
                      label: isTamil ? 'குடியிருப்பு' : 'Resident',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DocumentChecklistPreview extends StatelessWidget {
  const _DocumentChecklistPreview({
    required this.isTamil,
    required this.isDark,
  });

  final bool isTamil;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark ? AppColors.darkSurface : AppColors.pureWhite;
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

    final items = [
      isTamil ? 'ஆதார் அட்டை (e-KYC)' : 'Aadhaar Card (e-KYC)',
      isTamil ? 'ஸ்மார்ட் குடும்ப அட்டை' : 'Smart Family Ration Card',
      isTamil ? 'வருமானம் / இருப்பிடச் சான்றிதழ்' : 'Income / Residence Proof',
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 66,
          height: 66,
          decoration: BoxDecoration(
            gradient: AppColors.greenGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x28047857),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.checklist_rtl_rounded,
            color: AppColors.pureWhite,
            size: 34,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? AppColors.darkCardBorder : AppColors.cardBorder,
            ),
          ),
          child: Column(
            children: items
                .map(
                  (item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: AppColors.mintTint,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            color: AppColors.primaryGreen,
                            size: 14,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: primaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}

class _PreviewChip extends StatelessWidget {
  const _PreviewChip({
    required this.icon,
    required this.label,
    required this.isGreen,
  });

  final IconData icon;
  final String label;
  final bool isGreen;

  @override
  Widget build(BuildContext context) {
    final fg = isGreen ? AppColors.primaryGreen : AppColors.primaryBlue;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _EligibilityBadge extends StatelessWidget {
  const _EligibilityBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.mintTint,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.verified_rounded,
            size: 13,
            color: AppColors.primaryGreen,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: AppColors.deepGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
