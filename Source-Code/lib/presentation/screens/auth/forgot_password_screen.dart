import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_language.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/utils/form_validators.dart';
import '../../widgets/animated_entry.dart';
import '../../widgets/auth_header_card.dart';
import '../../widgets/gradient_primary_button.dart';

/// Two-step Forgot Password recovery flow updating salted password hashes in SaveviaDatabase.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    required this.strings,
    required this.language,
    required this.onLanguageChanged,
    required this.onVerifyContact,
    required this.onUpdatePassword,
    required this.onPasswordResetDone,
    required this.onBackToLogin,
  });

  final AppStrings strings;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final Future<bool> Function(String contact) onVerifyContact;
  final Future<bool> Function(String contact, String newPassword)
      onUpdatePassword;
  final VoidCallback onPasswordResetDone;
  final VoidCallback onBackToLogin;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _contactFormKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();

  final _contactController = TextEditingController();
  final _otpController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _otpSent = false;
  String? _contactError;

  @override
  void dispose() {
    _contactController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    setState(() => _contactError = null);
    if (!(_contactFormKey.currentState?.validate() ?? false)) return;
    final exists = await widget.onVerifyContact(_contactController.text.trim());
    if (!mounted) return;
    if (!exists) {
      setState(() => _contactError = widget.strings.accountNotFoundMsg);
      return;
    }
    setState(() => _otpSent = true);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(widget.strings.otpSentBanner),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.deepBlue,
        ),
      );
  }

  Future<void> _resetPassword() async {
    if (!(_resetFormKey.currentState?.validate() ?? false)) return;
    await widget.onUpdatePassword(
      _contactController.text.trim(),
      _newPasswordController.text,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(widget.strings.passwordResetSuccess),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primaryGreen,
        ),
      );
    widget.onPasswordResetDone();
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    final isTamil = strings.isTamil;

    return Scaffold(
      body: Column(
        children: [
          AuthHeaderCard(
            title: strings.forgotTitle,
            subtitle: strings.forgotSubtitle,
            language: widget.language,
            onLanguageChanged: widget.onLanguageChanged,
            onBack: widget.onBackToLogin,
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                  child: AnimatedEntry(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 260),
                          child: !_otpSent
                              ? Form(
                                  key: _contactFormKey,
                                  child: Column(
                                    key: const ValueKey('step_contact'),
                                    children: [
                                      if (_contactError != null) ...[
                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.all(12),
                                          margin:
                                              const EdgeInsets.only(bottom: 14),
                                          decoration: BoxDecoration(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .errorContainer,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            _contactError!,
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
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        validator: (v) => FormValidators
                                            .validateEmailOrMobile(v, isTamil),
                                        decoration: InputDecoration(
                                          labelText: strings.emailOrMobileLabel,
                                          hintText: strings.emailOrMobileHint,
                                          prefixIcon: const Icon(
                                            Icons.mark_email_read_outlined,
                                            color: AppColors.primaryBlue,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 18),
                                      GradientPrimaryButton(
                                        label: strings.sendOtp,
                                        icon: Icons.send_rounded,
                                        onPressed: _sendOtp,
                                      ),
                                    ],
                                  ),
                                )
                              : Form(
                                  key: _resetFormKey,
                                  child: Column(
                                    key: const ValueKey('step_reset'),
                                    children: [
                                      TextFormField(
                                        controller: _otpController,
                                        keyboardType: TextInputType.number,
                                        maxLength: 6,
                                        validator: (v) =>
                                            FormValidators.validateOtp(
                                          v,
                                          isTamil,
                                        ),
                                        decoration: InputDecoration(
                                          labelText: strings.otpLabel,
                                          counterText: '',
                                          prefixIcon: const Icon(
                                            Icons.pin_outlined,
                                            color: AppColors.primaryGreen,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      TextFormField(
                                        controller: _newPasswordController,
                                        obscureText: true,
                                        validator: (v) =>
                                            FormValidators.validatePassword(
                                          v,
                                          isTamil,
                                        ),
                                        decoration: InputDecoration(
                                          labelText: strings.newPasswordLabel,
                                          prefixIcon: const Icon(
                                            Icons.lock_reset_rounded,
                                            color: AppColors.primaryBlue,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      TextFormField(
                                        controller: _confirmController,
                                        obscureText: true,
                                        validator: (v) => FormValidators
                                            .validateConfirmPassword(
                                          v,
                                          _newPasswordController.text,
                                          isTamil,
                                        ),
                                        decoration: InputDecoration(
                                          labelText:
                                              strings.confirmPasswordLabel,
                                          prefixIcon: const Icon(
                                            Icons.verified_outlined,
                                            color: AppColors.primaryGreen,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 18),
                                      GradientPrimaryButton(
                                        label: strings.resetPassword,
                                        icon: Icons.check_circle_outline_rounded,
                                        gradient: AppColors.greenGradient,
                                        onPressed: _resetPassword,
                                      ),
                                    ],
                                  ),
                                ),
                        ),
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
