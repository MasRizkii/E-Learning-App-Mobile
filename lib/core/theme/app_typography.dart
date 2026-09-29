import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  // Primary Font: Inter
  static TextStyle get _base => GoogleFonts.inter(
        color: AppColors.textPrimary,
      );

  // Headlines
  static TextStyle get headlineXl => _base.copyWith(
        fontSize: 32.0,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.02,
      );

  static TextStyle get h1 => _base.copyWith(
        fontSize: 28.0,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.01,
      );

  static TextStyle get headlineLg => _base.copyWith(
        fontSize: 24.0,
        fontWeight: FontWeight.w600,
        height: 1.25,
        letterSpacing: -0.01,
      );

  static TextStyle get h2 => _base.copyWith(
        fontSize: 20.0,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.005,
      );

  static TextStyle get headlineMd => h2;

  // Body text
  static TextStyle get bodyLg => _base.copyWith(
        fontSize: 18.0,
        fontWeight: FontWeight.w400,
        height: 1.55,
      );

  static TextStyle get bodyMd => _base.copyWith(
        fontSize: 15.0,
        fontWeight: FontWeight.w400,
        height: 1.6,
      );

  static TextStyle get bodySm => _base.copyWith(
        fontSize: 13.0,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AppColors.textSecondary,
      );

  // Labels & Badges
  static TextStyle get labelLg => _base.copyWith(
        fontSize: 14.0,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.01,
      );

  static TextStyle get labelMd => _base.copyWith(
        fontSize: 12.0,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.02,
      );

  static TextStyle get labelSm => _base.copyWith(
        fontSize: 11.0,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.03,
      );

  // Tabular Figures for metrics / numbers (e.g. Bento grid statistics, countdowns)
  static TextStyle get tabularNumbers => _base.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
