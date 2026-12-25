import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_language.dart';
import '../../core/localization/app_strings.dart';
import '../../data/models/gov_service.dart';
import '../widgets/animated_entry.dart';
import '../widgets/language_toggle_pill.dart';

/// Side-by-side comparison screen for government schemes (benefits, eligibility, docs, process).
class SchemeComparisonScreen extends StatefulWidget {
  const SchemeComparisonScreen({
    super.key,
    required this.strings,
    required this.language,
    required this.onLanguageChanged,
    required this.allServices,
    required this.onSelectService,
    this.initialFirstId,
  });

  final AppStrings strings;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final List<GovService> allServices;
  final ValueChanged<GovService> onSelectService;
  final String? initialFirstId;

  @override
  State<SchemeComparisonScreen> createState() => _SchemeComparisonScreenState();
}

class _SchemeComparisonScreenState extends State<SchemeComparisonScreen> {
  late AppLanguage _currentLanguage = widget.language;
  late GovService _schemeA = widget.allServices.firstWhere(
    (s) => s.id == widget.initialFirstId,
    orElse: () => widget.allServices.first,
  );
  late GovService _schemeB = widget.allServices.firstWhere(
    (s) => s.id != _schemeA.id,
    orElse: () => widget.allServices.last,
  );

  void _swapSchemes() {
    setState(() {
      final temp = _schemeA;
      _schemeA = _schemeB;
      _schemeB = temp;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(_currentLanguage);
    final isTamil = strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                          strings.compareSchemesTitle,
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
                    strings.compareSchemesSubtitle,
                    style: TextStyle(
                      color: AppColors.pureWhite.withValues(alpha: 0.88),
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
                  children: [
                    AnimatedEntry(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            children: [
                              DropdownButtonFormField<GovService>(
                                initialValue: _schemeA,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: strings.schemeALabel,
                                  prefixIcon: const Icon(
                                    Icons.looks_one_rounded,
                                    color: AppColors.primaryBlue,
                                  ),
                                ),
                                items: widget.allServices
                                    .map(
                                      (s) => DropdownMenuItem(
                                        value: s,
                                        child: Text(
                                          s.title(isTamil),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _schemeA = val);
                                  }
                                },
                              ),
                              const SizedBox(height: 6),
                              IconButton.filledTonal(
                                onPressed: _swapSchemes,
                                tooltip: strings.swapSchemesTooltip,
                                icon: const Icon(Icons.swap_vert_rounded),
                              ),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<GovService>(
                                initialValue: _schemeB,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: strings.schemeBLabel,
                                  prefixIcon: const Icon(
                                    Icons.looks_two_rounded,
                                    color: AppColors.primaryGreen,
                                  ),
                                ),
                                items: widget.allServices
                                    .map(
                                      (s) => DropdownMenuItem(
                                        value: s,
                                        child: Text(
                                          s.title(isTamil),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _schemeB = val);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _ComparisonSection(
                      icon: Icons.info_outline_rounded,
                      title: strings.overviewSectionLabel,
                      isGreen: false,
                      leftContent: _OverviewSummary(
                        service: _schemeA,
                        strings: strings,
                        isTamil: isTamil,
                        onOpen: () => widget.onSelectService(_schemeA),
                      ),
                      rightContent: _OverviewSummary(
                        service: _schemeB,
                        strings: strings,
                        isTamil: isTamil,
                        onOpen: () => widget.onSelectService(_schemeB),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _ComparisonSection(
                      icon: Icons.card_giftcard_rounded,
                      title: strings.schemeBenefitsTitle,
                      isGreen: true,
                      leftContent: _BulletList(
                        items: _schemeA.benefits(isTamil),
                        icon: Icons.check_circle_rounded,
                        iconColor: AppColors.primaryBlue,
                        isDark: isDark,
                      ),
                      rightContent: _BulletList(
                        items: _schemeB.benefits(isTamil),
                        icon: Icons.check_circle_rounded,
                        iconColor: AppColors.primaryGreen,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _ComparisonSection(
                      icon: Icons.verified_user_rounded,
                      title: strings.eligibilityLabel,
                      isGreen: false,
                      leftContent: Text(
                        _schemeA.eligibility(isTamil),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.textPrimary,
                        ),
                      ),
                      rightContent: Text(
                        _schemeB.eligibility(isTamil),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _ComparisonSection(
                      icon: Icons.checklist_rounded,
                      title: strings.requiredDocs,
                      isGreen: true,
                      leftContent: _BulletList(
                        items: _schemeA.documents(isTamil),
                        icon: Icons.description_outlined,
                        iconColor: AppColors.primaryBlue,
                        isDark: isDark,
                      ),
                      rightContent: _BulletList(
                        items: _schemeB.documents(isTamil),
                        icon: Icons.description_outlined,
                        iconColor: AppColors.primaryGreen,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _ComparisonSection(
                      icon: Icons.route_rounded,
                      title: strings.applicationProcessLabel,
                      isGreen: false,
                      leftContent: _NumberedList(
                        items: _schemeA.steps(isTamil),
                        portal: _schemeA.officialPortal(isTamil),
                        badgeGradient: AppColors.blueGradient,
                        isDark: isDark,
                      ),
                      rightContent: _NumberedList(
                        items: _schemeB.steps(isTamil),
                        portal: _schemeB.officialPortal(isTamil),
                        badgeGradient: AppColors.greenGradient,
                        isDark: isDark,
                      ),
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

class _ComparisonSection extends StatelessWidget {
  const _ComparisonSection({
    required this.icon,
    required this.title,
    required this.isGreen,
    required this.leftContent,
    required this.rightContent,
  });

  final IconData icon;
  final String title;
  final bool isGreen;
  final Widget leftContent;
  final Widget rightContent;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isGreen ? AppColors.primaryGreen : AppColors.primaryBlue;
    final tint = isDark
        ? accent.withValues(alpha: 0.16)
        : (isGreen ? AppColors.mintTint : AppColors.skyBlueTint);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: tint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 17, color: accent),
                ),
                const SizedBox(width: 9),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkBackground
                          : AppColors.skyBlueTint.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: leftContent,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkBackground
                          : AppColors.mintTint.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: rightContent,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OverviewSummary extends StatelessWidget {
  const _OverviewSummary({
    required this.service,
    required this.strings,
    required this.isTamil,
    required this.onOpen,
  });

  final GovService service;
  final AppStrings strings;
  final bool isTamil;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          service.title(isTamil),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          service.department(isTamil),
          style: TextStyle(
            fontSize: 11.5,
            color:
                isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${strings.serviceFee}: ${service.fee(isTamil)}',
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryGreen,
          ),
        ),
        Text(
          '${strings.processingTime}: ${service.duration(isTamil)}',
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryBlue,
          ),
        ),
        const SizedBox(height: 6),
        TextButton(
          onPressed: onOpen,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            strings.openFullDetails,
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _BulletList extends StatelessWidget {
  const _BulletList({
    required this.items,
    required this.icon,
    required this.iconColor,
    required this.isDark,
  });

  final List<String> items;
  final IconData icon;
  final Color iconColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items
          .map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(icon, size: 14, color: iconColor),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      item,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.3,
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
    );
  }
}

class _NumberedList extends StatelessWidget {
  const _NumberedList({
    required this.items,
    required this.portal,
    required this.badgeGradient,
    required this.isDark,
  });

  final List<String> items;
  final String portal;
  final LinearGradient badgeGradient;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          portal,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryBlue,
          ),
        ),
        const SizedBox(height: 8),
        ...List.generate(items.length, (idx) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 18,
                  height: 18,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: badgeGradient,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${idx + 1}',
                    style: const TextStyle(
                      color: AppColors.pureWhite,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    items[idx],
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.3,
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
      ],
    );
  }
}
