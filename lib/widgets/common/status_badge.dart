import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_typography.dart';

enum BadgeVariant {
  success,
  warning,
  error,
  neutral,
  primary,
}

class StatusBadge extends StatelessWidget {
  final String label;
  final BadgeVariant variant;
  final bool showDot;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    this.variant = BadgeVariant.neutral,
    this.showDot = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    Color dotColor;

    switch (variant) {
      case BadgeVariant.success:
        bg = AppColors.successBg;
        fg = AppColors.successText;
        dotColor = AppColors.success;
        break;
      case BadgeVariant.warning:
        bg = AppColors.warningBg;
        fg = AppColors.warningText;
        dotColor = AppColors.warning;
        break;
      case BadgeVariant.error:
        bg = AppColors.errorBg;
        fg = AppColors.errorText;
        dotColor = AppColors.error;
        break;
      case BadgeVariant.primary:
        bg = AppColors.primarySubtle;
        fg = AppColors.primaryDark;
        dotColor = AppColors.primary;
        break;
      case BadgeVariant.neutral:
        bg = AppColors.surfaceSunken;
        fg = AppColors.textSecondary;
        dotColor = AppColors.textSecondary;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppDimensions.roundedFull,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTypography.labelSm.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
