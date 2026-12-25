import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_language.dart';
import '../../core/localization/app_strings.dart';
import '../../core/utils/scheme_search_engine.dart';
import '../../data/models/gov_service.dart';
import '../widgets/animated_entry.dart';
import '../widgets/category_tile_card.dart';
import '../widgets/gradient_hero_header.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/saved_scheme_card.dart';
import '../widgets/service_card.dart';
import '../widgets/stat_badge_card.dart';

/// Home dashboard featuring search, notifications, categories, saved schemes, and popular schemes.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.strings,
    required this.language,
    required this.citizenName,
    required this.unreadNotifications,
    required this.onLanguageChanged,
    required this.onNotificationsTap,
    required this.searchController,
    required this.onSearchChanged,
    required this.onSearchSubmitted,
    required this.allServices,
    required this.popularServices,
    required this.savedServices,
    required this.bookmarkedIds,
    required this.activeApplicationsCount,
    required this.onOpenServicesTab,
    required this.onOpenSavedTab,
    required this.onOpenEligibilityChecker,
    required this.onOpenDocumentChecklist,
    required this.onOpenApplicationGuidance,
    required this.onSelectCategory,
    required this.onOpenTrackTab,
    required this.onSelectService,
    required this.onToggleBookmark,
    required this.onShowQuickFeedback,
  });

  final AppStrings strings;
  final AppLanguage language;
  final String citizenName;
  final int unreadNotifications;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final VoidCallback onNotificationsTap;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchSubmitted;
  final List<GovService> allServices;
  final List<GovService> popularServices;
  final List<GovService> savedServices;
  final Set<String> bookmarkedIds;
  final int activeApplicationsCount;
  final VoidCallback onOpenServicesTab;
  final VoidCallback onOpenSavedTab;
  final VoidCallback onOpenEligibilityChecker;
  final VoidCallback onOpenDocumentChecklist;
  final VoidCallback onOpenApplicationGuidance;
  final ValueChanged<ServiceCategory> onSelectCategory;
  final VoidCallback onOpenTrackTab;
  final ValueChanged<GovService> onSelectService;
  final ValueChanged<String> onToggleBookmark;
  final ValueChanged<String> onShowQuickFeedback;

  @override
  Widget build(BuildContext context) {
    final isTamil = strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final query = searchController.text.trim();
    final displayedSchemes = query.isEmpty
        ? popularServices
        : SchemeSearchEngine.search(
            services: allServices,
            query: query,
          );

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        GradientHeroHeader(
          strings: strings,
          language: language,
          citizenName: citizenName,
          unreadNotifications: unreadNotifications,
          onLanguageChanged: onLanguageChanged,
          onNotificationsTap: onNotificationsTap,
          searchController: searchController,
          onSearchChanged: onSearchChanged,
          onSearchSubmitted: onSearchSubmitted,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedEntry(
                delayMs: 60,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.quickActionsTitle,
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: QuickActionCard(
                            icon: Icons.edit_document,
                            label: strings.actionApply,
                            gradient: AppColors.blueGradient,
                            onTap: onOpenServicesTab,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: QuickActionCard(
                            icon: Icons.track_changes_rounded,
                            label: strings.actionTrack,
                            gradient: AppColors.greenGradient,
                            onTap: onOpenTrackTab,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: QuickActionCard(
                            icon: Icons.storefront_rounded,
                            label: strings.actionESevai,
                            gradient: AppColors.tealBlendGradient,
                            onTap: onOpenApplicationGuidance,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: QuickActionCard(
                            icon: Icons.checklist_rounded,
                            label: strings.checklistActionLabel,
                            gradient: AppColors.blueGradient,
                            onTap: onOpenDocumentChecklist,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              AnimatedEntry(
                delayMs: 95,
                child: PressableScaleCard(
                  onTap: onOpenEligibilityChecker,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: AppColors.tealBlendGradient,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x220A3D91),
                          blurRadius: 14,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: AppColors.pureWhite.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.fact_check_rounded,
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
                                strings.eligibilityCheckerTitle,
                                style: const TextStyle(
                                  color: AppColors.pureWhite,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                strings.eligibilityCheckerSubtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color:
                                      AppColors.pureWhite.withValues(alpha: 0.9),
                                  fontSize: 12,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: AppColors.pureWhite,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              AnimatedEntry(
                delayMs: 110,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            strings.categoriesTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: onOpenServicesTab,
                          child: Text(
                            strings.viewAll,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 158,
                      child: GridView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: ServiceCategory.values.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          mainAxisExtent: 186,
                        ),
                        itemBuilder: (context, index) {
                          final category = ServiceCategory.values[index];
                          final count = allServices
                              .where((s) => s.category == category)
                              .length;
                          return CategoryTileCard(
                            category: category,
                            isTamil: isTamil,
                            countLabel: '$count ${strings.schemesCountSuffix}',
                            onTap: () => onSelectCategory(category),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              AnimatedEntry(
                delayMs: 150,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  strings.savedSchemesTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w800,
                                    color: isDark
                                        ? AppColors.darkTextPrimary
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.primaryGreen
                                          .withValues(alpha: 0.2)
                                      : AppColors.mintTint,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  savedServices.length.toString(),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primaryGreen,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: onOpenSavedTab,
                          child: Text(
                            strings.viewAll,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (savedServices.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurface
                              : AppColors.pureWhite,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkCardBorder
                                : AppColors.cardBorder,
                          ),
                        ),
                        child: Text(
                          strings.noSavedSchemes,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.textSecondary,
                          ),
                        ),
                      )
                    else
                      SizedBox(
                        height: 146,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: savedServices.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final saved = savedServices[index];
                            return SavedSchemeCard(
                              service: saved,
                              isTamil: isTamil,
                              onTap: () => onSelectService(saved),
                              onRemoveBookmark: () =>
                                  onToggleBookmark(saved.id),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              AnimatedEntry(
                delayMs: 180,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.activeSummaryTitle,
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: StatBadgeCard(
                            value: activeApplicationsCount,
                            label: strings.statActiveApps,
                            icon: Icons.pending_actions_rounded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: StatBadgeCard(
                            value: 6,
                            label: strings.statApproved,
                            icon: Icons.verified_rounded,
                            isGreen: true,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: StatBadgeCard(
                            value: 7,
                            label: strings.statAvgDays,
                            icon: Icons.bolt_rounded,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      query.isEmpty
                          ? strings.popularServicesTitle
                          : strings.searchResultsTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: onOpenServicesTab,
                    icon: const Icon(Icons.grid_view_rounded, size: 16),
                    label: Text(
                      strings.viewAll,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (displayedSchemes.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    strings.noResultsTitle,
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                )
              else
                ...List.generate(displayedSchemes.length, (index) {
                  final service = displayedSchemes[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AnimatedEntry(
                      delayMs: 210 + (index * 60),
                      child: ServiceCard(
                        service: service,
                        isTamil: isTamil,
                        isBookmarked: bookmarkedIds.contains(service.id),
                        onTap: () => onSelectService(service),
                        onBookmarkTap: () => onToggleBookmark(service.id),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }
}
