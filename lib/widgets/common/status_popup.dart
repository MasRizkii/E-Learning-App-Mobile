import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';

enum AppStatusPopupType {
  success,
  warning,
  error,
  info,
}

/// Displays a centered alert popup for actions, validations, and errors.
Future<void> showAppStatusPopup({
  required BuildContext context,
  required String title,
  required String message,
  AppStatusPopupType type = AppStatusPopupType.info,
  String buttonLabel = 'Mengerti',
}) async {
  if (!context.mounted) return;

  final (IconData icon, Color color, Color bgColor) = switch (type) {
    AppStatusPopupType.success => (
        Icons.check_circle_rounded,
        const Color(0xFF10B981),
        AppColors.successBg,
      ),
    AppStatusPopupType.warning => (
        Icons.warning_amber_rounded,
        AppColors.warning,
        AppColors.warningBg,
      ),
    AppStatusPopupType.error => (
        Icons.error_outline_rounded,
        AppColors.error,
        AppColors.errorBg,
      ),
    AppStatusPopupType.info => (
        Icons.info_outline_rounded,
        AppColors.primary,
        AppColors.primarySubtle,
      ),
  };

  await showDialog<void>(
    context: context,
    useRootNavigator: true,
    builder: (dialogCtx) => AlertDialog(
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: AppDimensions.roundedLg,
      ),
      titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      contentPadding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
      title: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: AppTypography.h2.copyWith(
                fontSize: 16,
                color: type == AppStatusPopupType.error
                    ? AppColors.error
                    : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
      content: Text(
        message,
        style: AppTypography.bodyMd.copyWith(
          color: AppColors.textSecondary,
          height: 1.45,
        ),
      ),
      actions: [
        SizedBox(
          width: double.infinity,
          height: 44,
          child: ElevatedButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: type == AppStatusPopupType.error
                  ? AppColors.error
                  : AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: const RoundedRectangleBorder(
                borderRadius: AppDimensions.roundedSm,
              ),
            ),
            child: Text(
              buttonLabel,
              style: AppTypography.labelMd.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
