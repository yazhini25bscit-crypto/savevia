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

/// Citizen Login screen backed by salted hash verification in SaveviaDatabase.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.strings,
    required this.language,
    required this.onLanguageChanged,
    required this.onAuthenticate,
    required this.onLoginSuccess,
    required this.onOpenRegister,
    required this.onOpenForgotPassword,
    required this.onOpenGuestLogin,
  });

  final AppStrings strings;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final Future<DbAuthOutcome> Function(String contact, String password)
      onAuthenticate;
  final ValueChanged<CitizenUser> onLoginSuccess;
  final VoidCallback onOpenRegister;
  final VoidCallback onOpenForgotPassword;
  final VoidCallback onOpenGuestLogin;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _contactController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _submitting = false;
  String? _authError;

  @override
  void dispose() {
    _contactController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _authError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);
    final outcome = await widget.onAuthenticate(
      _contactController.text.trim(),
      _passwordController.text,
    );
    if (!mounted) return;

    if (outcome.isSuccess) {
      setState(() => _submitting = false);
      widget.onLoginSuccess(outcome.user!);
    } else {
      setState(() {
        _submitting = false;
        _authError = outcome.error(widget.strings.isTamil);
      });
    }
  }

  void _fillDemo() {
    setState(() {
      _authError = null;
      _contactController.text = SaveviaDatabase.defaultDemoContact;
      _passwordController.text = SaveviaDatabase.defaultDemoPassword;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    final isTamil = strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Column(
        children: [
          AuthHeaderCard(
            title: strings.loginTitle,
            subtitle: strings.loginSubtitle,
            language: widget.language,
            onLanguageChanged: widget.onLanguageChanged,
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                  child: AnimatedEntry(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (_authError != null) ...[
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
                                        _authError!,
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
                                        Icons.person_outline_rounded,
                                        color: AppColors.primaryBlue,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    controller: _passwordController,
                                    obscureText: _obscurePassword,
                                    textInputAction: TextInputAction.done,
                                    onFieldSubmitted: (_) => _submit(),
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
                                  const SizedBox(height: 6),
                                  SizedBox(
                                    width: double.infinity,
                                    child: Wrap(
                                      alignment: WrapAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        TextButton.icon(
                                          onPressed: _fillDemo,
                                          icon: const Icon(
                                            Icons.key_rounded,
                                            size: 16,
                                          ),
                                          label: Text(
                                            strings.fillDemoAccount,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed:
                                              widget.onOpenForgotPassword,
                                          child: Text(
                                            strings.forgotPassword,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  GradientPrimaryButton(
                                    label: strings.signIn,
                                    icon: Icons.login_rounded,
                                    onPressed: _submitting ? () {} : _submit,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: widget.onOpenGuestLogin,
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              side: BorderSide(
                                color: isDark
                                    ? AppColors.darkCardBorder
                                    : AppColors.primaryGreen
                                        .withValues(alpha: 0.45),
                              ),
                              foregroundColor: AppColors.primaryGreen,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            icon: const Icon(Icons.explore_outlined),
                            label: Text(
                              strings.continueAsGuest,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                strings.noAccountPrompt,
                                style: TextStyle(
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.textSecondary,
                                ),
                              ),
                              TextButton(
                                onPressed: widget.onOpenRegister,
                                child: Text(
                                  strings.createAccount,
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
