import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

class LoginActions extends StatelessWidget {
  final VoidCallback? onLogin;
  final VoidCallback? onCreateAccount;
  final bool isLoading;

  const LoginActions({
    super.key,
    required this.onLogin,
    required this.onCreateAccount,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Your saved reads and learning streak are waiting.',
          style: AppTextStyles.supporting,
        ),
        const SizedBox(height: AppSpacing.lg),
        ElevatedButton(
          onPressed: isLoading ? null : onLogin,
          child: isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.white),
                  ),
                )
              : const Text('Log In'),
        ),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            backgroundColor: AppColors.surface,
            side: BorderSide.none,
          ),
          onPressed: isLoading ? null : onCreateAccount,
          child: const Text('Create Account'),
        ),
      ],
    );
  }
}