
import 'package:flutter/material.dart';

import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';

class WelcomeSection extends StatelessWidget {
  const WelcomeSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome, Maya.',
          style: AppTextStyles.heading,
        ),

        const SizedBox(height: AppSpacing.lg),

        Text(
          'A new idea is a good place to start.',
          style: AppTextStyles.body.copyWith(
            color: Colors.brown.shade400,
          ),
        ),
      ],
    );
  }
}
