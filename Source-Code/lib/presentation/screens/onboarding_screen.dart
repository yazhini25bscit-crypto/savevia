import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_language.dart';
import '../../core/localization/app_strings.dart';
import '../widgets/animated_entry.dart';
import '../widgets/language_toggle_pill.dart';
import '../widgets/onboarding_visual_card.dart';

/// Three-screen onboarding walkthrough for search, bookmarking, eligibility, and checklists.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.strings,
    required this.language,
    required this.onLanguageChanged,
    required this.onCompleted,
  });

  final AppStrings strings;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final VoidCallback onCompleted;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    final isTamil = strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLastPage = _currentPage == 2;

    final slides = [
      (title: strings.onboardTitle1, desc: strings.onboardDesc1),
      (title: strings.onboardTitle2, desc: strings.onboardDesc2),
      (title: strings.onboardTitle3, desc: strings.onboardDesc3),
    ];

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.translate_rounded,
                            size: 18,
                            color: isDark
                                ? const Color(0xFF60A5FA)
                                : AppColors.primaryBlue,
                          ),
                          const SizedBox(width: 8),
                          LanguageTogglePill(
                            language: widget.language,
                            onChanged: widget.onLanguageChanged,
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: widget.onCompleted,
                        child: Text(
                          strings.skip,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? const Color(0xFF60A5FA)
                                : AppColors.primaryBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: slides.length,
                      onPageChanged: (idx) => setState(() => _currentPage = idx),
                      itemBuilder: (context, index) {
                        final slide = slides[index];
                        return SingleChildScrollView(
                          child: Column(
                            children: [
                              const SizedBox(height: 10),
                              AnimatedEntry(
                                key: ValueKey('card_$index'),
                                offsetY: 14,
                                child: OnboardingVisualCard(
                                  stepIndex: index,
                                  isTamil: isTamil,
                                ),
                              ),
                              const SizedBox(height: 28),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.primaryBlue
                                          .withValues(alpha: 0.2)
                                      : AppColors.skyBlueTint,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${strings.stepBadge} 0${index + 1} / 03',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.7,
                                    color: AppColors.primaryBlue,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                child: Text(
                                  slide.title,
                                  key: ValueKey('${slide.title}_$isTamil'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 23,
                                    fontWeight: FontWeight.w800,
                                    color: isDark
                                        ? AppColors.darkTextPrimary
                                        : AppColors.textPrimary,
                                    height: 1.25,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                child: Text(
                                  slide.desc,
                                  key: ValueKey('${slide.desc}_$isTamil'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    color: isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.textSecondary,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(slides.length, (index) {
                      final active = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: active ? AppColors.tealBlendGradient : null,
                          color: active
                              ? null
                              : (isDark
                                  ? AppColors.darkCardBorder
                                  : AppColors.cardBorder),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      if (_currentPage > 0) ...[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _goToPage(_currentPage - 1),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              side: BorderSide(
                                color: isDark
                                    ? AppColors.darkCardBorder
                                    : AppColors.cardBorder,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            icon: const Icon(Icons.arrow_back_rounded, size: 18),
                            label: Text(
                              strings.back,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        flex: 2,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: isLastPage
                                ? AppColors.greenGradient
                                : AppColors.tealBlendGradient,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x280A3D91),
                                blurRadius: 12,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ElevatedButton.icon(
                            onPressed: isLastPage
                                ? widget.onCompleted
                                : () => _goToPage(_currentPage + 1),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: AppColors.pureWhite,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            icon: Icon(
                              isLastPage
                                  ? Icons.check_circle_outline_rounded
                                  : Icons.arrow_forward_rounded,
                              size: 20,
                            ),
                            label: Text(
                              isLastPage ? strings.getStarted : strings.next,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
