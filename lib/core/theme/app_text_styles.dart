import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTextStyles {
  // Headings: Lora
  static final TextStyle heading = GoogleFonts.lora(
    fontSize: 28,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
  );

  static final TextStyle title = GoogleFonts.lora(
    fontSize: 22,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
  );

  // Article reading: Lora
  static final TextStyle reader = GoogleFonts.lora(
    fontSize: 16,
    height: 1.75,
    color: AppColors.textPrimary,
  );

  // Body: Inter
  static final TextStyle body = GoogleFonts.inter(
    fontSize: 15,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  // Supporting text: Inter
  static final TextStyle supporting = GoogleFonts.inter(
    fontSize: 13,
    height: 1.5,
    color: AppColors.textSecondary,
  );

  // Buttons: Inter
  static final TextStyle button = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
  );

  // Small labels: Inter
  static final TextStyle label = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );
    // Form labels: Inter
  static final TextStyle formLabel = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
}
