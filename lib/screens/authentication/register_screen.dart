import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'login.dart';
import 'services/auth_service.dart';
import 'validators/auth_validators.dart';
import 'widgets/register_actions.dart';
import 'widgets/register_form.dart';
import 'widgets/register_header.dart';
import '../home/home_screen.dart';

class RegisterScreen extends StatefulWidget {
  static const routeName = '/register';
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;

  String _passwordHelperText = '';
  bool _isPasswordStrong = false;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_updatePasswordHelper);
  }

  @override
  void dispose() {
    _passwordController.removeListener(_updatePasswordHelper);
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _updatePasswordHelper() {
    final text = _passwordController.text;
    final isStrong = text.isNotEmpty && AuthValidators.newPassword(text) == null;

    setState(() {
      _isPasswordStrong = isStrong;
      _passwordHelperText = text.isEmpty
          ? ''
          : '${text.length} characters · '
              '${isStrong ? 'Strong password' : 'Weak password'}';
    });
  }

  Future<void> _handleRegister() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);

    final result = await AuthService.instance.register(
      email: _emailController.text,
      fullName: _fullNameController.text,
      phoneNumber: _phoneController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result.success) {
      
      Navigator.pushNamedAndRemoveUntil(
        context,
        HomeScreen.routeName,
        (_) => false,
      );
      return; // prevent accidental snackbar-on-dead-context
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.error ?? 'Registration failed')),
    );
  }

  void _handleGoToLogin() {
    Navigator.pushReplacementNamed(context, LoginScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'Create your account',
          style: AppTextStyles.body.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
            vertical: AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.lg),
              const RegisterHeader(),
              const SizedBox(height: AppSpacing.xxl),
              RegisterForm(
                formKey: _formKey,
                fullNameController: _fullNameController,
                emailController: _emailController,
                passwordController: _passwordController,
                phoneController: _phoneController,
                obscurePassword: _obscurePassword,
                enabled: !_isLoading,
                passwordHelperText: _passwordHelperText,
                isPasswordStrong: _isPasswordStrong,
                onTogglePasswordVisibility: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
              const SizedBox(height: AppSpacing.xl),
              RegisterActions(
                onRegister: _handleRegister,
                onGoToLogin: _handleGoToLogin,
                isLoading: _isLoading,
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ),
    );
  }
}