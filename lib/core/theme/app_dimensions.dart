import 'package:flutter/material.dart';

class AppDimensions {
  AppDimensions._();

  // Spacing Tokens (8px Grid with 4px sub-grid)
  static const double spaceXs = 4.0;
  static const double spaceSm = 8.0;
  static const double spaceMd = 12.0;
  static const double spaceLg = 16.0;
  static const double spaceXl = 20.0;
  static const double space2Xl = 24.0;
  static const double space3Xl = 32.0;
  static const double space4Xl = 40.0;

  // Margin standar layar HP (Kiri & Kanan)
  static const double screenMargin = 24.0;
  static const double screenMarginMobile = 16.0;

  // Gap antar card materi
  static const double cardGap = 16.0;

  // Border Radius Tokens
  static const double radiusSm = 8.0; // Input, textarea, tombol sekunder, row file
  static const double radiusMd = 12.0; // Card standar, bento box
  static const double radiusLg = 16.0; // Dropzone, modal dialog
  static const double radiusXl = 24.0;
  static const double radiusFull = 9999.0; // Tombol CTA, badge, avatar, back overlay

  static const BorderRadius roundedSm = BorderRadius.all(Radius.circular(radiusSm));
  static const BorderRadius roundedMd = BorderRadius.all(Radius.circular(radiusMd));
  static const BorderRadius roundedLg = BorderRadius.all(Radius.circular(radiusLg));
  static const BorderRadius roundedXl = BorderRadius.all(Radius.circular(radiusXl));
  static const BorderRadius roundedFull = BorderRadius.all(Radius.circular(radiusFull));

  // Minimum Touch Target
  static const double minTouchTarget = 44.0;

  // Component Specific Sizes
  static const double buttonHeight = 48.0;
  static const double inputHeight = 48.0;
  static const double textareaMinHeight = 100.0;

  // Elevation & Ambient Shadows
  static const List<BoxShadow> ambientShadow = [
    BoxShadow(
      color: Color(0x0A111827),
      blurRadius: 3,
      offset: Offset(0, 1),
    ),
    BoxShadow(
      color: Color(0x05111827),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> backButtonOverlayShadow = [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];
}
