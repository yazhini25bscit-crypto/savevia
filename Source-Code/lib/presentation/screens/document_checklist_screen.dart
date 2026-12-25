import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_language.dart';
import '../../core/localization/app_strings.dart';
import '../../data/models/gov_service.dart';
import '../widgets/animated_entry.dart';
import '../widgets/language_toggle_pill.dart';

/// Interactive Document Checklist page with completion badges and auto-saved progress.
class DocumentChecklistScreen extends StatefulWidget {
  const DocumentChecklistScreen({
    super.key,
    required this.strings,
    required this.language,
    required this.onLanguageChanged,
    required this.allServices,
    required this.bookmarkedIds,
    required this.checklistProgress,
    required this.onToggleDocument,
    required this.onResetScheme,
  });

  final AppStrings strings;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final List<GovService> allServices;
  final Set<String> bookmarkedIds;
  final Map<String, Set<int>> checklistProgress;
  final void Function(String serviceId, int docIndex) onToggleDocument;
  final ValueChanged<String> onResetScheme;

  @override
  State<DocumentChecklistScreen> createState() =>
      _DocumentChecklistScreenState();
}

class _DocumentChecklistScreenState extends State<DocumentChecklistScreen> {
  bool _savedOnly = true;
  late AppLanguage _currentLanguage = widget.language;
  late final Map<String, Set<int>> _localProgress = {
    for (final entry in widget.checklistProgress.entries)
      entry.key: {...entry.value},
  };

  void _handleToggle(String serviceId, int docIndex) {
    setState(() {
      final set = _localProgress.putIfAbsent(serviceId, () => <int>{});
      if (!set.add(docIndex)) {
        set.remove(docIndex);
      }
    });
    widget.onToggleDocument(serviceId, docIndex);
  }

  void _handleReset(String serviceId) {
    setState(() {
      _localProgress.remove(serviceId);
    });
    widget.onResetScheme(serviceId);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(_currentLanguage);
    final isTamil = strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final visibleServices = _savedOnly && widget.bookmarkedIds.isNotEmpty
        ? widget.allServices
            .where((s) => widget.bookmarkedIds.contains(s.id))
            .toList()
        : widget.allServices;

    var totalDocs = 0;
    var checkedDocs = 0;
    for (final s in visibleServices) {
      final docs = s.documents(isTamil);
      totalDocs += docs.length;
      final checked = _localProgress[s.id] ?? const <int>{};
      checkedDocs += checked.where((i) => i < docs.length).length;
    }
    final overallProgress = totalDocs == 0 ? 0.0 : checkedDocs / totalDocs;
    final allCompleted = totalDocs > 0 && checkedDocs == totalDocs;

    return Scaffold(
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            decoration: const BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: IconButton.styleFrom(
                          backgroundColor:
                              AppColors.pureWhite.withValues(alpha: 0.16),
                          foregroundColor: AppColors.pureWhite,
                        ),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          strings.docChecklistTitle,
                          style: const TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      LanguageTogglePill(
                        language: _currentLanguage,
                        onChanged: (lang) {
                          setState(() => _currentLanguage = lang);
                          widget.onLanguageChanged(lang);
                        },
                        onGradient: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    strings.docChecklistSubtitle,
                    style: TextStyle(
                      color: AppColors.pureWhite.withValues(alpha: 0.88),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.pureWhite.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.pureWhite.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              strings.overallReadiness,
                              style: const TextStyle(
                                color: AppColors.pureWhite,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: allCompleted
                                    ? AppColors.emeraldGreen
                                    : AppColors.pureWhite.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                '$checkedDocs/$totalDocs ${strings.docsReadyLabel}',
                                style: const TextStyle(
                                  color: AppColors.pureWhite,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: overallProgress,
                            minHeight: 7,
                            backgroundColor:
                                AppColors.pureWhite.withValues(alpha: 0.24),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFF86EFAC),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: Row(
              children: [
                FilterChip(
                  selected: _savedOnly,
                  label: Text(strings.savedSchemesTitle),
                  selectedColor: AppColors.mintTint,
                  onSelected: (_) => setState(() => _savedOnly = true),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  selected: !_savedOnly,
                  label: Text(strings.allSchemesFilter),
                  selectedColor: AppColors.skyBlueTint,
                  onSelected: (_) => setState(() => _savedOnly = false),
                ),
                const Spacer(),
                Row(
                  children: [
                    const Icon(
                      Icons.cloud_done_outlined,
                      size: 15,
                      color: AppColors.primaryGreen,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      strings.autoSavedHint,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 660),
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  itemCount: visibleServices.length,
                  itemBuilder: (context, index) {
                    final service = visibleServices[index];
                    final docs = service.documents(isTamil);
                    final checked = _localProgress[service.id] ?? <int>{};
                    final doneCount =
                        checked.where((i) => i < docs.length).length;
                    final isDone = docs.isNotEmpty && doneCount == docs.length;
                    final statusText = isDone
                        ? strings.completedStatus
                        : (doneCount > 0
                            ? strings.inProgressStatus
                            : strings.pendingStatus);
                    final statusColor = isDone
                        ? AppColors.primaryGreen
                        : (doneCount > 0
                            ? AppColors.primaryBlue
                            : AppColors.textSecondary);
                    final statusBg = isDark
                        ? statusColor.withValues(alpha: 0.18)
                        : (isDone
                            ? AppColors.mintTint
                            : AppColors.skyBlueTint);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: AnimatedEntry(
                        delayMs: index * 50,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        gradient: isDone
                                            ? AppColors.greenGradient
                                            : AppColors.blueGradient,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        isDone
                                            ? Icons.task_alt_rounded
                                            : service.icon,
                                        color: AppColors.pureWhite,
                                        size: 20,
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
                                              fontSize: 14.5,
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
                                              color: statusColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: statusBg,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Text(
                                        statusText,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: statusColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: docs.isEmpty
                                        ? 0
                                        : doneCount / docs.length,
                                    minHeight: 6,
                                    backgroundColor: isDark
                                        ? AppColors.darkBackground
                                        : AppColors.skyBlueTint,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      statusColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                ...List.generate(docs.length, (docIdx) {
                                  final isChecked = checked.contains(docIdx);
                                  return CheckboxListTile(
                                    value: isChecked,
                                    dense: true,
                                    contentPadding: EdgeInsets.zero,
                                    controlAffinity:
                                        ListTileControlAffinity.leading,
                                    activeColor: AppColors.primaryGreen,
                                    title: Text(
                                      docs[docIdx],
                                      style: TextStyle(
                                        fontSize: 13,
                                        decoration: isChecked
                                            ? TextDecoration.lineThrough
                                            : null,
                                        color: isDark
                                            ? AppColors.darkTextPrimary
                                            : AppColors.textPrimary,
                                      ),
                                    ),
                                    onChanged: (_) =>
                                        _handleToggle(service.id, docIdx),
                                  );
                                }),
                                if (doneCount > 0)
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton.icon(
                                      onPressed: () => _handleReset(service.id),
                                      style: TextButton.styleFrom(
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      icon: const Icon(
                                        Icons.restart_alt_rounded,
                                        size: 16,
                                      ),
                                      label: Text(strings.resetChecklist),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
