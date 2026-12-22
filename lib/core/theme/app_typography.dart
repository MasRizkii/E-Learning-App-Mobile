import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  // Primary Font: Inter (cached once instead of rebuilding per getter access)
  static final TextStyle _base = GoogleFonts.inter(
    color: AppColors.textPrimary,
  );

  // Headlines
  static final TextStyle h1 = _base.copyWith(
    fontSize: 28.0,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.01,
  );

  static final TextStyle headlineLg = _base.copyWith(
    fontSize: 24.0,
    fontWeight: FontWeight.w600,
    height: 1.25,
    letterSpacing: -0.01,
  );

  static final TextStyle h2 = _base.copyWith(
    fontSize: 20.0,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: -0.005,
  );

  // Body text
  static final TextStyle bodyMd = _base.copyWith(
    fontSize: 15.0,
    fontWeight: FontWeight.w400,
    height: 1.6,
  );

  static final TextStyle bodySm = _base.copyWith(
    fontSize: 13.0,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.textSecondary,
  );

  // Labels & Badges
  static final TextStyle labelLg = _base.copyWith(
    fontSize: 14.0,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.01,
  );

  static final TextStyle labelMd = _base.copyWith(
    fontSize: 12.0,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.02,
  );

  static final TextStyle labelSm = _base.copyWith(
    fontSize: 11.0,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.03,
  );
}
