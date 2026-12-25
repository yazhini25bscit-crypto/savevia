import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_language.dart';
import '../../core/localization/app_strings.dart';
import '../../core/utils/scheme_search_engine.dart';
import '../../data/models/gov_service.dart';
import '../widgets/animated_entry.dart';
import '../widgets/language_toggle_pill.dart';
import '../widgets/service_card.dart';

/// Dedicated Saved Schemes page with search, category/fee filters, and remove actions.
class SavedSchemesScreen extends StatefulWidget {
  const SavedSchemesScreen({
    super.key,
    required this.strings,
    required this.language,
    required this.onLanguageChanged,
    required this.savedServices,
    required this.onSelectService,
    required this.onRemoveBookmark,
    required this.onClearAllBookmarks,
    required this.onBrowseSchemes,
  });

  final AppStrings strings;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final List<GovService> savedServices;
  final ValueChanged<GovService> onSelectService;
  final ValueChanged<String> onRemoveBookmark;
  final VoidCallback onClearAllBookmarks;
  final VoidCallback onBrowseSchemes;

  @override
  State<SavedSchemesScreen> createState() => _SavedSchemesScreenState();
}

class _SavedSchemesScreenState extends State<SavedSchemesScreen> {
  final TextEditingController _searchController = TextEditingController();
  ServiceCategory? _selectedCategory;
  bool _freeOnly = false;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<GovService> get _filtered {
    var list = SchemeSearchEngine.search(
      services: widget.savedServices,
      query: _query,
      category: _selectedCategory,
    );
    if (_freeOnly) {
      list = list
          .where(
            (s) =>
                s.feeEn.toLowerCase().contains('free') ||
                s.feeTa.contains('இலவசம்'),
          )
          .toList();
    }
    return list;
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final strings = widget.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.clearAllConfirmTitle),
        content: Text(strings.clearAllConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.cancelLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
            ),
            child: Text(strings.removeLabel),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      widget.onClearAllBookmarks();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    final isTamil = strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filtered = _filtered;
    final categories = widget.savedServices.map((s) => s.category).toSet();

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
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              strings.savedSchemesTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 22,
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
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.primaryGreen
                                      .withValues(alpha: 0.2)
                                  : AppColors.mintTint,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              widget.savedServices.length.toString(),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        strings.savedPageSubtitle,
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
                  language: widget.language,
                  onChanged: widget.onLanguageChanged,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: strings.searchHint,
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.primaryBlue,
                ),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close_rounded, size: 18),
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _SavedFilterChip(
                  label: strings.allCategories,
                  icon: Icons.apps_rounded,
                  selected: _selectedCategory == null && !_freeOnly,
                  onTap: () => setState(() {
                    _selectedCategory = null;
                    _freeOnly = false;
                  }),
                ),
                const SizedBox(width: 8),
                _SavedFilterChip(
                  label: strings.freeOnlyFilter,
                  icon: Icons.money_off_csred_rounded,
                  selected: _freeOnly,
                  onTap: () => setState(() => _freeOnly = !_freeOnly),
                ),
                const SizedBox(width: 8),
                ...categories.map(
                  (category) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _SavedFilterChip(
                      label: category.label(isTamil),
                      icon: category.icon,
                      selected: _selectedCategory == category,
                      onTap: () => setState(() {
                        _selectedCategory =
                            _selectedCategory == category ? null : category;
                      }),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  Text(
                    '${filtered.length} ${strings.schemesCountSuffix}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                  if (widget.savedServices.isNotEmpty)
                    TextButton.icon(
                      onPressed: () => _confirmClearAll(context),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        foregroundColor: AppColors.primaryBlue,
                      ),
                      icon: const Icon(Icons.delete_sweep_outlined, size: 17),
                      label: Text(
                        strings.clearAllSaved,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              child: widget.savedServices.isEmpty
                  ? _EmptySavedView(
                      key: const ValueKey('saved_empty'),
                      icon: Icons.bookmark_border_rounded,
                      title: strings.savedSchemesTitle,
                      subtitle: strings.noSavedSchemes,
                      actionLabel: strings.browseSchemesCta,
                      onAction: widget.onBrowseSchemes,
                    )
                  : filtered.isEmpty
                      ? _EmptySavedView(
                          key: const ValueKey('saved_no_match'),
                          icon: Icons.search_off_rounded,
                          title: strings.noResultsTitle,
                          subtitle: strings.noResultsSub,
                          actionLabel: strings.clearFilters,
                          onAction: () {
                            _searchController.clear();
                            setState(() {
                              _query = '';
                              _selectedCategory = null;
                              _freeOnly = false;
                            });
                          },
                        )
                      : ListView.builder(
                          key: ValueKey('saved_${filtered.length}_$_freeOnly'),
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final service = filtered[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: AnimatedEntry(
                                delayMs: index * 55,
                                child: Dismissible(
                                  key: ValueKey('dismiss_${service.id}'),
                                  direction: DismissDirection.endToStart,
                                  background: Container(
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.only(right: 20),
                                    decoration: BoxDecoration(
                                      gradient: AppColors.blueGradient,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.delete_outline_rounded,
                                          color: AppColors.pureWhite,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          strings.removeLabel,
                                          style: const TextStyle(
                                            color: AppColors.pureWhite,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  onDismissed: (_) =>
                                      widget.onRemoveBookmark(service.id),
                                  child: ServiceCard(
                                    service: service,
                                    isTamil: isTamil,
                                    isBookmarked: true,
                                    onTap: () => widget.onSelectService(service),
                                    onBookmarkTap: () =>
                                        widget.onRemoveBookmark(service.id),
                                  ),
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

class _SavedFilterChip extends StatelessWidget {
  const _SavedFilterChip({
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
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.greenGradient : null,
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
                      : AppColors.primaryGreen),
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

class _EmptySavedView extends StatelessWidget {
  const _EmptySavedView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.mintTint,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 36,
                color: AppColors.primaryGreen,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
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
              subtitle,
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
              onPressed: onAction,
              icon: const Icon(Icons.explore_outlined, size: 17),
              label: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}
