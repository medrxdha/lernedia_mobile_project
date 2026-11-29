import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            SvgPicture.asset(
              'assets/images/Lernedia-logo.svg',
              height: 38,
              fit: BoxFit.contain,
            ),
            Text(
              'Lernedia',
              style: AppTextStyles.body.copyWith(
                color: AppColors.action,
                fontWeight: FontWeight.w600,
                fontSize: 20,
              ),
            ),
          ],
        ),

        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: AppColors.blushDark,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.local_fire_department_outlined,
                color: AppColors.action,
                size: 19,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                '7 days',
                style: AppTextStyles.supporting.copyWith(
                  color: AppColors.action,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
