import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_language.dart';
import '../../core/localization/app_strings.dart';
import '../../data/database/savevia_database.dart';
import '../../data/models/gov_service.dart';
import '../widgets/animated_entry.dart';
import '../widgets/language_toggle_pill.dart';

enum _ActivityFilter { all, applications, bookmarked }

/// Activity Tracker screen tracking bookmarked schemes and application progress.
class ApplicationsScreen extends StatefulWidget {
  const ApplicationsScreen({
    super.key,
    required this.strings,
    required this.language,
    required this.onLanguageChanged,
    required this.applications,
    required this.savedServices,
    required this.checklistProgress,
    required this.activityHistory,
    required this.onAdvanceApplication,
    required this.onSelectService,
    required this.onOpenChecklist,
    required this.onOpenGuidance,
  });

  final AppStrings strings;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final List<ServiceApplication> applications;
  final List<GovService> savedServices;
  final Map<String, Set<int>> checklistProgress;
  final List<ActivityLogEntry> activityHistory;
  final ValueChanged<String> onAdvanceApplication;
  final ValueChanged<GovService> onSelectService;
  final VoidCallback onOpenChecklist;
  final VoidCallback onOpenGuidance;

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  _ActivityFilter _filter = _ActivityFilter.all;

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    final isTamil = strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final avgProgress = widget.applications.isEmpty
        ? 0
        : (widget.applications.map((a) => a.progress).reduce((a, b) => a + b) /
                widget.applications.length *
                100)
            .round();
    final approvedCount = widget.applications
        .where((a) => a.status == ApplicationStatus.approved)
        .length;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.trackTitle,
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
                      strings.trackSubtitle,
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
          const SizedBox(height: 14),
          AnimatedEntry(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: BorderRadius.circular(22),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x200A3D91),
                    blurRadius: 14,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SummaryMetric(
                      value: widget.savedServices.length.toString(),
                      label: strings.activityBookmarkedFilter,
                      icon: Icons.bookmark_rounded,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 36,
                    color: AppColors.pureWhite.withValues(alpha: 0.25),
                  ),
                  Expanded(
                    child: _SummaryMetric(
                      value: widget.applications.length.toString(),
                      label: strings.activityAppsFilter,
                      icon: Icons.assignment_rounded,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 36,
                    color: AppColors.pureWhite.withValues(alpha: 0.25),
                  ),
                  Expanded(
                    child: _SummaryMetric(
                      value: '$avgProgress%',
                      label: '$approvedCount ${ApplicationStatus.approved.label(isTamil)}',
                      icon: Icons.trending_up_rounded,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: widget.onOpenGuidance,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    side: BorderSide(
                      color: AppColors.primaryBlue.withValues(alpha: 0.35),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.menu_book_rounded, size: 17),
                  label: Text(
                    strings.appGuidanceTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: widget.onOpenChecklist,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    foregroundColor: AppColors.primaryGreen,
                    side: BorderSide(
                      color: AppColors.primaryGreen.withValues(alpha: 0.35),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.checklist_rounded, size: 17),
                  label: Text(
                    strings.docChecklistTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _FilterPill(
                  label: strings.activityAllFilter,
                  selected: _filter == _ActivityFilter.all,
                  onTap: () => setState(() => _filter = _ActivityFilter.all),
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  label: strings.activityAppsFilter,
                  selected: _filter == _ActivityFilter.applications,
                  onTap: () =>
                      setState(() => _filter = _ActivityFilter.applications),
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  label: strings.activityBookmarkedFilter,
                  selected: _filter == _ActivityFilter.bookmarked,
                  onTap: () =>
                      setState(() => _filter = _ActivityFilter.bookmarked),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_filter != _ActivityFilter.bookmarked) ...[
            Text(
              strings.applicationsSectionLabel,
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color:
                    isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            ...List.generate(widget.applications.length, (index) {
              final app = widget.applications[index];
              final isApproved = app.status == ApplicationStatus.approved;
              final statusColor = isApproved
                  ? AppColors.primaryGreen
                  : AppColors.primaryBlue;
              final statusBg = isDark
                  ? statusColor.withValues(alpha: 0.18)
                  : (isApproved ? AppColors.mintTint : AppColors.skyBlueTint);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AnimatedEntry(
                  delayMs: index * 60,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color:
                          isDark ? AppColors.darkSurface : AppColors.pureWhite,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark
                            ? AppColors.darkCardBorder
                            : AppColors.cardBorder,
                      ),
                      boxShadow: isDark
                          ? null
                          : const [
                              BoxShadow(
                                color: Color(0x0B0A3D91),
                                blurRadius: 12,
                                offset: Offset(0, 5),
                              ),
                            ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                gradient: isApproved
                                    ? AppColors.greenGradient
                                    : AppColors.blueGradient,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                app.icon,
                                color: AppColors.pureWhite,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    app.title(isTamil),
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? AppColors.darkTextPrimary
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        '${strings.referenceLabel}: ${app.referenceId}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: isDark
                                              ? AppColors.darkTextSecondary
                                              : AppColors.textSecondary,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: statusBg,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          app.status.label(isTamil),
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: statusColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: app.progress),
                          duration: const Duration(milliseconds: 650),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) {
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: value,
                                minHeight: 8,
                                backgroundColor: isDark
                                    ? AppColors.darkBackground
                                    : AppColors.skyBlueTint,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  statusColor,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(
                              isApproved
                                  ? Icons.check_circle_rounded
                                  : Icons.sync_rounded,
                              size: 15,
                              color: statusColor,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                app.updated(isTamil),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                            Text(
                              '${(app.progress * 100).round()}%',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: statusColor,
                              ),
                            ),
                          ],
                        ),
                        if (!isApproved) ...[
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () =>
                                  widget.onAdvanceApplication(app.referenceId),
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                              ),
                              icon: const Icon(
                                Icons.fast_forward_rounded,
                                size: 17,
                              ),
                              label: Text(
                                strings.advanceStepLabel,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
          if (_filter != _ActivityFilter.applications) ...[
            const SizedBox(height: 6),
            Text(
              strings.bookmarkedSectionLabel,
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color:
                    isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            if (widget.savedServices.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    strings.noSavedSchemes,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              )
            else
              ...widget.savedServices.map((service) {
                final docs = service.documents(isTamil);
                final checked = widget.checklistProgress[service.id] ?? <int>{};
                final doneCount =
                    checked.where((i) => i < docs.length).length;
                final ratio = docs.isEmpty ? 0.0 : doneCount / docs.length;
                final isReady = docs.isNotEmpty && doneCount == docs.length;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => widget.onSelectService(service),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    gradient: AppColors.greenGradient,
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: Icon(
                                    service.icon,
                                    color: AppColors.pureWhite,
                                    size: 19,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        service.title(isTamil),
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: isDark
                                              ? AppColors.darkTextPrimary
                                              : AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '$doneCount/${docs.length} ${strings.docsReadyLabel}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: isReady
                                              ? AppColors.primaryGreen
                                              : AppColors.primaryBlue,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.bookmark_rounded,
                                  color: AppColors.primaryGreen,
                                  size: 20,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: ratio,
                                minHeight: 6,
                                backgroundColor: isDark
                                    ? AppColors.darkBackground
                                    : AppColors.mintTint,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  isReady
                                      ? AppColors.primaryGreen
                                      : AppColors.primaryBlue,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
          ],
          const SizedBox(height: 14),
          Text(
            strings.recentActivityLabel,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color:
                  isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          if (widget.activityHistory.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  strings.noActivityYet,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            )
          else
            ...widget.activityHistory.take(6).map(
                  (entry) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      dense: true,
                      leading: const Icon(
                        Icons.history_rounded,
                        color: AppColors.primaryBlue,
                        size: 20,
                      ),
                      title: Text(
                        entry.title(isTamil),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        entry.detail(isTamil),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF86EFAC), size: 18),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.pureWhite,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.pureWhite.withValues(alpha: 0.88),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.tealBlendGradient : null,
          color: selected
              ? null
              : (isDark ? AppColors.darkSurface : AppColors.pureWhite),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected
                ? Colors.transparent
                : (isDark ? AppColors.darkCardBorder : AppColors.cardBorder),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected
                ? AppColors.pureWhite
                : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}
