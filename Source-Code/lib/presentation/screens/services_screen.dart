import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_language.dart';
import '../../core/localization/app_strings.dart';
import '../../data/models/gov_service.dart';
import '../widgets/animated_entry.dart';
import '../widgets/language_toggle_pill.dart';
import '../widgets/service_card.dart';

/// Full services directory with category chips and live bilingual search.
class ServicesScreen extends StatelessWidget {
  const ServicesScreen({
    super.key,
    required this.strings,
    required this.language,
    required this.onLanguageChanged,
    required this.services,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.showBookmarkedOnly,
    required this.onBookmarkedOnlyChanged,
    required this.searchController,
    required this.onSearchChanged,
    required this.onClearFilters,
    required this.bookmarkedIds,
    required this.onSelectService,
    required this.onToggleBookmark,
    required this.onOpenComparison,
  });

  final AppStrings strings;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final List<GovService> services;
  final ServiceCategory? selectedCategory;
  final ValueChanged<ServiceCategory?> onCategorySelected;
  final bool showBookmarkedOnly;
  final ValueChanged<bool> onBookmarkedOnlyChanged;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearFilters;
  final Set<String> bookmarkedIds;
  final ValueChanged<GovService> onSelectService;
  final ValueChanged<String> onToggleBookmark;
  final VoidCallback onOpenComparison;

  @override
  Widget build(BuildContext context) {
    final isTamil = strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.navServices,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        strings.servicesSubtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                LanguageTogglePill(
                  language: language,
                  onChanged: onLanguageChanged,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              decoration: InputDecoration(
                hintText: strings.searchHint,
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.primaryBlue,
                ),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          searchController.clear();
                          onSearchChanged('');
                        },
                        icon: const Icon(Icons.close_rounded, size: 18),
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 32,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                Center(
                  child: Text(
                    strings.quickKeywordsLabel,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ...(isTamil
                        ? const ['பட்டா', 'ரேஷன்', 'ஓய்வூதியம்', 'பரிவாஹன்']
                        : const ['Patta', 'Ration', 'Pension', 'Parivahan'])
                    .map(
                  (keyword) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ActionChip(
                      label: Text(
                        keyword,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      onPressed: () {
                        searchController.text = keyword;
                        onSearchChanged(keyword);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _CategoryChip(
                  label: strings.bookmarkedOnly,
                  icon: showBookmarkedOnly
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_outline_rounded,
                  selected: showBookmarkedOnly,
                  onTap: () => onBookmarkedOnlyChanged(!showBookmarkedOnly),
                ),
                const SizedBox(width: 8),
                _CategoryChip(
                  label: strings.allCategories,
                  icon: Icons.apps_rounded,
                  selected: selectedCategory == null,
                  onTap: () => onCategorySelected(null),
                ),
                const SizedBox(width: 8),
                ...ServiceCategory.values.map(
                  (category) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _CategoryChip(
                      label: category.label(isTamil),
                      icon: category.icon,
                      selected: selectedCategory == category,
                      onTap: () => onCategorySelected(category),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${services.length} ${strings.schemesCountSuffix}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                ),
                TextButton.icon(
                  onPressed: onOpenComparison,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: AppColors.primaryBlue,
                  ),
                  icon: const Icon(Icons.compare_arrows_rounded, size: 18),
                  label: Text(
                    strings.compareButtonLabel,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              child: services.isEmpty
                  ? Center(
                      key: const ValueKey('empty'),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.darkSurface
                                    : AppColors.skyBlueTint,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.search_off_rounded,
                                size: 36,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              strings.noResultsTitle,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              strings.noResultsSub,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 14),
                            OutlinedButton.icon(
                              onPressed: onClearFilters,
                              icon: const Icon(Icons.refresh_rounded, size: 17),
                              label: Text(strings.clearFilters),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      key: ValueKey('${selectedCategory?.name}_${services.length}'),
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      itemCount: services.length,
                      itemBuilder: (context, index) {
                        final service = services[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: AnimatedEntry(
                            delayMs: index * 55,
                            child: ServiceCard(
                              service: service,
                              isTamil: isTamil,
                              isBookmarked: bookmarkedIds.contains(service.id),
                              onTap: () => onSelectService(service),
                              onBookmarkTap: () => onToggleBookmark(service.id),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.tealBlendGradient : null,
          color: selected
              ? null
              : (isDark ? AppColors.darkSurface : AppColors.pureWhite),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected
                ? Colors.transparent
                : (isDark ? AppColors.darkCardBorder : AppColors.cardBorder),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected
                  ? AppColors.pureWhite
                  : (isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.primaryBlue),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: selected
                    ? AppColors.pureWhite
                    : (isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
