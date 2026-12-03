import 'package:flutter/material.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your curiosity\nwas missed.', style: AppTextStyles.heading),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Log in to pick up where you left off.',
          style: AppTextStyles.supporting,
        ),
      ],
    );
  }
}