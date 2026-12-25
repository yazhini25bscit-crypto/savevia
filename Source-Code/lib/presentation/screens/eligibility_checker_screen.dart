import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_language.dart';
import '../../core/localization/app_strings.dart';
import '../../core/utils/eligibility_evaluator.dart';
import '../../data/models/gov_service.dart';
import '../widgets/animated_entry.dart';
import '../widgets/gradient_primary_button.dart';
import '../widgets/language_toggle_pill.dart';

/// Interactive Eligibility Checker evaluating schemes by age, income, occupation, and state.
class EligibilityCheckerScreen extends StatefulWidget {
  const EligibilityCheckerScreen({
    super.key,
    required this.strings,
    required this.language,
    required this.onLanguageChanged,
    required this.allServices,
    required this.bookmarkedIds,
    required this.onSelectService,
    required this.onToggleBookmark,
  });

  final AppStrings strings;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final List<GovService> allServices;
  final Set<String> bookmarkedIds;
  final ValueChanged<GovService> onSelectService;
  final ValueChanged<String> onToggleBookmark;

  @override
  State<EligibilityCheckerScreen> createState() =>
      _EligibilityCheckerScreenState();
}

class _EligibilityCheckerScreenState extends State<EligibilityCheckerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ageController = TextEditingController(text: '24');
  final _incomeController = TextEditingController(text: '100000');

  CitizenOccupation _occupation = CitizenOccupation.student;
  String _state = IndianStates.tamilNadu;
  List<EligibilityResult>? _results;
  late AppLanguage _currentLanguage = widget.language;

  @override
  void dispose() {
    _ageController.dispose();
    _incomeController.dispose();
    super.dispose();
  }

  void _runCheck() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final age = int.parse(_ageController.text.trim());
    final income = int.parse(_incomeController.text.trim());

    final profile = EligibilityProfile(
      age: age,
      annualIncome: income,
      occupation: _occupation,
      state: _state,
    );
    setState(() {
      _results = EligibilityEvaluator.evaluate(profile, widget.allServices);
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(_currentLanguage);
    final isTamil = strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final results = _results;
    final eligibleCount =
        results?.where((r) => r.isEligible).length ?? 0;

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
                          strings.eligibilityCheckerTitle,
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
                    strings.eligibilityCheckerSubtitle,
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
                constraints: const BoxConstraints(maxWidth: 660),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                  children: [
                    AnimatedEntry(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: _ageController,
                                        keyboardType: TextInputType.number,
                                        validator: (value) {
                                          final parsed = int.tryParse(
                                            value?.trim() ?? '',
                                          );
                                          if (parsed == null ||
                                              parsed < 1 ||
                                              parsed > 110) {
                                            return strings.ageValidationError;
                                          }
                                          return null;
                                        },
                                        decoration: InputDecoration(
                                          labelText: strings.ageLabel,
                                          prefixIcon: const Icon(
                                            Icons.cake_outlined,
                                            color: AppColors.primaryBlue,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: TextFormField(
                                        controller: _incomeController,
                                        keyboardType: TextInputType.number,
                                        validator: (value) {
                                          final parsed = int.tryParse(
                                            value?.trim() ?? '',
                                          );
                                          if (parsed == null || parsed < 0) {
                                            return strings.incomeValidationError;
                                          }
                                          return null;
                                        },
                                        decoration: InputDecoration(
                                          labelText: strings.incomeLabel,
                                          prefixIcon: const Icon(
                                            Icons.currency_rupee_rounded,
                                            color: AppColors.primaryGreen,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                DropdownButtonFormField<CitizenOccupation>(
                                  initialValue: _occupation,
                                  isExpanded: true,
                                  decoration: InputDecoration(
                                    labelText: strings.occupationLabel,
                                    prefixIcon: const Icon(
                                      Icons.work_outline_rounded,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                                  items: CitizenOccupation.values
                                      .map(
                                        (occ) => DropdownMenuItem(
                                          value: occ,
                                          child: Text(occ.label(isTamil)),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _occupation = val);
                                    }
                                  },
                                ),
                                const SizedBox(height: 14),
                                DropdownButtonFormField<String>(
                                  initialValue: _state,
                                  isExpanded: true,
                                  decoration: InputDecoration(
                                    labelText: strings.stateLabel,
                                    prefixIcon: const Icon(
                                      Icons.location_on_outlined,
                                      color: AppColors.primaryGreen,
                                    ),
                                  ),
                                  items: IndianStates.all
                                      .map(
                                        (st) => DropdownMenuItem(
                                          value: st,
                                          child: Text(
                                            IndianStates.label(st, isTamil),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _state = val);
                                    }
                                  },
                                ),
                                const SizedBox(height: 18),
                                GradientPrimaryButton(
                                  label: strings.checkEligibilityCta,
                                  icon: Icons.fact_check_rounded,
                                  gradient: AppColors.greenGradient,
                                  onPressed: _runCheck,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (results != null) ...[
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.primaryGreen.withValues(alpha: 0.16)
                              : AppColors.mintTint,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.primaryGreen.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.verified_rounded,
                              color: AppColors.primaryGreen,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '$eligibleCount ${strings.eligibleMatchesSuffix}',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.deepGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      ...List.generate(results.length, (index) {
                        final item = results[index];
                        final service = item.service;
                        final statusColor = item.isEligible
                            ? AppColors.primaryGreen
                            : AppColors.textSecondary;
                        final statusBg = isDark
                            ? statusColor.withValues(alpha: 0.18)
                            : (item.isEligible
                                ? AppColors.mintTint
                                : AppColors.skyBlueTint);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: AnimatedEntry(
                            delayMs: index * 45,
                            child: Card(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () => widget.onSelectService(service),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          gradient: item.isEligible
                                              ? AppColors.greenGradient
                                              : AppColors.blueGradient,
                                          borderRadius:
                                              BorderRadius.circular(13),
                                        ),
                                        child: Icon(
                                          service.icon,
                                          color: AppColors.pureWhite,
                                          size: 22,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    service.title(isTamil),
                                                    style: TextStyle(
                                                      fontSize: 14.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: isDark
                                                          ? AppColors
                                                              .darkTextPrimary
                                                          : AppColors
                                                              .textPrimary,
                                                    ),
                                                  ),
                                                ),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: statusBg,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      14,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    item.isEligible
                                                        ? strings.eligibleBadge
                                                        : strings
                                                            .notEligibleBadge,
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: statusColor,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              item.reason(isTamil),
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                color: isDark
                                                    ? AppColors
                                                        .darkTextSecondary
                                                    : AppColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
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
