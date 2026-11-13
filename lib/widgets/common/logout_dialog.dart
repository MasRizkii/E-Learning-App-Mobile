import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../core/services/auth_service.dart';
import '../../core/theme/theme.dart';

/// Displays a confirmation dialog and performs resilient sign-out before
/// clearing navigation back to [AppRoutes.login].
Future<void> showLogoutConfirmationDialog({
  required BuildContext context,
  required String title,
  required String message,
}) {
  final rootNavigator = Navigator.of(context, rootNavigator: true);

  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      var isLoggingOut = false;

      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: AppColors.background,
            shape: const RoundedRectangleBorder(
              borderRadius: AppDimensions.roundedLg,
            ),
            title: Text(title, style: AppTypography.h2),
            content: Text(message, style: AppTypography.bodyMd),
            actions: [
              TextButton(
                onPressed: isLoggingOut
                    ? null
                    : () => Navigator.of(dialogContext).pop(),
                child: Text(
                  'Batal',
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: isLoggingOut
                    ? null
                    : () async {
                        setDialogState(() => isLoggingOut = true);
                        try {
                          await AuthService.instance.signOut();
                        } finally {
                          if (dialogContext.mounted) {
                            Navigator.of(dialogContext).pop();
                          }
                          if (rootNavigator.mounted) {
                            rootNavigator.pushNamedAndRemoveUntil(
                              AppRoutes.login,
                              (route) => false,
                            );
                          }
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppDimensions.roundedFull,
                  ),
                ),
                child: isLoggingOut
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        'Keluar',
                        style: AppTypography.labelMd.copyWith(
                          color: Colors.white,
                        ),
                      ),
              ),
            ],
          );
        },
      );
    },
  );
}
