import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_language.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/utils/form_validators.dart';
import '../../../data/database/savevia_database.dart';
import '../../../data/models/citizen_user.dart';
import '../../widgets/animated_entry.dart';
import '../../widgets/auth_header_card.dart';
import '../../widgets/gradient_primary_button.dart';

/// Citizen registration screen persisting salted password hashes in SaveviaDatabase.
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({
    super.key,
    required this.strings,
    required this.language,
    required this.onLanguageChanged,
    required this.onRegisterAttempt,
    required this.onRegistered,
    required this.onBackToLogin,
  });

  final AppStrings strings;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final Future<DbAuthOutcome> Function(
    String fullName,
    String contact,
    String password,
  ) onRegisterAttempt;
  final ValueChanged<CitizenUser> onRegistered;
  final VoidCallback onBackToLogin;

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _contactController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _obscurePassword = true;
  bool _acceptedTerms = false;
  bool _showTermsError = false;
  bool _submitting = false;
  String? _dbError;

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final formValid = _formKey.currentState?.validate() ?? false;
    setState(() {
      _dbError = null;
      _showTermsError = !_acceptedTerms;
    });
    if (!formValid || !_acceptedTerms) return;

    setState(() => _submitting = true);
    final outcome = await widget.onRegisterAttempt(
      _nameController.text.trim(),
      _contactController.text.trim(),
      _passwordController.text,
    );
    if (!mounted) return;

    if (outcome.isSuccess) {
      setState(() => _submitting = false);
      widget.onRegistered(outcome.user!);
    } else {
      setState(() {
        _submitting = false;
        _dbError = outcome.error(widget.strings.isTamil);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    final isTamil = strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final strength = FormValidators.passwordStrength(_passwordController.text);

    return Scaffold(
      body: Column(
        children: [
          AuthHeaderCard(
            title: strings.registerTitle,
            subtitle: strings.registerSubtitle,
            language: widget.language,
            onLanguageChanged: widget.onLanguageChanged,
            onBack: widget.onBackToLogin,
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  child: AnimatedEntry(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (_dbError != null) ...[
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(12),
                                      margin: const EdgeInsets.only(bottom: 14),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .errorContainer,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        _dbError!,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onErrorContainer,
                                        ),
                                      ),
                                    ),
                                  ],
                                  TextFormField(
                                    controller: _nameController,
                                    textInputAction: TextInputAction.next,
                                    validator: (v) =>
                                        FormValidators.validateName(v, isTamil),
                                    decoration: InputDecoration(
                                      labelText: strings.fullNameLabel,
                                      hintText: strings.fullNameHint,
                                      prefixIcon: const Icon(
                                        Icons.badge_outlined,
                                        color: AppColors.primaryBlue,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    controller: _contactController,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    validator: (v) =>
                                        FormValidators.validateEmailOrMobile(
                                      v,
                                      isTamil,
                                    ),
                                    decoration: InputDecoration(
                                      labelText: strings.emailOrMobileLabel,
                                      hintText: strings.emailOrMobileHint,
                                      prefixIcon: const Icon(
                                        Icons.contact_mail_outlined,
                                        color: AppColors.primaryBlue,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    controller: _passwordController,
                                    obscureText: _obscurePassword,
                                    textInputAction: TextInputAction.next,
                                    onChanged: (_) => setState(() {}),
                                    validator: (v) =>
                                        FormValidators.validatePassword(
                                      v,
                                      isTamil,
                                    ),
                                    decoration: InputDecoration(
                                      labelText: strings.passwordLabel,
                                      prefixIcon: const Icon(
                                        Icons.lock_outline_rounded,
                                        color: AppColors.primaryBlue,
                                      ),
                                      suffixIcon: IconButton(
                                        onPressed: () => setState(
                                          () => _obscurePassword =
                                              !_obscurePassword,
                                        ),
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (_passwordController.text.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: LinearProgressIndicator(
                                        value: strength,
                                        minHeight: 6,
                                        backgroundColor: isDark
                                            ? AppColors.darkBackground
                                            : AppColors.skyBlueTint,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          strength >= 0.75
                                              ? AppColors.primaryGreen
                                              : AppColors.primaryBlue,
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    controller: _confirmController,
                                    obscureText: _obscurePassword,
                                    textInputAction: TextInputAction.done,
                                    validator: (v) =>
                                        FormValidators.validateConfirmPassword(
                                      v,
                                      _passwordController.text,
                                      isTamil,
                                    ),
                                    decoration: InputDecoration(
                                      labelText: strings.confirmPasswordLabel,
                                      prefixIcon: const Icon(
                                        Icons.verified_user_outlined,
                                        color: AppColors.primaryGreen,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  CheckboxListTile(
                                    value: _acceptedTerms,
                                    contentPadding: EdgeInsets.zero,
                                    controlAffinity:
                                        ListTileControlAffinity.leading,
                                    activeColor: AppColors.primaryGreen,
                                    title: Text(
                                      strings.acceptTerms,
                                      style: const TextStyle(fontSize: 12.5),
                                    ),
                                    onChanged: (checked) => setState(() {
                                      _acceptedTerms = checked ?? false;
                                      if (_acceptedTerms) {
                                        _showTermsError = false;
                                      }
                                    }),
                                  ),
                                  if (_showTermsError)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Text(
                                        strings.acceptTermsError,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .error,
                                        ),
                                      ),
                                    ),
                                  const SizedBox(height: 6),
                                  GradientPrimaryButton(
                                    label: strings.createAccount,
                                    icon: Icons.person_add_alt_1_rounded,
                                    gradient: AppColors.greenGradient,
                                    onPressed: _submitting ? () {} : _submit,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                strings.haveAccountPrompt,
                                style: TextStyle(
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.textSecondary,
                                ),
                              ),
                              TextButton(
                                onPressed: widget.onBackToLogin,
                                child: Text(
                                  strings.signIn,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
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
            ),
          ),
        ],
      ),
    );
  }
}
