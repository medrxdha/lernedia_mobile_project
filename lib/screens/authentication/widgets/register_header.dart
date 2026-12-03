import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

class RegisterHeader extends StatelessWidget {
  const RegisterHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Make room for\nnew ideas.', style: AppTextStyles.heading),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Your next chapter starts here.',
          style: AppTextStyles.supporting,
        ),
      ],
    );
  }
}