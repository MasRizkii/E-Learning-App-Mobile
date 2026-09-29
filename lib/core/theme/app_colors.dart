import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Brand Colors (Mint Green)
  static const Color primary = Color(0xFF56C596);
  static const Color primarySubtle = Color(0xFFE6F7F0);
  static const Color primaryDark = Color(0xFF006C4B);
  static const Color primaryFixed = Color(0xFF8AF8C5);

  // Background & Surfaces (Minimalist Tonal Layering)
  static const Color background = Color(0xFFFFFFFF); // Canvas murni
  static const Color surface = Color(0xFFF3F4F6); // Soft gray untuk card & input
  static const Color surfaceSunken = Color(0xFFE5E7EB); // Inset files / dividers
  static const Color surfaceBright = Color(0xFFF9F9FF);

  // Typography Colors
  static const Color textPrimary = Color(0xFF111827); // Near-black
  static const Color textSecondary = Color(0xFF6B7280); // Mid gray
  static const Color textTertiary = Color(0xFF9CA3AF);

  // Hairline Borders
  static const Color border = Color(0xFFE5E7EB);

  // Status & Feedback Semantic
  static const Color successBg = Color(0xFFD1FAE5);
  static const Color successText = Color(0xFF059669);
  static const Color success = Color(0xFF10B981);

  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color warningText = Color(0xFFD97706);
  static const Color warning = Color(0xFFFBBF24);

  static const Color errorBg = Color(0xFFFEE2E2);
  static const Color errorText = Color(0xFFDC2626);
  static const Color error = Color(0xFFEF4444);
}
