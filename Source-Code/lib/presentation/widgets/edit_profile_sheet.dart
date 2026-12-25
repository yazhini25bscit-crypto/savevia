import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_strings.dart';
import '../../core/utils/form_validators.dart';
import '../../data/database/savevia_database.dart';
import '../../data/models/citizen_user.dart';
import 'gradient_primary_button.dart';

/// Modal bottom sheet for editing citizen name & contact details with validation.
class EditProfileSheet extends StatefulWidget {
  const EditProfileSheet({
    super.key,
    required this.strings,
    required this.user,
    required this.onSaveProfile,
  });

  final AppStrings strings;
  final CitizenUser user;
  final Future<DbAuthOutcome> Function(String newName, String newContact)
      onSaveProfile;

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController = TextEditingController(
    text: widget.user.isGuest ? '' : widget.user.fullName,
  );
  late final TextEditingController _contactController = TextEditingController(
    text: widget.user.isGuest ? '' : widget.user.contact,
  );
  String? _errorText;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _errorText = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    final outcome = await widget.onSaveProfile(
      _nameController.text.trim(),
      _contactController.text.trim(),
    );
    if (!mounted) return;

    if (outcome.isSuccess) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _saving = false;
        _errorText = outcome.error(widget.strings.isTamil);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    final isTamil = strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.pureWhite,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkCardBorder
                            : AppColors.cardBorder,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    strings.editDetailsTitle,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    strings.editDetailsSub,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_errorText != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _errorText!,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                  TextFormField(
                    controller: _nameController,
                    validator: (v) => FormValidators.validateName(v, isTamil),
                    decoration: InputDecoration(
                      labelText: strings.fullNameLabel,
                      hintText: strings.fullNameHint,
                      prefixIcon: const Icon(
                        Icons.person_outline_rounded,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _contactController,
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) =>
                        FormValidators.validateEmailOrMobile(v, isTamil),
                    decoration: InputDecoration(
                      labelText: strings.emailOrMobileLabel,
                      hintText: strings.emailOrMobileHint,
                      prefixIcon: const Icon(
                        Icons.contact_mail_outlined,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  GradientPrimaryButton(
                    label: strings.saveChangesLabel,
                    icon: Icons.check_circle_outline_rounded,
                    gradient: AppColors.greenGradient,
                    onPressed: _saving ? () {} : _submit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
