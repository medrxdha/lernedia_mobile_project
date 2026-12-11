import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/logic/locale_cubit.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../features/profile/data/models/profile_model.dart';
import '../../features/profile/logic/profile_cubit.dart';
import '../../l10n/app_localizations.dart';

class SettingsScreen extends StatefulWidget {
  final ProfileModel profile;

  const SettingsScreen({super.key, required this.profile});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const Color _dangerBg = Color(0xFFF4E2E4);
  static const Color _dangerBorder = Color(0xFFD9B6BA);
  static const Color _dangerText = Color(0xFF8F3B43);

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _occupationController;
  late final TextEditingController _ageController;
  late final TextEditingController _goalController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.fullName);
    _emailController = TextEditingController(text: widget.profile.email);
    _phoneController = TextEditingController(text: widget.profile.phone);
    _occupationController =
        TextEditingController(text: widget.profile.occupation);
    _ageController = TextEditingController(text: widget.profile.age);
    _goalController = TextEditingController(text: widget.profile.learningGoal);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _occupationController.dispose();
    _ageController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    if (!_formKey.currentState!.validate()) return;

    final updated = widget.profile.copyWith(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      occupation: _occupationController.text.trim(),
      age: _ageController.text.trim(),
      learningGoal: _goalController.text.trim(),
    );

    context.read<ProfileCubit>().updateProfile(updated);
    Navigator.pop(context);
  }

  Future<void> _confirmAction({
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(title, style: AppTextStyles.title),
        content: Text(message, style: AppTextStyles.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel, style: AppTextStyles.body),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$confirmLabel tapped')),
              );
            },
            child: Text(
              confirmLabel,
              style: AppTextStyles.button.copyWith(color: _dangerText),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.supporting.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            validator: validator,
            style: AppTextStyles.body,
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageChip({
    required String code,
    required String label,
    required String currentCode,
  }) {
    final selected = currentCode == code;
    return ChoiceChip(
      label: Text(
        label,
        style: AppTextStyles.supporting.copyWith(
          color: selected ? Colors.white : AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      selected: selected,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surface,
      onSelected: (_) => context.read<LocaleCubit>().changeLocale(code),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentLang = context.watch<LocaleCubit>().state.languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.settingsTitle,
          style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.lg),
            child: Center(
              child: SvgPicture.asset(
                'assets/images/Lernedia-logo.svg',
                height: 26,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenPadding,
          vertical: AppSpacing.md,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.personalInformation,
                style: AppTextStyles.label.copyWith(
                  letterSpacing: 1.6,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              _buildField(
                label: l10n.fullName,
                controller: _nameController,
                validator: (val) => (val == null || val.trim().isEmpty)
                    ? 'Full name is required'
                    : null,
              ),
              _buildField(
                label: l10n.emailAddress,
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Email is required';
                  }
                  if (!val.contains('@')) return 'Enter a valid email';
                  return null;
                },
              ),
              _buildField(
                label: l10n.phoneNumber,
                controller: _phoneController,
                keyboardType: TextInputType.phone,
              ),
              _buildField(
                label: l10n.occupation,
                controller: _occupationController,
              ),
              _buildField(
                label: l10n.age,
                controller: _ageController,
                keyboardType: TextInputType.number,
              ),
              _buildField(
                label: l10n.mainLearningGoal,
                controller: _goalController,
              ),
              const SizedBox(height: AppSpacing.sm),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveChanges,
                  child: Text(l10n.saveChanges),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              Text(
                l10n.language.toUpperCase(),
                style: AppTextStyles.label.copyWith(
                  letterSpacing: 1.6,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  _buildLanguageChip(
                    code: 'en',
                    label: 'English',
                    currentCode: currentLang,
                  ),
                  _buildLanguageChip(
                    code: 'fr',
                    label: 'Français',
                    currentCode: currentLang,
                  ),
                  _buildLanguageChip(
                    code: 'ar',
                    label: 'العربية',
                    currentCode: currentLang,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              Text(
                l10n.account,
                style: AppTextStyles.label.copyWith(
                  letterSpacing: 1.6,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _confirmAction(
                    title: l10n.logOut,
                    message: l10n.logOutConfirm,
                    confirmLabel: l10n.logOut,
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surface,
                  ),
                  child: Text(l10n.logOut),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              InkWell(
                borderRadius: BorderRadius.circular(AppRadius.control),
                onTap: () => _confirmAction(
                  title: l10n.deleteAccount,
                  message: l10n.deleteAccountWarning,
                  confirmLabel: l10n.delete,
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: _dangerBg,
                    borderRadius: BorderRadius.circular(AppRadius.control),
                    border: Border.all(
                      color: _dangerBorder,
                      width: AppSpacing.borderWidth,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.deleteAccount,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w600,
                          color: _dangerText,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.deleteAccountWarning,
                        style: AppTextStyles.supporting.copyWith(
                          color: _dangerText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}