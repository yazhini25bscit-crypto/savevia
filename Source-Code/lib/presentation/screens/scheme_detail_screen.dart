import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_strings.dart';
import '../../data/models/gov_service.dart';
import '../widgets/animated_entry.dart';
import '../widgets/gradient_primary_button.dart';

/// Full Scheme Details page showing benefits, eligibility, checklist, steps, links, and verification date.
class SchemeDetailScreen extends StatefulWidget {
  const SchemeDetailScreen({
    super.key,
    required this.service,
    required this.strings,
    required this.isBookmarked,
    required this.initialCheckedDocs,
    required this.onToggleDocument,
    required this.onToggleBookmark,
    required this.onStartApplication,
    this.onCompareWithAnother,
  });

  final GovService service;
  final AppStrings strings;
  final bool isBookmarked;
  final Set<int> initialCheckedDocs;
  final ValueChanged<int> onToggleDocument;
  final VoidCallback onToggleBookmark;
  final VoidCallback onStartApplication;
  final VoidCallback? onCompareWithAnother;

  @override
  State<SchemeDetailScreen> createState() => _SchemeDetailScreenState();
}

class _SchemeDetailScreenState extends State<SchemeDetailScreen> {
  late final Set<int> _checkedDocs = {...widget.initialCheckedDocs};
  late bool _bookmarked = widget.isBookmarked;

  Future<void> _copyOfficialUrl() async {
    await Clipboard.setData(ClipboardData(text: widget.service.officialUrl));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(widget.strings.linkCopiedMsg),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primaryGreen,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    final service = widget.service;
    final isTamil = strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final benefits = service.benefits(isTamil);
    final docs = service.documents(isTamil);
    final steps = service.steps(isTamil);

    return Scaffold(
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 22),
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
                          strings.schemeDetailsTitle,
                          style: const TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() => _bookmarked = !_bookmarked);
                          widget.onToggleBookmark();
                        },
                        style: IconButton.styleFrom(
                          backgroundColor:
                              AppColors.pureWhite.withValues(alpha: 0.16),
                          foregroundColor: AppColors.pureWhite,
                        ),
                        icon: Icon(
                          _bookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_outline_rounded,
                          color: _bookmarked
                              ? const Color(0xFF86EFAC)
                              : AppColors.pureWhite,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.pureWhite.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.pureWhite.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Icon(
                          service.icon,
                          color: AppColors.pureWhite,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              service.department(isTamil),
                              style: const TextStyle(
                                color: Color(0xFF86EFAC),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              service.title(isTamil),
                              style: const TextStyle(
                                color: AppColors.pureWhite,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _HeroMetaPill(
                        icon: Icons.verified_rounded,
                        text:
                            '${strings.verificationDateLabel}: ${service.verifiedDate(isTamil)}',
                      ),
                      _HeroMetaPill(
                        icon: Icons.schedule_rounded,
                        text: service.duration(isTamil),
                      ),
                      _HeroMetaPill(
                        icon: Icons.payments_outlined,
                        text: service.fee(isTamil),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                  children: [
                    AnimatedEntry(
                      delayMs: 40,
                      child: _SectionCard(
                        icon: Icons.card_giftcard_rounded,
                        title: strings.schemeBenefitsTitle,
                        isGreen: true,
                        child: Column(
                          children: benefits
                              .map(
                                (b) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Padding(
                                        padding: EdgeInsets.only(top: 2),
                                        child: Icon(
                                          Icons.check_circle_rounded,
                                          color: AppColors.primaryGreen,
                                          size: 18,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          b,
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            height: 1.35,
                                            color: isDark
                                                ? AppColors.darkTextPrimary
                                                : AppColors.textPrimary,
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
                    ),
                    const SizedBox(height: 14),
                    AnimatedEntry(
                      delayMs: 80,
                      child: _SectionCard(
                        icon: Icons.verified_user_rounded,
                        title: strings.eligibilityLabel,
                        isGreen: false,
                        child: Text(
                          service.eligibility(isTamil),
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    AnimatedEntry(
                      delayMs: 120,
                      child: _SectionCard(
                        icon: Icons.checklist_rounded,
                        title: strings.requiredDocs,
                        trailingText: docs.isNotEmpty &&
                                _checkedDocs.length == docs.length
                            ? '${strings.completedStatus} • ${_checkedDocs.length}/${docs.length}'
                            : '${_checkedDocs.length}/${docs.length} ${strings.docsReadyLabel}',
                        isGreen: true,
                        child: Column(
                          children: List.generate(docs.length, (idx) {
                            final checked = _checkedDocs.contains(idx);
                            return CheckboxListTile(
                              value: checked,
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              controlAffinity: ListTileControlAffinity.leading,
                              activeColor: AppColors.primaryGreen,
                              title: Text(
                                docs[idx],
                                style: TextStyle(
                                  fontSize: 13.5,
                                  decoration: checked
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.textPrimary,
                                ),
                              ),
                              onChanged: (_) {
                                setState(() {
                                  if (checked) {
                                    _checkedDocs.remove(idx);
                                  } else {
                                    _checkedDocs.add(idx);
                                  }
                                });
                                widget.onToggleDocument(idx);
                              },
                            );
                          }),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    AnimatedEntry(
                      delayMs: 160,
                      child: _SectionCard(
                        icon: Icons.route_rounded,
                        title: strings.applicationStepsTitle,
                        isGreen: false,
                        child: Column(
                          children: List.generate(steps.length, (idx) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 24,
                                    height: 24,
                                    alignment: Alignment.center,
                                    decoration: const BoxDecoration(
                                      gradient: AppColors.blueGradient,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '${idx + 1}',
                                      style: const TextStyle(
                                        color: AppColors.pureWhite,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      steps[idx],
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        height: 1.35,
                                        color: isDark
                                            ? AppColors.darkTextPrimary
                                            : AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    AnimatedEntry(
                      delayMs: 200,
                      child: _SectionCard(
                        icon: Icons.language_rounded,
                        title: strings.officialLinksTitle,
                        isGreen: true,
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    service.officialPortal(isTamil),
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
                                    service.officialUrl,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.primaryBlue,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: _copyOfficialUrl,
                              icon: const Icon(Icons.copy_rounded, size: 16),
                              label: Text(strings.copyLink),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (widget.onCompareWithAnother != null) ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: widget.onCompareWithAnother,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: const Icon(Icons.compare_arrows_rounded, size: 19),
                          label: Text(
                            strings.compareWithAnotherLabel,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    GradientPrimaryButton(
                      label: strings.startApplication,
                      icon: Icons.rocket_launch_rounded,
                      onPressed: () {
                        Navigator.of(context).pop();
                        widget.onStartApplication();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroMetaPill extends StatelessWidget {
  const _HeroMetaPill({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.pureWhite.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.pureWhite.withValues(alpha: 0.26),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF86EFAC)),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.pureWhite,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.isGreen,
    required this.child,
    this.trailingText,
  });

  final IconData icon;
  final String title;
  final bool isGreen;
  final Widget child;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isGreen ? AppColors.primaryGreen : AppColors.primaryBlue;
    final tint = isDark
        ? accent.withValues(alpha: 0.18)
        : (isGreen ? AppColors.mintTint : AppColors.skyBlueTint);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: tint,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, size: 18, color: accent),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                if (trailingText != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: tint,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      trailingText!,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
